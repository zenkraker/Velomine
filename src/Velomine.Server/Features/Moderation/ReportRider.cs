using FastEndpoints;
using FluentValidation;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Notifications;

namespace Velomine.Server.Features.Moderation;

public sealed class ReportRiderRequest
{
    /// <summary>From the address.</summary>
    public Guid Id { get; set; }

    /// <summary>A short reason, at most 300 characters. Only the server's admins read it.</summary>
    public required string Reason { get; set; }
}

public sealed class ReportRiderValidator : Validator<ReportRiderRequest>
{
    public ReportRiderValidator() => RuleFor(x => x.Reason).NotEmpty().MaximumLength(300);
}

/// <summary>
/// Reports a rider the caller has met to the server's admins: for a name, a club ride or anything else that is not a
/// route, which has a report of its own. It goes past the club, because the rider may be the one who runs it.
/// Reporting the same rider twice changes nothing, and the rider is not told.
/// </summary>
public sealed class ReportRider(VelomineDbContext db, UserManager<User> users, TimeProvider time) : Endpoint<ReportRiderRequest>
{
    public override void Configure()
    {
        Post("riders/{id}/report");
        Description(d => d.Accepts<ReportRiderRequest>("application/json").Produces(204).ProducesProblem(400).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(ReportRiderRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        if (req.Id == userId)
        {
            AddError("You cannot report yourself.");
            await Send.ErrorsAsync(400, ct);
            return;
        }

        if (!await RiderBlocks.KnowsAsync(db, userId, req.Id, ct))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (!await db.RiderReports.AnyAsync(r => r.ReporterId == userId && r.ReportedId == req.Id, ct))
        {
            var name = await db.Users.Where(u => u.Id == req.Id).Select(u => u.DisplayName).FirstAsync(ct);
            db.RiderReports.Add(new RiderReport
            {
                ReporterId = userId,
                ReportedId = req.Id,
                Reason = req.Reason.Trim(),
                CreatedAt = time.GetUtcNow(),
            });
            foreach (var admin in await users.GetUsersInRoleAsync(Accounts.Roles.Admin))
                if (admin.Id != req.Id)
                    Notify.Add(db, time, admin.Id, NotificationTypes.RiderReported, name, aboutUserId: req.Id);
            try
            {
                await db.SaveChangesAsync(ct);
            }
            catch (DbUpdateException)
            {
                // The same rider reported at the same moment: the report is already there.
            }
        }

        await Send.NoContentAsync(ct);
    }
}

/// <summary>A reported rider, as an admin manages accounts. Reasons are the reporters' own words, oldest first.</summary>
public sealed record ReportedRiderResponse(Guid UserId, string DisplayName, string Email, bool IsLockedOut, string[] Reasons);

public sealed record ReportedRidersResponse(ReportedRiderResponse[] Riders);

/// <summary>The riders someone reported and no admin has dealt with yet. Locking the account is the admin's own action.</summary>
public sealed class ListRiderReports(VelomineDbContext db, TimeProvider time) : EndpointWithoutRequest<ReportedRidersResponse>
{
    public override void Configure()
    {
        Get("admin/rider-reports");
        Roles(Accounts.Roles.Admin);
        Description(d => d.Produces<ReportedRidersResponse>(200).Produces(401).Produces(403), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var now = time.GetUtcNow();
        var rows = await db.Users.AsNoTracking()
            .Where(u => db.RiderReports.Any(r => r.ReportedId == u.Id))
            .OrderBy(u => u.DisplayName).ThenBy(u => u.Id)
            .Select(u => new
            {
                u.Id,
                u.DisplayName,
                u.Email,
                u.LockoutEnd,
                Reasons = db.RiderReports.Where(r => r.ReportedId == u.Id).OrderBy(r => r.CreatedAt).Select(r => r.Reason).ToList(),
            })
            .ToListAsync(ct);
        await Send.OkAsync(
            new ReportedRidersResponse([.. rows.Select(u => new ReportedRiderResponse(u.Id, u.DisplayName, u.Email ?? "", u.LockoutEnd > now, [.. u.Reasons]))]),
            ct);
    }
}

/// <summary>Closes the reports about a rider, once an admin has dealt with them or found nothing wrong.</summary>
public sealed class CloseRiderReports(VelomineDbContext db) : Endpoint<RiderIdRequest>
{
    public override void Configure()
    {
        Delete("admin/rider-reports/{id}");
        Roles(Accounts.Roles.Admin);
        Description(d => d.Produces(204).Produces(401).Produces(403), clearDefaults: true);
    }

    public override async Task HandleAsync(RiderIdRequest req, CancellationToken ct)
    {
        await db.RiderReports.Where(r => r.ReportedId == req.Id).ExecuteDeleteAsync(ct);
        await Send.NoContentAsync(ct);
    }
}
