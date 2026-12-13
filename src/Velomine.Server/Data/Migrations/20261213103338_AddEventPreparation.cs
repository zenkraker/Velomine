using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddEventPreparation : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<double>(
                name: "expected_time_s",
                schema: "training",
                table: "events",
                type: "double precision",
                nullable: true);

            migrationBuilder.AddColumn<double>(
                name: "longest_climb_m",
                schema: "training",
                table: "events",
                type: "double precision",
                nullable: true);

            migrationBuilder.AddColumn<bool>(
                name: "prepare",
                schema: "training",
                table: "events",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<DateOnly>(
                name: "prepare_started_on",
                schema: "training",
                table: "events",
                type: "date",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "route_id",
                schema: "training",
                table: "events",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "ix_events_route_id",
                schema: "training",
                table: "events",
                column: "route_id");

            migrationBuilder.AddCheckConstraint(
                name: "ck_events_expected_time_s",
                schema: "training",
                table: "events",
                sql: "expected_time_s IS NULL OR expected_time_s > 0");

            migrationBuilder.AddCheckConstraint(
                name: "ck_events_longest_climb_m",
                schema: "training",
                table: "events",
                sql: "longest_climb_m IS NULL OR longest_climb_m >= 0");

            migrationBuilder.AddCheckConstraint(
                name: "ck_events_prepare_started_on",
                schema: "training",
                table: "events",
                sql: "prepare OR prepare_started_on IS NULL");

            migrationBuilder.AddForeignKey(
                name: "fk_events_routes_route_id",
                schema: "training",
                table: "events",
                column: "route_id",
                principalSchema: "routes",
                principalTable: "routes",
                principalColumn: "id",
                onDelete: ReferentialAction.SetNull);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "fk_events_routes_route_id",
                schema: "training",
                table: "events");

            migrationBuilder.DropIndex(
                name: "ix_events_route_id",
                schema: "training",
                table: "events");

            migrationBuilder.DropCheckConstraint(
                name: "ck_events_expected_time_s",
                schema: "training",
                table: "events");

            migrationBuilder.DropCheckConstraint(
                name: "ck_events_longest_climb_m",
                schema: "training",
                table: "events");

            migrationBuilder.DropCheckConstraint(
                name: "ck_events_prepare_started_on",
                schema: "training",
                table: "events");

            migrationBuilder.DropColumn(
                name: "expected_time_s",
                schema: "training",
                table: "events");

            migrationBuilder.DropColumn(
                name: "longest_climb_m",
                schema: "training",
                table: "events");

            migrationBuilder.DropColumn(
                name: "prepare",
                schema: "training",
                table: "events");

            migrationBuilder.DropColumn(
                name: "prepare_started_on",
                schema: "training",
                table: "events");

            migrationBuilder.DropColumn(
                name: "route_id",
                schema: "training",
                table: "events");
        }
    }
}
