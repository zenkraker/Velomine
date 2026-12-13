using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddLongTermGoals : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "long_term_goals",
                schema: "training",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    user_id = table.Column<Guid>(type: "uuid", nullable: false),
                    kind = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    measure = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    start_value = table.Column<double>(type: "double precision", nullable: true),
                    target_value = table.Column<double>(type: "double precision", nullable: true),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_long_term_goals", x => x.id);
                    table.CheckConstraint("ck_long_term_goals_kind", "kind IN ('fitter', 'faster', 'endurance')");
                    table.CheckConstraint("ck_long_term_goals_kind_measure", "(kind = 'fitter' AND measure = 'fitness') OR (kind = 'faster' AND measure = 'best_20min_power') OR (kind = 'endurance' AND measure = 'longest_ride')");
                    table.CheckConstraint("ck_long_term_goals_measure", "measure IN ('fitness', 'best_20min_power', 'longest_ride')");
                    table.CheckConstraint("ck_long_term_goals_start_value", "start_value IS NULL OR start_value >= 0");
                    table.CheckConstraint("ck_long_term_goals_target_value", "target_value IS NULL OR target_value > 0");
                    table.ForeignKey(
                        name: "fk_long_term_goals_users_user_id",
                        column: x => x.user_id,
                        principalSchema: "accounts",
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "ix_long_term_goals_user_id_kind",
                schema: "training",
                table: "long_term_goals",
                columns: new[] { "user_id", "kind" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "long_term_goals",
                schema: "training");
        }
    }
}
