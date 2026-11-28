using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Tests;

/// <summary>
/// The migration that enables pgvector (ADR 0002). An empty database gets the extension, and a database one migration
/// behind gets it too without losing a row.
/// </summary>
public sealed class VectorExtensionTests(PostgresFixture postgres)
{
    private const string BeforeVector = "20261128203947_PlanGoalDateAndMovedFrom";

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    [Fact]
    public async Task VectorExtension_ShouldBeInstalled_WhenAnEmptyDatabaseIsMigrated()
    {
        var connection = await postgres.CreateEmptyDatabaseAsync();
        try
        {
            var options = new DbContextOptionsBuilder<VelomineDbContext>().UseNpgsql(connection).Options;
            await using var db = new VelomineDbContext(options);
            await db.Database.MigrateAsync(Ct);

            Assert.Equal(["vector"], await InstalledExtensions(db));
        }
        finally
        {
            await postgres.DropDatabaseAsync(connection);
        }
    }

    [Fact]
    public async Task VectorExtension_ShouldKeepEveryRow_WhenUpgradingFromThePreviousMigration()
    {
        var connection = await postgres.CreateEmptyDatabaseAsync();
        try
        {
            var options = new DbContextOptionsBuilder<VelomineDbContext>().UseNpgsql(connection).Options;
            await using var db = new VelomineDbContext(options);
            var migrator = db.Database.GetService<IMigrator>();

            // The database as the release before this one left it, with a member in it.
            await migrator.MigrateAsync(BeforeVector, Ct);
            var user = new User
            {
                UserName = "vector@test.local",
                Email = "vector@test.local",
                DisplayName = "Vector Rider",
                IsApproved = true,
                CreatedAt = DateTimeOffset.UnixEpoch,
            };
            db.Users.Add(user);
            await db.SaveChangesAsync(Ct);
            Assert.Empty(await InstalledExtensions(db));

            await migrator.MigrateAsync(cancellationToken: Ct);

            Assert.Equal(["vector"], await InstalledExtensions(db));
            Assert.True(await db.Users.AnyAsync(u => u.Id == user.Id, Ct));
        }
        finally
        {
            await postgres.DropDatabaseAsync(connection);
        }
    }

    private static Task<List<string>> InstalledExtensions(VelomineDbContext db) =>
        db.Database.SqlQuery<string>($"SELECT extname FROM pg_extension WHERE extname = 'vector'").ToListAsync(Ct);
}
