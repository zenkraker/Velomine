using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;

namespace Velomine.Server.Features.Routes;

/// <summary>
/// Shares one of the member's own routes with their club. It is the same as setting the audience to "club", kept so a
/// client released before audiences still works.
/// </summary>
public sealed class ShareRoute(VelomineDbContext db) : Endpoint<RouteIdRequest, RouteSummaryResponse>
{
    public override void Configure()
    {
        Post("routes/{id}/share");
        Description(d => d.Produces<RouteSummaryResponse>(200).Produces(401).Produces(403).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(RouteIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        if (await RouteQueries.ClubIdAsync(db, userId, ct) is not { } clubId)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        var route = await RouteQueries.Visible(db, userId, clubId).FirstOrDefaultAsync(r => r.Id == req.Id, ct);
        if (route is null)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (route.UserId != userId)
        {
            await Send.ForbiddenAsync(ct);
            return;
        }

        if (route.HiddenBy is not null)
        {
            await Send.ForbiddenAsync(ct);
            return;
        }

        route.Audience = RouteAudiences.Club;
        route.ClubId = clubId;
        await db.SaveChangesAsync(ct);
        await Send.OkAsync(
            (await RouteQueries.Summaries(db, db.Routes.AsNoTracking().Where(r => r.Id == route.Id), userId).FirstAsync(ct)).ToResponse(), ct);
    }
}

public sealed class SetRouteAudienceRequest
{
    /// <summary>From the address.</summary>
    public Guid Id { get; set; }

    /// <summary>only_me, club (the members of the owner's club) or everyone (every signed-in rider on this server).</summary>
    public required string Audience { get; set; }
}

public sealed class SetRouteAudienceValidator : Validator<SetRouteAudienceRequest>
{
    public SetRouteAudienceValidator()
    {
        RuleFor(x => x.Audience).Must(RouteAudiences.All.Contains).WithMessage("Choose only_me, club or everyone.");
    }
}

/// <summary>
/// Changes who may see one of the member's own routes: only them, their club or everyone on this server. Only the
/// owner may, and withdrawing a share keeps the route with them. Anyone who cannot see the route gets 404; anyone who
/// can but does not own it gets 403. The club audience needs a club.
/// </summary>
public sealed class SetRouteAudience(VelomineDbContext db) : Endpoint<SetRouteAudienceRequest, RouteSummaryResponse>
{
    public override void Configure()
    {
        Put("routes/{id}/audience");
        Description(d => d.Accepts<SetRouteAudienceRequest>("application/json").Produces<RouteSummaryResponse>(200).ProducesProblem(400).Produces(401).Produces(403).Produces(404).ProducesProblem(409), clearDefaults: true);
    }

    public override async Task HandleAsync(SetRouteAudienceRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var clubId = await RouteQueries.ClubIdAsync(db, userId, ct);
        var route = await RouteQueries.Visible(db, userId, clubId).FirstOrDefaultAsync(r => r.Id == req.Id, ct);
        if (route is null)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (route.UserId != userId)
        {
            await Send.ForbiddenAsync(ct);
            return;
        }

        if (req.Audience == RouteAudiences.Club && clubId is null)
        {
            AddError(RouteQueries.NoClubMessage);
            await Send.ErrorsAsync(400, ct);
            return;
        }

        // An admin hid it from the people it was shared with: the owner can keep it to themselves, not share it again.
        if (route.HiddenBy is not null && req.Audience != RouteAudiences.OnlyMe)
        {
            AddError("An admin hid this route. It stays hidden until they show it again.");
            await Send.ErrorsAsync(409, ct);
            return;
        }

        route.Audience = req.Audience;
        route.ClubId = req.Audience == RouteAudiences.Club ? clubId : null;
        await db.SaveChangesAsync(ct);
        await Send.OkAsync(
            (await RouteQueries.Summaries(db, db.Routes.AsNoTracking().Where(r => r.Id == route.Id), userId).FirstAsync(ct)).ToResponse(), ct);
    }
}

/// <summary>
/// Takes a route out of the club's library. The owner withdraws their own; the club's owner can remove anyone's from
/// the club. In both cases the route stays with the member who added it, kept to them. A route shared with everyone is
/// withdrawn by its owner only. Everyone else cannot see the route: 404.
/// </summary>
public sealed class UnshareRoute(VelomineDbContext db) : Endpoint<RouteIdRequest>
{
    public override void Configure()
    {
        Delete("routes/{id}/share");
        Description(d => d.Produces(204).Produces(401).Produces(403).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(RouteIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var membership = await db.ClubMemberships.AsNoTracking().FirstOrDefaultAsync(m => m.UserId == userId, ct);
        var route = await RouteQueries.Visible(db, userId, membership?.ClubId).FirstOrDefaultAsync(r => r.Id == req.Id, ct);
        if (route is null)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        var clubOwnerOfTheShare = membership?.Role == ClubRoles.Owner
            && route.Audience == RouteAudiences.Club && route.ClubId == membership.ClubId;
        if (route.UserId != userId && !clubOwnerOfTheShare)
        {
            await Send.ForbiddenAsync(ct);
            return;
        }

        route.Audience = RouteAudiences.OnlyMe;
        route.ClubId = null;
        await db.SaveChangesAsync(ct);
        await Send.NoContentAsync(ct);
    }
}
