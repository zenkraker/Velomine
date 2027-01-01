using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Routes;

namespace Velomine.Server.Features.Moderation;

/// <summary>
/// One rider blocked another. It works both ways: neither sees the other's shared routes, nor anything the other
/// shared with a club they are both in. Only the one who blocked knows, and only they can undo it.
/// </summary>
public sealed class RiderBlock
{
    public Guid BlockerId { get; set; }

    public Guid BlockedId { get; set; }

    public User Blocked { get; set; } = null!;

    public DateTimeOffset CreatedAt { get; set; }
}

/// <summary>A rider's report about another rider. One per pair; its text goes to the server's admins only and is never logged.</summary>
public sealed class RiderReport
{
    public Guid ReporterId { get; set; }

    public Guid ReportedId { get; set; }

    public string Reason { get; set; } = "";

    public DateTimeOffset CreatedAt { get; set; }
}

public sealed class ModerationConfiguration : IEntityTypeConfiguration<RiderBlock>, IEntityTypeConfiguration<RiderReport>
{
    public void Configure(EntityTypeBuilder<RiderBlock> block)
    {
        block.ToTable("rider_blocks", "moderation", t => t.HasCheckConstraint("ck_rider_blocks_other", "blocker_id <> blocked_id"));
        block.HasKey(b => new { b.BlockerId, b.BlockedId });
        block.HasOne<User>().WithMany().HasForeignKey(b => b.BlockerId).OnDelete(DeleteBehavior.Cascade);
        block.HasOne(b => b.Blocked).WithMany().HasForeignKey(b => b.BlockedId).OnDelete(DeleteBehavior.Cascade);
        block.HasIndex(b => b.BlockedId);
    }

    public void Configure(EntityTypeBuilder<RiderReport> report)
    {
        report.ToTable("rider_reports", "moderation", t =>
        {
            t.HasCheckConstraint("ck_rider_reports_other", "reporter_id <> reported_id");
            t.HasCheckConstraint("ck_rider_reports_reason", "char_length(btrim(reason)) > 0");
        });
        report.HasKey(r => new { r.ReporterId, r.ReportedId });
        report.Property(r => r.Reason).HasMaxLength(300);
        report.HasOne<User>().WithMany().HasForeignKey(r => r.ReporterId).OnDelete(DeleteBehavior.Cascade);
        report.HasOne<User>().WithMany().HasForeignKey(r => r.ReportedId).OnDelete(DeleteBehavior.Cascade);
        report.HasIndex(r => r.ReportedId);
    }
}

public static class RiderBlocks
{
    /// <summary>Everyone this rider blocked or is blocked by.</summary>
    public static IQueryable<Guid> Of(VelomineDbContext db, Guid userId) =>
        db.RiderBlocks.Where(b => b.BlockerId == userId || b.BlockedId == userId)
            .Select(b => b.BlockerId == userId ? b.BlockedId : b.BlockerId);

    /// <summary>
    /// Whether the caller has met this rider: in their club, through a route they may see, or by having blocked them
    /// already. Anyone else is a 404, so an id cannot be used to find out who has an account.
    /// </summary>
    public static async Task<bool> KnowsAsync(VelomineDbContext db, Guid userId, Guid otherId, CancellationToken ct)
    {
        var clubId = await RouteQueries.ClubIdAsync(db, userId, ct);
        return (clubId != null && await db.ClubMemberships.AnyAsync(m => m.ClubId == clubId && m.UserId == otherId, ct))
            || await RouteQueries.Visible(db, userId, clubId).AnyAsync(r => r.UserId == otherId, ct)
            || await db.RiderBlocks.AnyAsync(b => b.BlockerId == userId && b.BlockedId == otherId, ct);
    }
}
