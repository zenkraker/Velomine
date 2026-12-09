using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddClubBrowseFields : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "home_base",
                schema: "clubs",
                table: "clubs",
                type: "character varying(100)",
                maxLength: 100,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "join_policy",
                schema: "clubs",
                table: "clubs",
                type: "character varying(16)",
                maxLength: 16,
                nullable: false,
                defaultValue: "request");

            migrationBuilder.AddColumn<string>(
                name: "primary_discipline",
                schema: "clubs",
                table: "clubs",
                type: "character varying(16)",
                maxLength: 16,
                nullable: true);

            migrationBuilder.AddCheckConstraint(
                name: "ck_clubs_home_base",
                schema: "clubs",
                table: "clubs",
                sql: "home_base IS NULL OR char_length(btrim(home_base)) BETWEEN 1 AND 100");

            migrationBuilder.AddCheckConstraint(
                name: "ck_clubs_join_policy",
                schema: "clubs",
                table: "clubs",
                sql: "join_policy IN ('open', 'request', 'code')");

            migrationBuilder.AddCheckConstraint(
                name: "ck_clubs_primary_discipline",
                schema: "clubs",
                table: "clubs",
                sql: "primary_discipline IS NULL OR primary_discipline IN ('road', 'gravel', 'mountain', 'track')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_clubs_home_base",
                schema: "clubs",
                table: "clubs");

            migrationBuilder.DropCheckConstraint(
                name: "ck_clubs_join_policy",
                schema: "clubs",
                table: "clubs");

            migrationBuilder.DropCheckConstraint(
                name: "ck_clubs_primary_discipline",
                schema: "clubs",
                table: "clubs");

            migrationBuilder.DropColumn(
                name: "home_base",
                schema: "clubs",
                table: "clubs");

            migrationBuilder.DropColumn(
                name: "join_policy",
                schema: "clubs",
                table: "clubs");

            migrationBuilder.DropColumn(
                name: "primary_discipline",
                schema: "clubs",
                table: "clubs");
        }
    }
}
