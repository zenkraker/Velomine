using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Notifications;

namespace Velomine.Server.Features.Clubs;

public sealed class JoinOpenClubRequest
{
    public required Guid ClubId { get; set; }
}

public sealed class JoinOpenClubValidator : Validator<JoinOpenClubRequest>
{
    public JoinOpenClubValidator() => RuleFor(x => x.ClubId).NotEmpty();
}

/// <summary>
/// A rider without a club joins a discoverable club whose policy is open, found by browsing. It goes through the same
/// admission as a code or an approval, so the club's plan and limit apply.
/// </summary>
public sealed class JoinOpenClub(VelomineDbContext db, TimeProvider time) : Endpoint<JoinOpenClubRequest, MyClubResponse>
{
    public override void Configure()
    {
        Post("club/join-open");
        Description(d => d.Accepts<JoinOpenClubRequest>("application/json").Produces<MyClubResponse>(200).ProducesProblem(400).Produces(401).Produces(404).ProducesProblem(409)
            .WithDescription("A 409 carries a code in its problem details: club_full, club_plan_ended or already_in_club."), clearDefaults: true);
    }

    public override async Task HandleAsync(JoinOpenClubRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        if (await db.ClubMemberships.AnyAsync(m => m.UserId == userId, ct))
        {
            await Send.ResultAsync(ClubAdmission.Conflict(
                "You are already in a club. One account belongs to one club.", ClubAdmission.AlreadyInClubCode));
            return;
        }

        var open = await db.Clubs.AsNoTracking().AnyAsync(
            c => c.Id == req.ClubId && c.IsActive && c.IsDiscoverable && c.JoinPolicy == JoinPolicies.Open, ct);
        if (!open)
        {
            // A club that is hidden, disabled or not open is as good as absent.
            await Send.NotFoundAsync(ct);
            return;
        }

        var name = await db.Users.AsNoTracking().Where(u => u.Id == userId).Select(u => u.DisplayName).FirstAsync(ct);
        var owners = await db.ClubMemberships.AsNoTracking()
            .Where(m => m.ClubId == req.ClubId && m.Role == ClubRoles.Owner)
            .Select(m => m.UserId)
            .ToListAsync(ct);

        // Joining answers any ask the rider had open elsewhere.
        var pending = await db.ClubJoinRequests.FirstOrDefaultAsync(r => r.UserId == userId, ct);
        var result = await ClubAdmission.AdmitAsync(db, time, req.ClubId, userId, () =>
        {
            if (pending is not null) db.ClubJoinRequests.Remove(pending);
            // Nobody approved this, so the owner is told after the fact; the email follows the owner's own preferences.
            foreach (var ownerId in owners)
                Notify.Add(db, time, ownerId, NotificationTypes.ClubJoinedOpen, name, aboutUserId: userId);
        }, ct);
        if (result == AdmissionResult.ClubNotFound)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (result != AdmissionResult.Admitted)
        {
            await Send.ResultAsync(ClubAdmission.Conflict(ClubAdmission.Refusal(result)!, ClubAdmission.Code(result)!));
            return;
        }

        await Send.OkAsync(new MyClubResponse(await ClubQueries.MyClubAsync(db, time, userId, ct), false), ct);
    }
}
