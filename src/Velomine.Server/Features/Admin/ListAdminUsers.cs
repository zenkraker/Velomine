using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Admin;

/// <summary>An account as an admin manages it. No ride or training data: admins do not see members' rides.</summary>
public sealed record AdminUserSummary(
    Guid Id,
    string Email,
    string DisplayName,
    bool IsApproved,
    bool IsLockedOut,
    string[] Roles,
    DateTimeOffset CreatedAt);

/// <summary>One page of accounts, and the <see cref="Next"/> value that reads the next one; null on the last page.</summary>
public sealed record ListAdminUsersResponse(AdminUserSummary[] Users, string? Next = null);

public sealed class ListAdminUsersRequest
{
    /// <summary>The Next value from the previous page. Omit for the first page.</summary>
    [QueryParam]
    public string? Cursor { get; set; }

    /// <summary>How many accounts to return, 1 to 200. Omit for every account at once, as before paging.</summary>
    [QueryParam]
    public int? Limit { get; set; }

    /// <summary>Only approved accounts whose name or email contains this. Accounts waiting for approval always show.</summary>
    [QueryParam]
    public string? Q { get; set; }
}

public sealed class ListAdminUsersValidator : Validator<ListAdminUsersRequest>
{
    public ListAdminUsersValidator() =>
        RuleFor(x => x.Limit).InclusiveBetween(1, AdminCursor.MaxLimit).When(x => x.Limit.HasValue);
}

/// <summary>
/// Every account, a page at a time: the accounts waiting for approval first, since they are what an admin comes for,
/// then the rest, newest first.
/// </summary>
public sealed class ListAdminUsers(VelomineDbContext db, TimeProvider time) : Endpoint<ListAdminUsersRequest, ListAdminUsersResponse>
{
    public override void Configure()
    {
        Get("admin/users");
        Roles(Accounts.Roles.Admin);
        Description(d => d.Produces<ListAdminUsersResponse>(200).ProducesProblem(400).Produces(401).Produces(403), clearDefaults: true);
    }

    public override async Task HandleAsync(ListAdminUsersRequest req, CancellationToken ct)
    {
        var query = db.Users.AsNoTracking();
        if (RideText.Clean(req.Q) is { } term)
        {
            var pattern = RideText.ContainsPattern(term);
            query = query.Where(u => !u.IsApproved
                || EF.Functions.ILike(u.Email!, pattern, RideText.LikeEscape)
                || EF.Functions.ILike(u.DisplayName, pattern, RideText.LikeEscape));
        }

        if (req.Cursor is not null)
        {
            // "w." or "a." says which group the last account was in: waiting accounts come before approved ones.
            if (req.Cursor.Length < 2 || req.Cursor[0] is not ('w' or 'a') || req.Cursor[1] != '.'
                || !AdminCursor.TryParse(req.Cursor[2..], out var lastAt, out var lastId))
            {
                AddError(r => r.Cursor!, AdminCursor.InvalidMessage);
                await Send.ErrorsAsync(400, ct);
                return;
            }

            var lastApproved = req.Cursor[0] == 'a';
            query = query.Where(u => (u.IsApproved && !lastApproved)
                || (u.IsApproved == lastApproved
                    && (u.CreatedAt < lastAt || (u.CreatedAt == lastAt && u.Id.CompareTo(lastId) < 0))));
        }

        var ordered = query.OrderBy(u => u.IsApproved).ThenByDescending(u => u.CreatedAt).ThenByDescending(u => u.Id);
        var users = req.Limit is { } limit
            ? await ordered.Take(limit + 1).ToListAsync(ct)
            : await ordered.ToListAsync(ct);
        string? next = null;
        if (req.Limit is { } pageSize && users.Count > pageSize)
        {
            users.RemoveAt(pageSize);
            var last = users[^1];
            next = $"{(last.IsApproved ? 'a' : 'w')}.{AdminCursor.Format(last.CreatedAt, last.Id)}";
        }

        var ids = users.Select(u => u.Id).ToList();
        var roles = (await (from ur in db.UserRoles
                            join r in db.Roles on ur.RoleId equals r.Id
                            where ids.Contains(ur.UserId)
                            select new { ur.UserId, r.Name }).ToListAsync(ct))
            .ToLookup(x => x.UserId, x => x.Name!);

        var now = time.GetUtcNow();
        await Send.OkAsync(new ListAdminUsersResponse([.. users.Select(u => new AdminUserSummary(
            u.Id, u.Email!, u.DisplayName, u.IsApproved, u.LockoutEnd > now, [.. roles[u.Id].Order()], u.CreatedAt))], next), ct);
    }
}
