using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Admin;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Bikes;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Connections;
using Velomine.Server.Features.Moderation;
using Velomine.Server.Features.Notifications;
using Velomine.Server.Features.Privacy;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Import;
using Velomine.Server.Features.Routes;
using Velomine.Server.Features.Sharing;
using Velomine.Server.Features.Supporter;
using Velomine.Server.Features.Training;
using Velomine.Server.Features.Wellbeing;

namespace Velomine.Server.Data;

/// <summary>
/// The one DbContext. Each feature area keeps its tables in its own PostgreSQL schema:
/// accounts is the default here; other areas name their schema in their own entity configuration.
/// </summary>
public sealed partial class VelomineDbContext(DbContextOptions<VelomineDbContext> options)
    : IdentityDbContext<User, IdentityRole<Guid>, Guid>(options)
{
    public DbSet<Ride> Rides => Set<Ride>();

    public DbSet<RideStreams> RideStreams => Set<RideStreams>();

    public DbSet<RidePowerBest> RidePowerBests => Set<RidePowerBest>();

    public DbSet<RideLap> RideLaps => Set<RideLap>();

    public DbSet<RideImport> RideImports => Set<RideImport>();

    public DbSet<ServiceConnection> ServiceConnections => Set<ServiceConnection>();

    public DbSet<ConnectionActivity> ConnectionActivities => Set<ConnectionActivity>();

    public DbSet<Bike> Bikes => Set<Bike>();

    public DbSet<BikeComponent> BikeComponents => Set<BikeComponent>();

    public DbSet<MaintenanceReminder> MaintenanceReminders => Set<MaintenanceReminder>();

    public DbSet<ServiceEntry> ServiceEntries => Set<ServiceEntry>();

    public DbSet<Part> Parts => Set<Part>();

    public DbSet<CatalogueMeta> CatalogueMeta => Set<CatalogueMeta>();

    public DbSet<PartContribution> PartContributions => Set<PartContribution>();

    public DbSet<CatalogueConflict> CatalogueConflicts => Set<CatalogueConflict>();

    public DbSet<BikeTemplate> BikeTemplates => Set<BikeTemplate>();

    public DbSet<BikeTemplatePart> BikeTemplateParts => Set<BikeTemplatePart>();

    public DbSet<Goal> Goals => Set<Goal>();

    public DbSet<ServerSettings> ServerSettings => Set<ServerSettings>();

    public DbSet<Notification> Notifications => Set<Notification>();

    public DbSet<Club> Clubs => Set<Club>();

    public DbSet<ClubMembership> ClubMemberships => Set<ClubMembership>();

    public DbSet<ClubJoinRequest> ClubJoinRequests => Set<ClubJoinRequest>();

    public DbSet<ShareGrant> ShareGrants => Set<ShareGrant>();

    public DbSet<ShareView> ShareViews => Set<ShareView>();

    public DbSet<DailyCheckIn> DailyCheckIns => Set<DailyCheckIn>();

    public DbSet<RideFeel> RideFeels => Set<RideFeel>();

    public DbSet<PrivacySettings> PrivacySettings => Set<PrivacySettings>();

    public DbSet<PrivacyZone> PrivacyZones => Set<PrivacyZone>();


    public DbSet<CyclingRoute> Routes => Set<CyclingRoute>();

    public DbSet<RouteLine> RouteLines => Set<RouteLine>();

    public DbSet<RouteReport> RouteReports => Set<RouteReport>();

    public DbSet<RiderBlock> RiderBlocks => Set<RiderBlock>();

    public DbSet<RiderReport> RiderReports => Set<RiderReport>();

    public DbSet<RouteProfile> RouteProfiles => Set<RouteProfile>();

    public DbSet<RoutePick> RoutePicks => Set<RoutePick>();

    public DbSet<PlannedRide> PlannedRides => Set<PlannedRide>();

    public DbSet<RideSignUp> RideSignUps => Set<RideSignUp>();

    public DbSet<CalendarFeed> CalendarFeeds => Set<CalendarFeed>();

    public DbSet<Licence> SupporterLicences => Set<Licence>();

    public DbSet<FtpHistory> FtpHistory => Set<FtpHistory>();

    public DbSet<FtpSuggestion> FtpSuggestions => Set<FtpSuggestion>();

    public DbSet<HeartRateSuggestion> HeartRateSuggestions => Set<HeartRateSuggestion>();

    public DbSet<HeartRateHistory> HeartRateHistory => Set<HeartRateHistory>();

    public DbSet<TrainingEvent> Events => Set<TrainingEvent>();

    public DbSet<LongTermGoal> LongTermGoals => Set<LongTermGoal>();

    public DbSet<TrainingPlan> TrainingPlans => Set<TrainingPlan>();

    public DbSet<TrainingSession> TrainingSessions => Set<TrainingSession>();

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);
        builder.HasDefaultSchema("accounts");

        builder.Entity<User>().ToTable("users", t =>
        {
            t.HasCheckConstraint("ck_users_first_day_of_week", "first_day_of_week BETWEEN 0 AND 6");
            t.HasCheckConstraint("ck_users_ftp_w", "ftp_w BETWEEN 30 AND 1000");
            t.HasCheckConstraint("ck_users_critical_power_w", "critical_power_w BETWEEN 50 AND 600");
            t.HasCheckConstraint("ck_users_w_prime_j", "w_prime_j BETWEEN 3000 AND 50000");
            // The rider's own critical power, W′ and the day they set them are all there or none.
            t.HasCheckConstraint("ck_users_critical_power_together",
                "(critical_power_w IS NULL) = (w_prime_j IS NULL) AND (critical_power_w IS NULL) = (critical_power_set_at IS NULL)");
            t.HasCheckConstraint("ck_users_weight_kg", "weight_kg BETWEEN 20 AND 300");
            t.HasCheckConstraint("ck_users_max_heart_rate", "max_heart_rate BETWEEN 100 AND 240");
            t.HasCheckConstraint("ck_users_max_heart_rate_bpm", "max_heart_rate_bpm BETWEEN 120 AND 230");
            t.HasCheckConstraint("ck_users_threshold_heart_rate_bpm", "threshold_heart_rate_bpm BETWEEN 90 AND 220");
            // A number has a source exactly when it has a value, and only a measured number names a ride.
            t.HasCheckConstraint("ck_users_max_heart_rate_source", "(max_heart_rate_bpm IS NULL) = (max_heart_rate_source IS NULL)");
            t.HasCheckConstraint("ck_users_max_heart_rate_source_value", "max_heart_rate_source IN ('manual', 'measured')");
            t.HasCheckConstraint("ck_users_max_heart_rate_ride", "max_heart_rate_ride_id IS NULL OR max_heart_rate_source = 'measured'");
            t.HasCheckConstraint("ck_users_threshold_heart_rate_source", "(threshold_heart_rate_bpm IS NULL) = (threshold_heart_rate_source IS NULL)");
            t.HasCheckConstraint("ck_users_threshold_heart_rate_source_value", "threshold_heart_rate_source IN ('manual', 'measured')");
            t.HasCheckConstraint("ck_users_threshold_heart_rate_ride", "threshold_heart_rate_ride_id IS NULL OR threshold_heart_rate_source = 'measured'");
            t.HasCheckConstraint("ck_users_birth_year", "birth_year IS NULL OR birth_year BETWEEN 1900 AND 2200");
            t.HasCheckConstraint("ck_users_units", "units IN ('metric', 'imperial')");
            t.HasCheckConstraint("ck_users_rider_mode", "rider_mode IS NULL OR rider_mode IN ('just_riding', 'with_goals', 'training')");
            // Custom bounds are all there or none: six of the FTP, four of a heart-rate reference.
            t.HasCheckConstraint("ck_users_power_zone_bounds", "power_zone_bounds IS NULL OR cardinality(power_zone_bounds) = 6");
            t.HasCheckConstraint("ck_users_heart_rate_max_zone_bounds", "heart_rate_max_zone_bounds IS NULL OR cardinality(heart_rate_max_zone_bounds) = 4");
            t.HasCheckConstraint("ck_users_heart_rate_threshold_zone_bounds", "heart_rate_threshold_zone_bounds IS NULL OR cardinality(heart_rate_threshold_zone_bounds) = 4");
        });
        builder.Entity<User>().Property(u => u.TimeZone).HasMaxLength(64);
        builder.Entity<User>().Property(u => u.Language).HasMaxLength(8);
        builder.Entity<User>().Property(u => u.Units).HasMaxLength(8).HasDefaultValue("metric");
        builder.Entity<User>().Property(u => u.RiderMode).HasMaxLength(16);
        // A ride can be deleted: the number stays measured and loses the ride that showed it.
        builder.Entity<User>().HasOne<Ride>().WithMany()
            .HasForeignKey(u => u.MaxHeartRateRideId).OnDelete(DeleteBehavior.SetNull);
        builder.Entity<User>().HasOne<Ride>().WithMany()
            .HasForeignKey(u => u.ThresholdHeartRateRideId).OnDelete(DeleteBehavior.SetNull);
        builder.Entity<IdentityRole<Guid>>().ToTable("roles");
        builder.Entity<IdentityUserRole<Guid>>().ToTable("user_roles");
        builder.Entity<IdentityUserClaim<Guid>>().ToTable("user_claims");
        builder.Entity<IdentityUserLogin<Guid>>().ToTable("user_logins");
        builder.Entity<IdentityUserToken<Guid>>().ToTable("user_tokens");
        builder.Entity<IdentityRoleClaim<Guid>>().ToTable("role_claims");

        // Each feature area's entity configurations live in its own folder and name their own schema.
        builder.ApplyConfigurationsFromAssembly(typeof(VelomineDbContext).Assembly);

        SnakeCaseNames(builder);
    }

    // EF Core has no built-in snake_case naming; the postgres skill asks for it.
    private static void SnakeCaseNames(ModelBuilder builder)
    {
        foreach (var entity in builder.Model.GetEntityTypes())
        {
            foreach (var property in entity.GetProperties())
            {
                // A uint concurrency token is PostgreSQL's built-in "xmin" column; Npgsql names it later, so leave it alone.
                if (property.IsConcurrencyToken && property.ClrType == typeof(uint)) continue;
                property.SetColumnName(Snake(property.GetColumnName()));
            }
            foreach (var key in entity.GetKeys())
                key.SetName(Snake(key.GetName()!));
            foreach (var foreignKey in entity.GetForeignKeys())
                foreignKey.SetConstraintName(Snake(foreignKey.GetConstraintName()!));
            foreach (var index in entity.GetIndexes())
                index.SetDatabaseName(Snake(index.GetDatabaseName()!));
        }
    }

    private static string Snake(string name) => WordBoundary().Replace(name, "$1_$2").ToLowerInvariant();

    [GeneratedRegex("([a-z0-9])([A-Z])")]
    private static partial Regex WordBoundary();
}
