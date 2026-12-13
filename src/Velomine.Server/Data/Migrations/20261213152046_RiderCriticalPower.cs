using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Velomine.Server.Data.Migrations
{
    /// <inheritdoc />
    public partial class RiderCriticalPower : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "critical_power_set_at",
                schema: "accounts",
                table: "users",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "critical_power_w",
                schema: "accounts",
                table: "users",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "w_prime_j",
                schema: "accounts",
                table: "users",
                type: "integer",
                nullable: true);

            migrationBuilder.AddCheckConstraint(
                name: "ck_users_critical_power_together",
                schema: "accounts",
                table: "users",
                sql: "(critical_power_w IS NULL) = (w_prime_j IS NULL) AND (critical_power_w IS NULL) = (critical_power_set_at IS NULL)");

            migrationBuilder.AddCheckConstraint(
                name: "ck_users_critical_power_w",
                schema: "accounts",
                table: "users",
                sql: "critical_power_w BETWEEN 50 AND 600");

            migrationBuilder.AddCheckConstraint(
                name: "ck_users_w_prime_j",
                schema: "accounts",
                table: "users",
                sql: "w_prime_j BETWEEN 3000 AND 50000");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_users_critical_power_together",
                schema: "accounts",
                table: "users");

            migrationBuilder.DropCheckConstraint(
                name: "ck_users_critical_power_w",
                schema: "accounts",
                table: "users");

            migrationBuilder.DropCheckConstraint(
                name: "ck_users_w_prime_j",
                schema: "accounts",
                table: "users");

            migrationBuilder.DropColumn(
                name: "critical_power_set_at",
                schema: "accounts",
                table: "users");

            migrationBuilder.DropColumn(
                name: "critical_power_w",
                schema: "accounts",
                table: "users");

            migrationBuilder.DropColumn(
                name: "w_prime_j",
                schema: "accounts",
                table: "users");
        }
    }
}
