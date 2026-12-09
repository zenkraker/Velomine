using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Clubs;

public sealed class NearbyClubsRequest
{
    /// <summary>Where the rider is now. Sent in the body so it stays out of access logs.</summary>
    public double Latitude { get; set; }

    public double Longitude { get; set; }

    /// <summary>How far to look, 1 to 200 km.</summary>
    public int RadiusKm { get; set; } = 50;

    /// <summary>Part of a club's name, up to 100 characters; case is ignored and % and _ are taken as typed. Empty or missing lists every club.</summary>
    public string? Search { get; set; }

    /// <summary>Only clubs of this discipline: road, gravel, mountain or track. Empty or missing lists every discipline.</summary>
    public string? Discipline { get; set; }
}

public sealed class NearbyClubsValidator : Validator<NearbyClubsRequest>
{
    public NearbyClubsValidator()
    {
        RuleFor(x => x.Latitude).InclusiveBetween(-90, 90);
        RuleFor(x => x.Longitude).InclusiveBetween(-180, 180);
        RuleFor(x => x.RadiusKm).InclusiveBetween(1, 200);
        RuleFor(x => x.Search).MaximumLength(100);
        RuleFor(x => x.Discipline).Must(v => v is null || Disciplines.All.Contains(v))
            .WithMessage("The discipline must be road, gravel, mountain or track.");
    }
}

/// <summary>
/// A discoverable club, with a rounded distance and no exact position. Only what the club itself says and counts: no
/// member is named. <c>RidesPerWeek</c> is the club's planned rides of the last four weeks, cancelled ones left out,
/// averaged over a week and rounded to one decimal.
/// </summary>
public sealed record NearbyClubResponse(
    Guid Id,
    string Name,
    int MemberCount,
    double DistanceKm,
    string? HomeBase,
    string? Discipline,
    double RidesPerWeek,
    string JoinPolicy);

public sealed record NearbyClubsResponse(NearbyClubResponse[] Clubs);

/// <summary>Active, discoverable clubs within the radius, nearest first. Only the owner opens a club to discovery.</summary>
public sealed class NearbyClubs(VelomineDbContext db, TimeProvider time) : Endpoint<NearbyClubsRequest, NearbyClubsResponse>
{
    private const int MaxResults = 50;
    private const int ActivityWeeks = 4;

    public override void Configure()
    {
        Post("club/nearby");
        Description(d => d.Accepts<NearbyClubsRequest>("application/json").Produces<NearbyClubsResponse>(200).ProducesProblem(400).Produces(401).ProducesProblem(409), clearDefaults: true);
    }

    public override async Task HandleAsync(NearbyClubsRequest req, CancellationToken ct)
    {
        // Discovery is for riders looking for a club; someone who already has one is not shown the others.
        if (await db.ClubMemberships.AnyAsync(m => m.UserId == User.UserId(), ct))
        {
            AddError("You are already in a club.");
            await Send.ErrorsAsync(409, ct);
            return;
        }

        var now = time.GetUtcNow();
        var since = now.AddDays(-7 * ActivityWeeks);
        var search = req.Search?.Trim();

        var query = db.Clubs.AsNoTracking()
            .Where(c => c.IsActive && c.IsDiscoverable && c.Latitude != null && c.Longitude != null);
        if (req.Discipline is { } discipline) query = query.Where(c => c.PrimaryDiscipline == discipline);
        if (!string.IsNullOrEmpty(search))
        {
            // ILIKE with an escape character: a typed % or _ finds a % or _, never every club.
            var pattern = "%" + search.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_") + "%";
            query = query.Where(c => EF.Functions.ILike(c.Name, pattern, "\\"));
        }

        var clubs = await query
            .Select(c => new
            {
                c.Id,
                c.Name,
                c.Latitude,
                c.Longitude,
                c.HomeBase,
                c.PrimaryDiscipline,
                c.JoinPolicy,
                MemberCount = c.Memberships.Count,
                Planned = db.PlannedRides.Count(p => p.ClubId == c.Id && p.CancelledAt == null && p.StartsAt >= since && p.StartsAt < now),
            })
            .ToListAsync(ct);

        var nearby = clubs
            .Select(c => new NearbyClubResponse(
                c.Id,
                c.Name,
                c.MemberCount,
                // Whole kilometres: enough to choose, too coarse to pin the club down by triangulating.
                Math.Round(Geo.Kilometres(req.Latitude, req.Longitude, c.Latitude!.Value, c.Longitude!.Value)),
                c.HomeBase,
                c.PrimaryDiscipline,
                Math.Round((double)c.Planned / ActivityWeeks, 1),
                c.JoinPolicy))
            .Where(c => c.DistanceKm <= req.RadiusKm)
            .OrderBy(c => c.DistanceKm)
            .ThenBy(c => c.Name, StringComparer.OrdinalIgnoreCase)
            .Take(MaxResults)
            .ToArray();

        await Send.OkAsync(new NearbyClubsResponse(nearby), ct);
    }
}
