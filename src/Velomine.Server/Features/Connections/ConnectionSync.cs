using System.Net;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Demo;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Ingestion;

namespace Velomine.Server.Features.Connections;

/// <summary>
/// Brings in the rides of every connected rider: downloads each new original file and queues it like an upload, so the
/// same reader and duplicate check apply. Looks every minute for connections that are due; a webhook and a new
/// connection only make one due, so nothing is lost when the server restarts.
/// </summary>
public sealed class ConnectionSync(
    IServiceScopeFactory scopes,
    RideFileStore files,
    IngestionQueue queue,
    TimeProvider time,
    IOptions<AccountsOptions> accounts,
    IOptions<DemoOptions> demo,
    ILogger<ConnectionSync> logger) : BackgroundService
{
    /// <summary>The same limit as one uploaded file.</summary>
    private const long MaxFileBytes = 30L * 1024 * 1024;

    private static readonly TimeSpan RetryAfter = TimeSpan.FromMinutes(30);

    /// <summary>
    /// A service limits an app's calls for all its riders together (Wahoo: 5,000 a day). With the webhook a daily look is
    /// only the safety net; without it, an hourly one is how new rides are found.
    /// </summary>
    private static TimeSpan Interval(ServiceClient client) => client.App.WebhookEnabled ? TimeSpan.FromDays(1) : TimeSpan.FromHours(1);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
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
                    logger.LogError(ex, "Looking for new rides at the connected services failed.");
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
        List<ServiceConnection> due;
        await using (var scope = scopes.CreateAsyncScope())
        {
            var now = time.GetUtcNow();
            var on = scope.ServiceProvider.GetServices<ServiceClient>().Where(s => s.App.Enabled).Select(s => s.Service).ToList();
            if (on.Count == 0) return;
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            // No request is involved, so the health data consent is checked here. Without it the rider only waits.
            var asks = LegalConsent.Applies(accounts.Value, demo.Value);
            due = await db.ServiceConnections.AsNoTracking()
                .Where(c => on.Contains(c.Service) && c.NextCheckAt <= now
                    && (!asks || db.Users.Any(u => u.Id == c.UserId && u.HealthConsentVersion == LegalConsent.HealthVersion)))
                .OrderBy(c => c.NextCheckAt).ToListAsync(ct);
        }

        // shortcut: one rider at a time, so a long first import holds the others back; run a few side by side when
        // there are enough riders to notice.
        var limited = new HashSet<string>();
        foreach (var next in due)
        {
            if (limited.Contains(next.Service)) continue;
            await using var scope = scopes.CreateAsyncScope();
            if (!await SyncAsync(scope.ServiceProvider, next.Id, ct)) limited.Add(next.Service);
        }
    }

    /// <summary>False when the service's limit for the whole app is reached: its other riders wait too.</summary>
    private async Task<bool> SyncAsync(IServiceProvider services, Guid id, CancellationToken ct)
    {
        var db = services.GetRequiredService<VelomineDbContext>();
        var connection = await db.ServiceConnections.FirstOrDefaultAsync(c => c.Id == id, ct);
        if (connection is null) return true;

        var client = services.GetRequiredService<ConnectionTokens>().Client(connection);
        var started = time.GetUtcNow();
        string? error = null;
        var limited = false;
        try
        {
            await ImportAsync(services.GetRequiredService<ConnectionTokens>(), client, db, connection, ct);
        }
        catch (ServiceRefusedException)
        {
            error = ConnectionErrors.Reconnect;
        }
        catch (Exception ex) when (ex is not OperationCanceledException || !ct.IsCancellationRequested)
        {
            limited = ex is HttpRequestException { StatusCode: HttpStatusCode.TooManyRequests };
            logger.LogWarning("Reading a rider's activities at {Service} failed ({Exception}).", client.Service, ex.GetType().Name);
            error = ConnectionErrors.Unavailable;
        }

        // Written straight to the row, and only while it is still the connection this run read: the rider may have
        // disconnected or connected again meanwhile, and a webhook may have asked for another look.
        var now = time.GetUtcNow();
        DateTimeOffset? next = error switch
        {
            null => now + Interval(client),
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

    private async Task ImportAsync(
        ConnectionTokens tokens, ServiceClient client, VelomineDbContext db, ServiceConnection connection, CancellationToken ct)
    {
        await ImportListedAsync(tokens, client, db, connection, ct);

        var announced = await db.ConnectionActivities.AsNoTracking()
            .Where(a => a.ConnectionId == connection.Id && a.FileUrl != null).ToListAsync(ct);
        foreach (var activity in announced)
        {
            var file = new Uri(tokens.Unprotect(activity.FileUrl!));
            using var response = await client.DownloadAsync(await tokens.AccessTokenAsync(connection, ct), file, ct);
            // An address works for a day, and only once: a file that is gone is not asked for again, and must not hold
            // back the rest. A refused token, a limit or a failing service is worth another try.
            if ((int)response.StatusCode is >= 400 and < 500 and not (401 or 403 or 408 or 429))
            {
                await db.ConnectionActivities.Where(a => a.ConnectionId == connection.Id && a.ExternalId == activity.ExternalId)
                    .ExecuteDeleteAsync(ct);
                continue;
            }

            response.EnsureSuccessStatusCode();
            await SaveAsync(response, db, connection, activity.ExternalId, ct, announced: true);
        }
    }

    private async Task ImportListedAsync(
        ConnectionTokens tokens, ServiceClient client, VelomineDbContext db, ServiceConnection connection, CancellationToken ct)
    {
        for (var page = 1; ; page++)
        {
            var (activities, last) = await client.ActivitiesAsync(await tokens.AccessTokenAsync(connection, ct), page, ct);
            var ids = activities.Select(a => a.Id).ToList();
            var known = (await db.ConnectionActivities.AsNoTracking()
                    .Where(a => a.ConnectionId == connection.Id && ids.Contains(a.ExternalId)).Select(a => a.ExternalId)
                    // Rides of an earlier connection the rider ended.
                    .Union(db.Rides.Where(r => r.UserId == connection.UserId && r.Source == connection.Service && ids.Contains(r.SourceId!))
                        .Select(r => r.SourceId!))
                    .ToListAsync(ct)).ToHashSet();

            var added = 0;
            foreach (var activity in activities)
            {
                // No file yet, or none at all (typed in by hand): looked at again next time.
                if (!known.Add(activity.Id) || activity.File is not { } file) continue;
                using var response = await client.DownloadAsync(await tokens.AccessTokenAsync(connection, ct), file, ct);
                if (await SaveAsync(response, db, connection, activity.Id, ct)) added++;
            }

            // Once the history is in, a page with nothing new means the rest is known too.
            if (last || (added == 0 && connection.HistoryDone && client.NewestFirst)) return;
        }
    }

    private async Task<bool> SaveAsync(
        HttpResponseMessage response, VelomineDbContext db, ServiceConnection connection, string externalId, CancellationToken ct,
        bool announced = false)
    {
        if (response.StatusCode == HttpStatusCode.TooManyRequests) response.EnsureSuccessStatusCode();
        // One file that is not there must not hold back the rest.
        if (!response.IsSuccessStatusCode) return false;
        string? sha = null;
        try
        {
            await using var content = await response.Content.ReadAsStreamAsync(ct);
            sha = await files.SaveAsync(content, ct, MaxFileBytes);
        }
        catch (InvalidDataException)
        {
            // Larger than any ride: remembered below, so it is not downloaded every time.
        }

        var activity = new ConnectionActivity { ConnectionId = connection.Id, ExternalId = externalId };
        if (announced) db.ConnectionActivities.Update(activity);
        else db.ConnectionActivities.Add(activity);
        Ride? ride = null;
        if (sha is not null)
        {
            ride = new Ride
            {
                Id = Guid.CreateVersion7(),
                UserId = connection.UserId,
                Status = RideStatus.Processing,
                Source = connection.Service,
                SourceId = externalId,
                FileSha256 = sha,
                FileName = $"{connection.Service}-{externalId}.fit",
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
