using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddRiderBlocksAndReports : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.EnsureSchema(
                name: "moderation");

            migrationBuilder.CreateTable(
                name: "rider_blocks",
                schema: "moderation",
                columns: table => new
                {
                    blocker_id = table.Column<Guid>(type: "uuid", nullable: false),
                    blocked_id = table.Column<Guid>(type: "uuid", nullable: false),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_rider_blocks", x => new { x.blocker_id, x.blocked_id });
                    table.CheckConstraint("ck_rider_blocks_other", "blocker_id <> blocked_id");
                    table.ForeignKey(
                        name: "fk_rider_blocks_users_blocked_id",
                        column: x => x.blocked_id,
                        principalSchema: "accounts",
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "fk_rider_blocks_users_blocker_id",
                        column: x => x.blocker_id,
                        principalSchema: "accounts",
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "rider_reports",
                schema: "moderation",
                columns: table => new
                {
                    reporter_id = table.Column<Guid>(type: "uuid", nullable: false),
                    reported_id = table.Column<Guid>(type: "uuid", nullable: false),
                    reason = table.Column<string>(type: "character varying(300)", maxLength: 300, nullable: false),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_rider_reports", x => new { x.reporter_id, x.reported_id });
                    table.CheckConstraint("ck_rider_reports_other", "reporter_id <> reported_id");
                    table.CheckConstraint("ck_rider_reports_reason", "char_length(btrim(reason)) > 0");
                    table.ForeignKey(
                        name: "fk_rider_reports_users_reported_id",
                        column: x => x.reported_id,
                        principalSchema: "accounts",
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "fk_rider_reports_users_reporter_id",
                        column: x => x.reporter_id,
                        principalSchema: "accounts",
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "ix_rider_blocks_blocked_id",
                schema: "moderation",
                table: "rider_blocks",
                column: "blocked_id");

            migrationBuilder.CreateIndex(
                name: "ix_rider_reports_reported_id",
                schema: "moderation",
                table: "rider_reports",
                column: "reported_id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "rider_blocks",
                schema: "moderation");

            migrationBuilder.DropTable(
                name: "rider_reports",
                schema: "moderation");
        }
    }
}
