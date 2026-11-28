using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class PlanGoalDateAndMovedFrom : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateOnly>(
                name: "moved_from",
                schema: "training",
                table: "sessions",
                type: "date",
                nullable: true);

            migrationBuilder.AddColumn<DateOnly>(
                name: "goal_set_on",
                schema: "training",
                table: "plans",
                type: "date",
                nullable: true);

            // A plan saved before the column existed is dated by its last save, in UTC: close enough for "Set on".
            migrationBuilder.Sql(
                "UPDATE training.plans SET goal_set_on = (updated_at AT TIME ZONE 'UTC')::date;");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "moved_from",
                schema: "training",
                table: "sessions");

            migrationBuilder.DropColumn(
                name: "goal_set_on",
                schema: "training",
                table: "plans");
        }
    }
}
