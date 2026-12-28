using FastEndpoints;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Connections;
using Velomine.Server.Features.Demo;
using Velomine.Server.Features.Rides.Import;
using Velomine.Server.Features.Rides.Ingestion;
using Velomine.Server.Features.Training;

namespace Velomine.Server.Features.Accounts;

public sealed record SetHealthConsentRequest(bool Allowed);

/// <summary>
/// Gives or withdraws the health data consent. Withdrawing leaves no lawful reason to keep what it covered, so every
/// ride with its original file, and the FTP, critical power, heart rates and weight, are deleted, and every connected
/// service is disconnected. The wellbeing check-ins have a consent of their own.
/// </summary>
public sealed class SetHealthConsent(
    VelomineDbContext db,
    UserManager<User> users,
    RideFileStore files,
    ImportStore imports,
    ConnectionTokens connections,
    TimeProvider time,
    IOptions<AccountsOptions> accounts,
    IOptions<DemoOptions> demo) : Endpoint<SetHealthConsentRequest, MeResponse>
{
    public override void Configure()
    {
        Put("accounts/me/health-consent");
        Description(d => d.Accepts<SetHealthConsentRequest>("application/json")
            .Produces<MeResponse>(200).ProducesProblem(400).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(SetHealthConsentRequest req, CancellationToken ct)
    {
        if (!LegalConsent.Applies(accounts.Value, demo.Value))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        var userId = User.UserId();
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        if (req.Allowed)
        {
            user.HealthConsentAt = time.GetUtcNow();
            user.HealthConsentVersion = LegalConsent.HealthVersion;
            await db.SaveChangesAsync(ct);
        }
        else await WithdrawAsync(user, ct);

        await Send.OkAsync(MeResponse.From(user, await users.GetRolesAsync(user), legal: true), ct);
    }

    private async Task WithdrawAsync(User user, CancellationToken ct)
    {
        var clock = await MemberClock.ForAsync(db, user.Id, time, ct);
        // While the tokens are still here, as in AccountDeletion.
        await connections.RevokeAllAsync(user.Id, ct);
        await using var transaction = await db.Database.BeginTransactionAsync(ct);

        // First, so an upload that arrives meanwhile is refused.
        user.HealthConsentAt = null;
        user.HealthConsentVersion = null;
        user.FtpW = null;
        user.FtpReminderSnoozedUntil = null;
        user.CriticalPowerW = null;
        user.WPrimeJ = null;
        user.CriticalPowerSetAt = null;
        user.WeightKg = null;
        user.LegacyMaxHeartRate = null;
        user.MaxHeartRateBpm = null;
        user.MaxHeartRateSource = null;
        user.MaxHeartRateRideId = null;
        user.ThresholdHeartRateBpm = null;
        user.ThresholdHeartRateSource = null;
        user.ThresholdHeartRateRideId = null;
        // The same as deleting each ride by hand: a session it ticked goes back to open.
        foreach (var session in await db.TrainingSessions
                     .Where(s => s.UserId == user.Id && (s.RideId != null || s.QuestionRideId != null))
                     .ToListAsync(ct))
            SessionMatch.Unlink(session, clock);
        await db.SaveChangesAsync(ct);

        // Before the rides: a sync that is running cannot save one without its connection.
        await db.ServiceConnections.Where(c => c.UserId == user.Id).ExecuteDeleteAsync(ct);
        var hashes = await db.Rides.Where(r => r.UserId == user.Id).Select(r => r.FileSha256).Distinct().ToListAsync(ct);
        var archives = await db.RideImports.Where(i => i.UserId == user.Id).Select(i => i.ArchiveSha256).ToListAsync(ct);
        await db.Rides.Where(r => r.UserId == user.Id).ExecuteDeleteAsync(ct);
        await db.RideImports.Where(i => i.UserId == user.Id).ExecuteDeleteAsync(ct);
        await db.FtpHistory.Where(h => h.UserId == user.Id).ExecuteDeleteAsync(ct);
        await db.HeartRateHistory.Where(h => h.UserId == user.Id).ExecuteDeleteAsync(ct);
        await transaction.CommitAsync(ct);

        // A file another member also uploaded stays, as in AccountDeletion.
        foreach (var sha in hashes)
            if (!await db.Rides.AnyAsync(r => r.FileSha256 == sha, ct)) files.Delete(sha);
        foreach (var sha in archives) imports.Delete(user.Id, sha);
    }
}
