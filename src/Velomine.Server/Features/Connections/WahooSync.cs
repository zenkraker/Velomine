using System.Net;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Ingestion;

namespace Velomine.Server.Features.Connections;

/// <summary>
/// Brings in the rides of every connected rider: downloads each new original file and queues it like an upload, so the
/// same reader and duplicate check apply. Looks every minute for connections that are due; a webhook and a new
/// connection only make one due, so nothing is lost when the server restarts.
/// </summary>
public sealed class WahooSync(
    IServiceScopeFactory scopes,
    RideFileStore files,
    IngestionQueue queue,
    IOptions<ConnectionsOptions> options,
    TimeProvider time,
    ILogger<WahooSync> logger) : BackgroundService
{
    /// <summary>The same limit as one uploaded file.</summary>
    private const long MaxFileBytes = 30L * 1024 * 1024;

    private static readonly TimeSpan RetryAfter = TimeSpan.FromMinutes(30);

    /// <summary>
    /// Wahoo allows an app 5,000 calls a day for all its riders together. With the webhook a daily look is only the
    /// safety net; without it, an hourly one is how new rides are found.
    /// </summary>
    private TimeSpan Interval => options.Value.Wahoo.WebhookEnabled ? TimeSpan.FromDays(1) : TimeSpan.FromHours(1);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        if (!options.Value.Wahoo.Enabled) return;

        using var timer = new PeriodicTimer(TimeSpan.FromMinutes(1));
        try
        {
            do
            {
                try
                {
                    await RunOnceAsync(stoppingToken);
                }
                catch (Exception ex) when (ex is not OperationCanceledException)
                {
                    logger.LogError(ex, "Looking for new rides at Wahoo failed.");
                }
            }
            while (await timer.WaitForNextTickAsync(stoppingToken));
        }
        catch (OperationCanceledException)
        {
            // Stopping.
        }
    }

    /// <summary>One look at every connection that is due.</summary>
    public async Task RunOnceAsync(CancellationToken ct)
    {
        List<Guid> due;
        await using (var scope = scopes.CreateAsyncScope())
        {
            var now = time.GetUtcNow();
            due = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().ServiceConnections.AsNoTracking()
                .Where(c => c.Service == ConnectionServices.Wahoo && c.NextCheckAt <= now)
                .OrderBy(c => c.NextCheckAt).Select(c => c.Id).ToListAsync(ct);
        }

        // shortcut: one rider at a time, so a long first import holds the others back; run a few side by side when
        // there are enough riders to notice.
        foreach (var id in due)
        {
            await using var scope = scopes.CreateAsyncScope();
            if (!await SyncAsync(scope.ServiceProvider, id, ct)) return;
        }
    }

    /// <summary>False when Wahoo's limit for the whole app is reached: the other riders wait too.</summary>
    private async Task<bool> SyncAsync(IServiceProvider services, Guid id, CancellationToken ct)
    {
        var db = services.GetRequiredService<VelomineDbContext>();
        var connection = await db.ServiceConnections.FirstOrDefaultAsync(c => c.Id == id, ct);
        if (connection is null) return true;

        var started = time.GetUtcNow();
        string? error = null;
        var limited = false;
        try
        {
            await ImportAsync(services, db, connection, ct);
        }
        catch (WahooRefusedException)
        {
            error = ConnectionErrors.Reconnect;
        }
        catch (Exception ex) when (ex is not OperationCanceledException || !ct.IsCancellationRequested)
        {
            limited = ex is HttpRequestException { StatusCode: HttpStatusCode.TooManyRequests };
            logger.LogWarning("Reading a rider's Wahoo rides failed ({Exception}).", ex.GetType().Name);
            error = ConnectionErrors.Unavailable;
        }

        // Written straight to the row, and only while it is still the connection this run read: the rider may have
        // disconnected or connected again meanwhile, and a webhook may have asked for another look.
        var now = time.GetUtcNow();
        DateTimeOffset? next = error switch
        {
            null => now + Interval,
            ConnectionErrors.Reconnect => null,
            _ => now + RetryAfter,
        };
        await db.ServiceConnections
            .Where(c => c.Id == id && c.ConnectedAt == connection.ConnectedAt)
            .ExecuteUpdateAsync(s => s
                .SetProperty(c => c.Error, error)
                .SetProperty(c => c.LastSyncAt, c => error == null ? now : c.LastSyncAt)
                .SetProperty(c => c.HistoryDone, c => c.HistoryDone || error == null)
                .SetProperty(c => c.NextCheckAt, c => next != null && c.NextCheckAt > started ? c.NextCheckAt : next), ct);
        return !limited;
    }

    private async Task ImportAsync(IServiceProvider services, VelomineDbContext db, ServiceConnection connection, CancellationToken ct)
    {
        var connections = services.GetRequiredService<WahooConnections>();
        var wahoo = services.GetRequiredService<WahooClient>();
        for (var page = 1; ; page++)
        {
            var workouts = await wahoo.WorkoutsAsync(await connections.AccessTokenAsync(connection, ct), page, ct);
            if (workouts.Count == 0) return;

            var ids = workouts.Select(w => w.Id.ToString(System.Globalization.CultureInfo.InvariantCulture)).ToList();
            var known = (await db.ConnectionActivities.AsNoTracking()
                    .Where(a => a.ConnectionId == connection.Id && ids.Contains(a.ExternalId)).Select(a => a.ExternalId)
                    // Rides of an earlier connection the rider ended.
                    .Union(db.Rides.Where(r => r.UserId == connection.UserId && r.Source == ConnectionServices.Wahoo && ids.Contains(r.SourceId!))
                        .Select(r => r.SourceId!))
                    .ToListAsync(ct)).ToHashSet();

            var added = 0;
            foreach (var (workout, externalId) in workouts.Zip(ids))
            {
                // No file yet, or none at all (typed in by hand): looked at again next time.
                if (!known.Add(externalId) || workout.Summary?.File?.Url is not { } url) continue;
                if (!Uri.TryCreate(url, UriKind.Absolute, out var address) || address.Scheme != Uri.UriSchemeHttps) continue;
                if (await SaveAsync(wahoo, db, connection, externalId, address, ct)) added++;
            }

            // Newest first: once the history is in, a page with nothing new means the rest is known too.
            if (added == 0 && connection.HistoryDone) return;
        }
    }

    private async Task<bool> SaveAsync(
        WahooClient wahoo, VelomineDbContext db, ServiceConnection connection, string externalId, Uri address, CancellationToken ct)
    {
        string? sha = null;
        using (var response = await wahoo.DownloadAsync(address, ct))
        {
            // One file that is not there must not hold back the rest.
            if (!response.IsSuccessStatusCode) return false;
            try
            {
                await using var content = await response.Content.ReadAsStreamAsync(ct);
                sha = await files.SaveAsync(content, ct, MaxFileBytes);
            }
            catch (InvalidDataException)
            {
                // Larger than any ride: remembered below, so it is not downloaded every time.
            }
        }

        var activity = new ConnectionActivity { ConnectionId = connection.Id, ExternalId = externalId };
        db.ConnectionActivities.Add(activity);
        Ride? ride = null;
        if (sha is not null)
        {
            ride = new Ride
            {
                Id = Guid.CreateVersion7(),
                UserId = connection.UserId,
                Status = RideStatus.Processing,
                Source = ConnectionServices.Wahoo,
                SourceId = externalId,
                FileSha256 = sha,
                FileName = $"wahoo-{externalId}.fit",
                // Years of old rides are not years of notifications.
                Quiet = !connection.HistoryDone,
                UploadedAt = time.GetUtcNow(),
            };
            db.Rides.Add(ride);
        }

        // One save: a ride never lands without its mark, and neither lands once the rider has disconnected.
        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException) when (sha is not null)
        {
            // Entries that failed would fail every later save as well, and the file belongs to no ride.
            db.ChangeTracker.Clear();
            if (!await db.Rides.AnyAsync(r => r.FileSha256 == sha, ct)) files.Delete(sha);
            throw;
        }

        db.Entry(activity).State = EntityState.Detached;
        if (ride is null) return true;
        db.Entry(ride).State = EntityState.Detached;
        queue.Enqueue(ride.Id);
        return true;
    }
}
