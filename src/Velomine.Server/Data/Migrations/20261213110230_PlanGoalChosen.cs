using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class PlanGoalChosen : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "goal_chosen",
                schema: "training",
                table: "plans",
                type: "boolean",
                nullable: false,
                // Every plan saved before now carries a goal its setup sent: it stands until an event or a goal overrides it.
                defaultValue: true);
            // New rows always say it themselves; only the rows that existed needed the default.
            migrationBuilder.Sql("ALTER TABLE training.plans ALTER COLUMN goal_chosen DROP DEFAULT;");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "goal_chosen",
                schema: "training",
                table: "plans");
        }
    }
}
