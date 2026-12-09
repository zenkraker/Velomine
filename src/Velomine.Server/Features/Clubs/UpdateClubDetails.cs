using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Clubs;

public sealed class UpdateClubDetailsRequest
{
    /// <summary>What the club calls its home, up to 100 characters. Empty or missing clears it.</summary>
    public string? HomeBase { get; set; }

    /// <summary>What the club mostly rides: road, gravel, mountain or track. Missing clears it.</summary>
    public string? PrimaryDiscipline { get; set; }

    /// <summary>How riders browsing clubs get in: open, request or code.</summary>
    public required string JoinPolicy { get; set; }
}

public sealed class UpdateClubDetailsValidator : Validator<UpdateClubDetailsRequest>
{
    public UpdateClubDetailsValidator()
    {
        RuleFor(x => x.HomeBase).MaximumLength(100);
        RuleFor(x => x.PrimaryDiscipline).Must(v => v is null || Disciplines.All.Contains(v))
            .WithMessage("The discipline must be road, gravel, mountain or track.");
        RuleFor(x => x.JoinPolicy).Must(v => JoinPolicies.All.Contains(v))
            .WithMessage("The join policy must be open, request or code.");
    }
}

/// <summary>
/// The owner changes what the club says about itself and how browsers get in. Requests already waiting stay with the
/// owner to answer whatever the policy becomes; only new asks follow the new policy.
/// </summary>
public sealed class UpdateClubDetails(VelomineDbContext db, TimeProvider time) : Endpoint<UpdateClubDetailsRequest, MyClubResponse>
{
    public override void Configure()
    {
        Put("club/details");
        Description(d => d.Accepts<UpdateClubDetailsRequest>("application/json").Produces<MyClubResponse>(200).ProducesProblem(400).Produces(401).Produces(403).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(UpdateClubDetailsRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var membership = await db.ClubMemberships.Include(m => m.Club)
            .FirstOrDefaultAsync(m => m.UserId == userId, ct);
        if (membership is null)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (membership.Role != ClubRoles.Owner)
        {
            await Send.ForbiddenAsync(ct);
            return;
        }

        membership.Club.HomeBase = string.IsNullOrWhiteSpace(req.HomeBase) ? null : req.HomeBase.Trim();
        membership.Club.PrimaryDiscipline = req.PrimaryDiscipline;
        membership.Club.JoinPolicy = req.JoinPolicy;
        await db.SaveChangesAsync(ct);

        await Send.OkAsync(new MyClubResponse(await ClubQueries.MyClubAsync(db, time, userId, ct), false), ct);
    }
}
