using System.Security.Cryptography;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Rides.Ingestion;

namespace Velomine.Server.Features.Rides.Watch;

/// <summary>
/// Imports the ride files a self-hoster's own tools drop in a folder per member, and moves each one aside once it is
/// taken. It polls, because file events do not reach a container from every kind of mount.
/// Folder and file names are never logged: a folder is named by a member's email address.
/// </summary>
public sealed class WatchFolderService(
    IServiceScopeFactory scopes,
    RideFileStore files,
    IngestionQueue queue,
    IOptions<WatchFolderOptions> options,
    TimeProvider time,
    ILogger<WatchFolderService> logger) : BackgroundService
{
    /// <summary>Where a file goes once it is a ride. Moved, not deleted: the operator may have dropped their only copy.</summary>
    public const string Imported = "imported";

    /// <summary>Where a file goes that is another sport, or larger than an upload may be.</summary>
    public const string Skipped = "skipped";

    private static readonly TimeSpan Interval = TimeSpan.FromMinutes(1);

    // A link could point at another member's folder or at the server's own files, so links are not followed.
    private static readonly EnumerationOptions NoLinks = new()
    {
        AttributesToSkip = FileAttributes.Hidden | FileAttributes.System | FileAttributes.ReparsePoint,
    };

    /// <summary>Each waiting file as the last look found it. A file that has not changed since is completely written.</summary>
    private Dictionary<string, (long Length, DateTime WrittenAt)> seen = [];

    private int lastUnknown;

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Interval, time);
        do
        {
            try
            {
                await RunOnceAsync(stoppingToken);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                // The type only: the message of a file error holds the path.
                logger.LogWarning("Could not read the watch folder ({Exception}).", ex.GetType().Name);
            }
        } while (await timer.WaitForNextTickAsync(stoppingToken));
    }

    /// <summary>Looks at every member's folder once.</summary>
    public async Task RunOnceAsync(CancellationToken ct)
    {
        var folders = new DirectoryInfo(options.Value.Path!).GetDirectories("*", NoLinks);
        var emails = folders.Select(f => f.Name.ToUpperInvariant()).ToList();

        await using var scope = scopes.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        var members = await db.Users.AsNoTracking()
            .Where(u => u.IsApproved && emails.Contains(u.NormalizedEmail!))
            .Select(u => new { u.Id, u.NormalizedEmail })
            .ToDictionaryAsync(u => u.NormalizedEmail!, u => u.Id, ct);

        var before = seen;
        seen = [];
        var unknown = 0;
        foreach (var folder in folders)
        {
            if (!members.TryGetValue(folder.Name.ToUpperInvariant(), out var userId))
            {
                unknown++;
                continue;
            }

            try
            {
                await ImportAsync(db, folder, userId, before, ct);
            }
            catch (Exception ex) when (ex is IOException or UnauthorizedAccessException or DbUpdateException)
            {
                // One member's folder must not hold up the others; what is left is tried again at the next look.
                db.ChangeTracker.Clear();
                logger.LogWarning("Could not import from the watch folder of member {UserId} ({Exception}).", userId, ex.GetType().Name);
            }
        }

        // Once per change, not once a minute.
        if (unknown > 0 && unknown != lastUnknown)
            logger.LogWarning("{Count} watch folders are not named by an approved member's email address.", unknown);
        lastUnknown = unknown;
    }

    private async Task ImportAsync(
        VelomineDbContext db, DirectoryInfo folder, Guid userId,
        Dictionary<string, (long Length, DateTime WrittenAt)> before, CancellationToken ct)
    {
        var ready = new List<FileInfo>();
        foreach (var file in folder.GetFiles("*", NoLinks).Where(f => IsRideFile(f.Name)).OrderBy(f => f.Name, StringComparer.Ordinal))
        {
            var now = (file.Length, file.LastWriteTimeUtc);
            seen[file.FullName] = now;
            if (before.TryGetValue(file.FullName, out var last) && last == now) ready.Add(file);
        }

        if (ready.Count == 0) return;

        var imported = folder.CreateSubdirectory(Imported);
        var skipped = folder.CreateSubdirectory(Skipped);
        // A file that cannot be moved aside would be imported again after the member deletes its ride, so a folder the
        // server cannot write to is refused before anything is taken from it.
        ProveWritable(folder);
        ProveWritable(imported);

        foreach (var file in ready)
        {
            if (file.Length > UploadRide.MaxFileBytes)
            {
                Move(file, skipped);
                continue;
            }

            var content = await File.ReadAllBytesAsync(file.FullName, ct);
            if (IsAnotherSport(content))
            {
                Move(file, skipped);
                continue;
            }

            // The hash as the key: a file taken just before a crash, and still here, is not a second ride.
            var key = $"watch:{Convert.ToHexStringLower(SHA256.HashData(content))}";
            if (!await db.Rides.AnyAsync(r => r.UserId == userId && r.IdempotencyKey == key, ct))
            {
                var ride = new Ride
                {
                    Id = Guid.CreateVersion7(),
                    UserId = userId,
                    Status = RideStatus.Processing,
                    IdempotencyKey = key,
                    // A first sync brings years of rides; only a ride that arrives alone is worth a notification.
                    Quiet = ready.Count > 1,
                    FileSha256 = await files.SaveAsync(new MemoryStream(content), ct),
                    FileName = file.Name,
                    UploadedAt = time.GetUtcNow(),
                };
                db.Rides.Add(ride);
                await db.SaveChangesAsync(ct);
                db.ChangeTracker.Clear();
                queue.Enqueue(ride.Id);
            }

            Move(file, imported);
        }
    }

    private static bool IsRideFile(string name)
    {
        var plain = name.EndsWith(".gz", StringComparison.OrdinalIgnoreCase) ? name[..^3] : name;
        return Path.GetExtension(plain).ToLowerInvariant() is ".fit" or ".gpx" or ".tcx";
    }

    /// <summary>
    /// A watch syncs runs and swims too. They are not failed uploads, so they never become a ride; every other problem
    /// is left to the usual reading, which tells the member.
    /// </summary>
    private static bool IsAnotherSport(byte[] content)
    {
        try
        {
            RideFileParser.Parse(content);
            return false;
        }
        catch (Exception ex)
        {
            return ex is RideParseException { Code: "not_cycling" };
        }
    }

    private static void ProveWritable(DirectoryInfo folder) =>
        new FileStream(Path.Combine(folder.FullName, $".velomine-{Guid.NewGuid():N}"), FileMode.CreateNew, FileAccess.Write,
            FileShare.None, 1, FileOptions.DeleteOnClose).Dispose();

    private static void Move(FileInfo file, DirectoryInfo to) =>
        File.Move(file.FullName, Path.Combine(to.FullName, file.Name), overwrite: true);
}
