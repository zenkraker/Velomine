using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddNextPlan : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "followed_route_id",
                schema: "rides",
                table: "rides",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "route_picks",
                schema: "routes",
                columns: table => new
                {
                    user_id = table.Column<Guid>(type: "uuid", nullable: false),
                    route_id = table.Column<Guid>(type: "uuid", nullable: false),
                    picked_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_route_picks", x => new { x.user_id, x.route_id });
                    table.ForeignKey(
                        name: "fk_route_picks_routes_route_id",
                        column: x => x.route_id,
                        principalSchema: "routes",
                        principalTable: "routes",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "fk_route_picks_users_user_id",
                        column: x => x.user_id,
                        principalSchema: "accounts",
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "ix_rides_followed_route_id",
                schema: "rides",
                table: "rides",
                column: "followed_route_id");

            migrationBuilder.CreateIndex(
                name: "ix_route_picks_route_id",
                schema: "routes",
                table: "route_picks",
                column: "route_id");

            migrationBuilder.CreateIndex(
                name: "ix_route_picks_user_id_picked_at",
                schema: "routes",
                table: "route_picks",
                columns: new[] { "user_id", "picked_at" });

            migrationBuilder.AddForeignKey(
                name: "fk_rides_routes_followed_route_id",
                schema: "rides",
                table: "rides",
                column: "followed_route_id",
                principalSchema: "routes",
                principalTable: "routes",
                principalColumn: "id",
                onDelete: ReferentialAction.SetNull);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "fk_rides_routes_followed_route_id",
                schema: "rides",
                table: "rides");

            migrationBuilder.DropTable(
                name: "route_picks",
                schema: "routes");

            migrationBuilder.DropIndex(
                name: "ix_rides_followed_route_id",
                schema: "rides",
                table: "rides");

            migrationBuilder.DropColumn(
                name: "followed_route_id",
                schema: "rides",
                table: "rides");
        }
    }
}
