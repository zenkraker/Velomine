using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddRouteModeration : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "hidden_at",
                schema: "routes",
                table: "routes",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "hidden_by",
                schema: "routes",
                table: "routes",
                type: "character varying(16)",
                maxLength: 16,
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "hidden_club_id",
                schema: "routes",
                table: "routes",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "route_reports",
                schema: "routes",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    route_id = table.Column<Guid>(type: "uuid", nullable: false),
                    reporter_id = table.Column<Guid>(type: "uuid", nullable: false),
                    reason = table.Column<string>(type: "character varying(300)", maxLength: 300, nullable: false),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_route_reports", x => x.id);
                    table.CheckConstraint("ck_route_reports_reason", "char_length(btrim(reason)) > 0");
                    table.ForeignKey(
                        name: "fk_route_reports_routes_route_id",
                        column: x => x.route_id,
                        principalSchema: "routes",
                        principalTable: "routes",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "fk_route_reports_users_reporter_id",
                        column: x => x.reporter_id,
                        principalSchema: "accounts",
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "ix_routes_hidden_club_id",
                schema: "routes",
                table: "routes",
                column: "hidden_club_id");

            migrationBuilder.AddCheckConstraint(
                name: "ck_routes_hidden",
                schema: "routes",
                table: "routes",
                sql: "(hidden_by IS NULL) = (hidden_at IS NULL)");

            migrationBuilder.AddCheckConstraint(
                name: "ck_routes_hidden_by",
                schema: "routes",
                table: "routes",
                sql: "hidden_by IS NULL OR hidden_by IN ('club', 'server')");

            migrationBuilder.CreateIndex(
                name: "ix_route_reports_reporter_id",
                schema: "routes",
                table: "route_reports",
                column: "reporter_id");

            migrationBuilder.CreateIndex(
                name: "ix_route_reports_route_id_reporter_id",
                schema: "routes",
                table: "route_reports",
                columns: new[] { "route_id", "reporter_id" },
                unique: true);

            migrationBuilder.AddForeignKey(
                name: "fk_routes_clubs_hidden_club_id",
                schema: "routes",
                table: "routes",
                column: "hidden_club_id",
                principalSchema: "clubs",
                principalTable: "clubs",
                principalColumn: "id",
                onDelete: ReferentialAction.SetNull);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "fk_routes_clubs_hidden_club_id",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropTable(
                name: "route_reports",
                schema: "routes");

            migrationBuilder.DropIndex(
                name: "ix_routes_hidden_club_id",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropCheckConstraint(
                name: "ck_routes_hidden",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropCheckConstraint(
                name: "ck_routes_hidden_by",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropColumn(
                name: "hidden_at",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropColumn(
                name: "hidden_by",
                schema: "routes",
                table: "routes");

            migrationBuilder.DropColumn(
                name: "hidden_club_id",
                schema: "routes",
                table: "routes");
        }
    }
}
