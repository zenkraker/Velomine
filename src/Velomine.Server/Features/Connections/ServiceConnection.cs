using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Connections;

/// <summary>The services a rider can connect; also what <see cref="Rides.Ride.Source"/> says for a ride that came from one.</summary>
public static class ConnectionServices
{
    public const string Wahoo = "wahoo";
    public const string Hammerhead = "hammerhead";
    public const string Garmin = "garmin";
}

/// <summary>Why the last check for new rides did not work. Null on the connection when it did.</summary>
public static class ConnectionErrors
{
    /// <summary>The service no longer accepts the approval: only the rider can fix it, by connecting again.</summary>
    public const string Reconnect = "reconnect";

    /// <summary>The service did not answer, or answered with an error. Tried again by itself.</summary>
    public const string Unavailable = "unavailable";
}

/// <summary>A rider's approval for this server to read their rides at another service. One per rider and service.</summary>
public sealed class ServiceConnection
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    /// <summary>One of <see cref="ConnectionServices"/>.</summary>
    public string Service { get; set; } = "";

    /// <summary>The rider's id at the service; a webhook names the rider by it.</summary>
    public string ExternalUserId { get; set; } = "";

    /// <summary>Encrypted with Data Protection; read and written only by <see cref="ConnectionTokens"/>.</summary>
    public string AccessToken { get; set; } = "";

    /// <summary>Encrypted like <see cref="AccessToken"/>.</summary>
    public string RefreshToken { get; set; } = "";

    public DateTimeOffset AccessTokenExpiresAt { get; set; }

    public DateTimeOffset ConnectedAt { get; set; }

    /// <summary>When the service was last read to the end without an error.</summary>
    public DateTimeOffset? LastSyncAt { get; set; }

    /// <summary>One of <see cref="ConnectionErrors"/>, or null.</summary>
    public string? Error { get; set; }

    /// <summary>When to look for new rides next; null while the rider has to connect again.</summary>
    public DateTimeOffset? NextCheckAt { get; set; }

    /// <summary>Whether the rides from before the connection are all in. Until then every page is read, not just the newest.</summary>
    public bool HistoryDone { get; set; }
}

/// <summary>
/// An activity that was already taken from the service, or that waits to be. Kept apart from the ride, so a ride the rider deleted here is
/// not brought back by the next check.
/// </summary>
public sealed class ConnectionActivity
{
    public Guid ConnectionId { get; set; }

    public string ExternalId { get; set; } = "";

    /// <summary>
    /// Where a file that a webhook announced waits to be downloaded, encrypted like the tokens; null once it was taken.
    /// </summary>
    public string? FileUrl { get; set; }
}

public static class ConnectionQueries
{
    /// <summary>
    /// A webhook says the rider has something new. Their activities are then read from the service itself (see
    /// ConnectionSync), so a forged message can at worst cause an extra check.
    /// </summary>
    public static Task MakeDueAsync(this VelomineDbContext db, string service, string externalUserId, DateTimeOffset now, CancellationToken ct) =>
        // A connection that waits for the rider has no next check, and a webhook does not give it one.
        db.ServiceConnections
            .Where(c => c.Service == service && c.ExternalUserId == externalUserId && c.NextCheckAt != null)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.NextCheckAt, now), ct);
}

public sealed class ConnectionsConfiguration : IEntityTypeConfiguration<ServiceConnection>, IEntityTypeConfiguration<ConnectionActivity>
{
    public void Configure(EntityTypeBuilder<ServiceConnection> connection)
    {
        connection.ToTable("connections", "connections", t =>
            t.HasCheckConstraint("ck_connections_error", "error IN ('reconnect', 'unavailable')"));
        connection.HasKey(c => c.Id);
        connection.Property(c => c.Service).HasMaxLength(16);
        connection.Property(c => c.ExternalUserId).HasMaxLength(64);
        connection.Property(c => c.Error).HasMaxLength(16);
        connection.HasOne<User>().WithMany().HasForeignKey(c => c.UserId).OnDelete(DeleteBehavior.Cascade);
        connection.HasIndex(c => new { c.UserId, c.Service }).IsUnique();
        // A webhook finds the rider by the service's own id. Not unique: two members may share one account there.
        connection.HasIndex(c => new { c.Service, c.ExternalUserId });
        connection.HasIndex(c => c.NextCheckAt);
    }

    public void Configure(EntityTypeBuilder<ConnectionActivity> activity)
    {
        activity.ToTable("activities", "connections");
        activity.HasKey(a => new { a.ConnectionId, a.ExternalId });
        activity.Property(a => a.ExternalId).HasMaxLength(64);
        activity.HasOne<ServiceConnection>().WithMany().HasForeignKey(a => a.ConnectionId).OnDelete(DeleteBehavior.Cascade);
    }
}
