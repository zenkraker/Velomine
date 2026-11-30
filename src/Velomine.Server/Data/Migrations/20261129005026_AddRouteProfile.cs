using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddRouteProfile : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "route_profiles",
                schema: "routes",
                columns: table => new
                {
                    route_id = table.Column<Guid>(type: "uuid", nullable: false),
                    analysis_version = table.Column<int>(type: "integer", nullable: false),
                    analysed_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    distance_m = table.Column<double>(type: "double precision", nullable: false),
                    climbing_m = table.Column<double>(type: "double precision", nullable: true),
                    has_elevation = table.Column<bool>(type: "boolean", nullable: false),
                    steepest_grade_pct = table.Column<double>(type: "double precision", nullable: true),
                    longest_climb_m = table.Column<double>(type: "double precision", nullable: true),
                    is_loop = table.Column<bool>(type: "boolean", nullable: false),
                    estimated_time_s = table.Column<double>(type: "double precision", nullable: true),
                    min_latitude = table.Column<double>(type: "double precision", nullable: false),
                    max_latitude = table.Column<double>(type: "double precision", nullable: false),
                    min_longitude = table.Column<double>(type: "double precision", nullable: false),
                    max_longitude = table.Column<double>(type: "double precision", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_route_profiles", x => x.route_id);
                    table.CheckConstraint("ck_route_profiles_distance_m", "distance_m >= 0");
                    table.CheckConstraint("ck_route_profiles_version", "analysis_version >= 0");
                    table.ForeignKey(
                        name: "fk_route_profiles_routes_route_id",
                        column: x => x.route_id,
                        principalSchema: "routes",
                        principalTable: "routes",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            // The 18-number profile vector (docs/training-models.md S3). The project maps no vector package, so the column is
            // added here and read and written with SQL; null means the line had no elevation.
            migrationBuilder.Sql("ALTER TABLE routes.route_profiles ADD COLUMN profile_vector vector(18);");

            migrationBuilder.CreateIndex(
                name: "ix_route_profiles_analysis_version",
                schema: "routes",
                table: "route_profiles",
                column: "analysis_version");

            migrationBuilder.CreateIndex(
                name: "ix_route_profiles_min_latitude_max_latitude_min_longitude_max_~",
                schema: "routes",
                table: "route_profiles",
                columns: new[] { "min_latitude", "max_latitude", "min_longitude", "max_longitude" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "route_profiles",
                schema: "routes");
        }
    }
}
