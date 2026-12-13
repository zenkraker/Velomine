using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Accounts;

/// <summary>The critical power in watts and W′ in joules the rider measured. Both are always sent together.</summary>
public sealed record SetCriticalPowerRequest(int CriticalPowerW, int WPrimeJ);

public sealed class SetCriticalPowerValidator : Validator<SetCriticalPowerRequest>
{
    public SetCriticalPowerValidator()
    {
        RuleFor(x => x.CriticalPowerW).InclusiveBetween(50, 600);
        RuleFor(x => x.WPrimeJ).InclusiveBetween(3000, 50_000);
    }
}

/// <summary>
/// Sets the rider's own critical power and W′. Every W′ balance uses them in place of the fit from the power curve
/// until they are cleared. Not in the demo lock: a visitor's numbers change no other visitor's account.
/// </summary>
public sealed class SetCriticalPower(VelomineDbContext db, TimeProvider time) : Endpoint<SetCriticalPowerRequest>
{
    public override void Configure()
    {
        Put("accounts/me/critical-power");
        Description(d => d
            .Accepts<SetCriticalPowerRequest>("application/json")
            .Produces(204)
            .ProducesProblem(400)
            .Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(SetCriticalPowerRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        user.CriticalPowerW = req.CriticalPowerW;
        user.WPrimeJ = req.WPrimeJ;
        user.CriticalPowerSetAt = time.GetUtcNow();
        await db.SaveChangesAsync(ct);
        await Send.NoContentAsync(ct);
    }
}

/// <summary>Back to the fit: the rider's own critical power, W′ and the day they set them are all removed.</summary>
public sealed class ClearCriticalPower(VelomineDbContext db) : EndpointWithoutRequest
{
    public override void Configure()
    {
        Delete("accounts/me/critical-power");
        Description(d => d.Produces(204).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        user.CriticalPowerW = null;
        user.WPrimeJ = null;
        user.CriticalPowerSetAt = null;
        await db.SaveChangesAsync(ct);
        await Send.NoContentAsync(ct);
    }
}
