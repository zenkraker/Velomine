using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Training;

/// <summary>The ride a ridden session names, as the rider's week and the coach's view show it.</summary>
public sealed record SessionRide(Guid Id, string? Title, double? MovingS, double? DistanceM, double? ElevationGainM)
{
    /// <summary>The ride's moving time in whole minutes; null when it has none.</summary>
    public int? Minutes => MovingS is { } seconds ? (int)Math.Round(seconds / 60.0) : null;
}

/// <summary>The rides of a week's sessions, read once for the whole week by the member's id so no other member's ride is reachable.</summary>
public sealed class SessionRides
{
    private readonly Dictionary<Guid, SessionRide> _byId;

    private SessionRides(Dictionary<Guid, SessionRide> byId) => _byId = byId;

    public static async Task<SessionRides> LoadAsync(
        VelomineDbContext db, Guid userId, IEnumerable<TrainingSession> sessions, CancellationToken ct)
    {
        var rideIds = sessions.Where(s => s.RideId is not null).Select(s => s.RideId!.Value).ToList();
        var rides = await db.Rides.AsNoTracking()
            .Where(r => r.UserId == userId && rideIds.Contains(r.Id))
            .Select(r => new SessionRide(r.Id, r.Title, r.MovingS, r.DistanceM, r.ElevationGainM))
            .ToDictionaryAsync(r => r.Id, ct);
        return new SessionRides(rides);
    }

    public SessionRide? Of(TrainingSession session) =>
        session.RideId is { } id && _byId.TryGetValue(id, out var ride) ? ride : null;
}
