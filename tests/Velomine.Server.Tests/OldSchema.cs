using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Tests;

/// <summary>
/// For a migration test that stops at an earlier migration. The model has columns that schema does not, so a member is
/// written in SQL with only the columns every schema has, never through EF.
/// </summary>
public static class OldSchema
{
    public static async Task InsertUserAsync(VelomineDbContext db, User user, CancellationToken ct)
    {
        user.Id = Guid.NewGuid();
        await db.Database.ExecuteSqlAsync($"""
            INSERT INTO accounts.users (id, user_name, normalized_user_name, email, normalized_email, display_name, is_approved,
                                        created_at, email_confirmed, phone_number_confirmed, two_factor_enabled, lockout_enabled,
                                        access_failed_count)
            VALUES ({user.Id}, {user.UserName}, {user.UserName!.ToUpperInvariant()}, {user.Email}, {user.Email!.ToUpperInvariant()},
                    {user.DisplayName}, {user.IsApproved}, {user.CreatedAt}, false, false, false, false, 0)
            """, ct);
    }
}
