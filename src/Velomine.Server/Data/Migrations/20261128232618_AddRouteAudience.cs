using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddRouteAudience : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "audience",
                schema: "routes",
                table: "routes",
                type: "character varying(16)",
                maxLength: 16,
                nullable: false,
                defaultValue: "only_me");

            // A route in a club's library before this migration is shared with that club.
            migrationBuilder.Sql("UPDATE routes.routes SET audience = 'club' WHERE club_id IS NOT NULL;");

            migrationBuilder.CreateIndex(
                name: "ix_routes_audience_created_at",
                schema: "routes",
                table: "routes",
                columns: new[] { "audience", "created_at" });

            migrationBuilder.AddCheckConstraint(
                name: "ck_routes_audience",
                schema: "routes",
                table: "routes",
                sql: "audience IN ('only_me', 'club', 'everyone')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "ix_routes_audience_created_at",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropCheckConstraint(
                name: "ck_routes_audience",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropColumn(
                name: "audience",
                schema: "routes",
                table: "routes");
        }
    }
}
