using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Sharing;

namespace Velomine.Server.Features.Wellbeing;

/// <summary>
/// Stops wellbeing processing and sharing, and deletes the check-ins, effort scores and ride notes: without the
/// consent there is no lawful reason to keep them.
/// </summary>
public sealed class WithdrawWellbeingConsent(VelomineDbContext db)
    : EndpointWithoutRequest<WellbeingResponse>
{
    public override void Configure()
    {
        Delete("wellbeing/consent");
        Description(d => d.Produces<WellbeingResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        await using var transaction = await db.Database.BeginTransactionAsync(ct);
        user.WellbeingConsentAt = null;
        user.WellbeingConsentVersion = null;

        var grants = await db.ShareGrants
            .Where(g => g.MemberId == userId && g.DataType == DataTypes.Wellbeing)
            .ToListAsync(ct);
        db.ShareGrants.RemoveRange(grants);
        await db.SaveChangesAsync(ct);

        await db.DailyCheckIns.Where(c => c.UserId == userId).ExecuteDeleteAsync(ct);
        await db.RideFeels.Where(f => db.Rides.Any(r => r.Id == f.RideId && r.UserId == userId)).ExecuteDeleteAsync(ct);
        await transaction.CommitAsync(ct);

        await Send.OkAsync(new WellbeingResponse(true, false, null), ct);
    }
}
