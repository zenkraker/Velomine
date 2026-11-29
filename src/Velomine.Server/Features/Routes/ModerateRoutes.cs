using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Notifications;

namespace Velomine.Server.Features.Routes;

/// <summary>
/// Who may moderate which routes. A club's admin (its owner) moderates the routes shared with their own club and
/// nothing else; the server's admin moderates the routes shared with everyone. The scope is part of the query, so a
/// route outside it does not exist to the moderator: another club's route is a 404, not a 403.
/// </summary>
public static class RouteModeration
{
    /// <summary>The club the member administers, or null.</summary>
    public static async Task<Guid?> AdministeredClubAsync(VelomineDbContext db, Guid userId, CancellationToken ct) =>
        await db.ClubMemberships.AsNoTracking()
            .Where(m => m.UserId == userId && m.Role == ClubRoles.Owner)
            .Select(m => (Guid?)m.ClubId)
            .FirstOrDefaultAsync(ct);

    /// <summary>The routes this moderator may see reports on, hide or show: those within their club or server scope.</summary>
    public static IQueryable<CyclingRoute> InScope(VelomineDbContext db, bool serverAdmin, Guid? adminClubId) =>
        db.Routes.Where(r =>
            (serverAdmin && (r.Audience == RouteAudiences.Everyone || r.HiddenBy == RouteHiders.Server))
            || (adminClubId != null
                && ((r.Audience == RouteAudiences.Club && r.ClubId == adminClubId)
                    || (r.HiddenBy == RouteHiders.Club && r.HiddenClubId == adminClubId))));
}

public sealed class ReportRouteRequest
{
    /// <summary>From the address.</summary>
    public Guid Id { get; set; }

    /// <summary>A short reason, at most 300 characters. Only the moderators of the route's audience read it.</summary>
    public required string Reason { get; set; }
}

public sealed class ReportRouteValidator : Validator<ReportRouteRequest>
{
    public ReportRouteValidator()
    {
        RuleFor(x => x.Reason).NotEmpty().MaximumLength(300);
    }
}

/// <summary>
/// Reports a route the caller can see. Reporting the same route twice changes nothing. The reason is stored for the
/// moderators and is never logged. A rider does not report their own route.
/// </summary>
public sealed class ReportRoute(VelomineDbContext db, TimeProvider time) : Endpoint<ReportRouteRequest>
{
    public override void Configure()
    {
        Post("routes/{id}/report");
        Description(d => d.Accepts<ReportRouteRequest>("application/json").Produces(204).ProducesProblem(400).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(ReportRouteRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var clubId = await RouteQueries.ClubIdAsync(db, userId, ct);
        var route = await RouteQueries.Visible(db, userId, clubId).AsNoTracking()
            .Select(r => new { r.Id, r.UserId })
            .FirstOrDefaultAsync(r => r.Id == req.Id, ct);
        if (route is null)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (route.UserId == userId)
        {
            AddError("This is your own route.");
            await Send.ErrorsAsync(400, ct);
            return;
        }

        if (!await db.RouteReports.AnyAsync(r => r.RouteId == route.Id && r.ReporterId == userId, ct))
        {
            db.RouteReports.Add(new RouteReport
            {
                Id = Guid.CreateVersion7(),
                RouteId = route.Id,
                ReporterId = userId,
                Reason = req.Reason.Trim(),
                CreatedAt = time.GetUtcNow(),
            });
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

/// <summary>A reported or hidden route in a moderator's scope. Reasons are the reporters' own words, oldest first.</summary>
public sealed record ReportedRouteResponse(
    Guid RouteId,
    string Name,
    string OwnerName,
    string Audience,
    string? HiddenBy,
    int ReportCount,
    string[] Reasons);

public sealed record ReportedRoutesResponse(ReportedRouteResponse[] Routes);

/// <summary>
/// The routes in the caller's moderation scope that were reported or are hidden: a club's admin gets those shared with
/// their club, the server's admin those shared with everyone. Anyone else, and every other club's admin, gets an empty
/// list.
/// </summary>
public sealed class ListRouteReports(VelomineDbContext db) : EndpointWithoutRequest<ReportedRoutesResponse>
{
    public override void Configure()
    {
        Get("routes/reports");
        Description(d => d.Produces<ReportedRoutesResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var routes = RouteModeration.InScope(db, User.IsInRole(Accounts.Roles.Admin), await RouteModeration.AdministeredClubAsync(db, userId, ct))
            .AsNoTracking()
            .Where(r => r.HiddenBy != null || db.RouteReports.Any(x => x.RouteId == r.Id));
        var rows = await routes
            .OrderByDescending(r => r.CreatedAt).ThenBy(r => r.Id)
            .Select(r => new
            {
                r.Id,
                r.Name,
                Owner = r.Owner.DisplayName,
                r.Audience,
                r.HiddenBy,
                Reasons = db.RouteReports.Where(x => x.RouteId == r.Id).OrderBy(x => x.CreatedAt).Select(x => x.Reason).ToList(),
            })
            .ToListAsync(ct);
        await Send.OkAsync(
            new ReportedRoutesResponse([.. rows.Select(r => new ReportedRouteResponse(r.Id, r.Name, r.Owner, r.Audience, r.HiddenBy, r.Reasons.Count, [.. r.Reasons]))]),
            ct);
    }
}

/// <summary>
/// Hides a route from the people it was shared with. Only its moderator may: the admin of the club it is shared with,
/// or the server's admin for a route shared with everyone. Nothing is deleted: the owner keeps the route and sees that
/// it is hidden, and is told. A route outside the caller's scope is a 404.
/// </summary>
public sealed class HideRoute(VelomineDbContext db, TimeProvider time) : Endpoint<RouteIdRequest>
{
    public override void Configure()
    {
        Post("routes/{id}/hide");
        Description(d => d.Produces(204).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(RouteIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var serverAdmin = User.IsInRole(Accounts.Roles.Admin);
        var adminClubId = await RouteModeration.AdministeredClubAsync(db, userId, ct);
        var route = await RouteModeration.InScope(db, serverAdmin, adminClubId).FirstOrDefaultAsync(r => r.Id == req.Id, ct);
        if (route is null)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (route.HiddenBy is null)
        {
            // The audience decides whose moderator it is: a route shared with the club is the club admin's.
            var byClub = route.Audience == RouteAudiences.Club;
            route.HiddenBy = byClub ? RouteHiders.Club : RouteHiders.Server;
            route.HiddenAt = time.GetUtcNow();
            route.HiddenClubId = byClub ? adminClubId : null;
            Notify.Add(db, time, route.UserId, NotificationTypes.RouteHidden, route.Name);
            await db.SaveChangesAsync(ct);
        }

        await Send.NoContentAsync(ct);
    }
}

/// <summary>Shows a hidden route again, for the moderator who hid it: that club's admin, or the server's admin.</summary>
public sealed class ShowRoute(VelomineDbContext db, TimeProvider time) : Endpoint<RouteIdRequest>
{
    public override void Configure()
    {
        Delete("routes/{id}/hide");
        Description(d => d.Produces(204).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(RouteIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var serverAdmin = User.IsInRole(Accounts.Roles.Admin);
        var adminClubId = await RouteModeration.AdministeredClubAsync(db, userId, ct);
        var route = await RouteModeration.InScope(db, serverAdmin, adminClubId).FirstOrDefaultAsync(r => r.Id == req.Id, ct);
        // Only the moderator who hid it shows it: an admin of another scope cannot undo someone else's decision.
        var mine = route is not null
            && ((route.HiddenBy == RouteHiders.Server && serverAdmin)
                || (route.HiddenBy == RouteHiders.Club && route.HiddenClubId == adminClubId && adminClubId is not null));
        if (!mine)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        route!.HiddenBy = null;
        route.HiddenAt = null;
        route.HiddenClubId = null;
        Notify.Add(db, time, route.UserId, NotificationTypes.RouteShown, route.Name);
        await db.SaveChangesAsync(ct);
        await Send.NoContentAsync(ct);
    }
}
