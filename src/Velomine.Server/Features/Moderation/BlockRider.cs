using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Moderation;

public sealed class RiderIdRequest
{
    public Guid Id { get; set; }
}

public sealed record BlockedRiderResponse(Guid UserId, string DisplayName);

public sealed record BlockedRidersResponse(BlockedRiderResponse[] Riders);

/// <summary>Blocks a rider the caller has met. Blocking twice changes nothing, and the other rider is not told.</summary>
public sealed class BlockRider(VelomineDbContext db, TimeProvider time) : Endpoint<RiderIdRequest>
{
    public override void Configure()
    {
        Put("riders/{id}/block");
        Description(d => d.Produces(204).ProducesProblem(400).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(RiderIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        if (req.Id == userId)
        {
            AddError("You cannot block yourself.");
            await Send.ErrorsAsync(400, ct);
            return;
        }

        if (!await RiderBlocks.KnowsAsync(db, userId, req.Id, ct))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (!await db.RiderBlocks.AnyAsync(b => b.BlockerId == userId && b.BlockedId == req.Id, ct))
        {
            db.RiderBlocks.Add(new RiderBlock { BlockerId = userId, BlockedId = req.Id, CreatedAt = time.GetUtcNow() });
            try
            {
                await db.SaveChangesAsync(ct);
            }
            catch (DbUpdateException)
            {
                // The same block arrived at the same moment: it is already there.
            }
        }

        await Send.NoContentAsync(ct);
    }
}

/// <summary>Takes back the caller's own block. A block made by the other rider stays, and is not mentioned.</summary>
public sealed class UnblockRider(VelomineDbContext db) : Endpoint<RiderIdRequest>
{
    public override void Configure()
    {
        Delete("riders/{id}/block");
        Description(d => d.Produces(204).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(RiderIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        await db.RiderBlocks.Where(b => b.BlockerId == userId && b.BlockedId == req.Id).ExecuteDeleteAsync(ct);
        await Send.NoContentAsync(ct);
    }
}

/// <summary>The riders the caller blocked, by name.</summary>
public sealed class ListBlockedRiders(VelomineDbContext db) : EndpointWithoutRequest<BlockedRidersResponse>
{
    public override void Configure()
    {
        Get("riders/blocked");
        Description(d => d.Produces<BlockedRidersResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var riders = await db.RiderBlocks.AsNoTracking()
            .Where(b => b.BlockerId == userId)
            .OrderBy(b => b.Blocked.DisplayName)
            .Select(b => new BlockedRiderResponse(b.BlockedId, b.Blocked.DisplayName))
            .ToArrayAsync(ct);
        await Send.OkAsync(new BlockedRidersResponse(riders), ct);
    }
}
