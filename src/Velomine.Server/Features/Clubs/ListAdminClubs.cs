using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Admin;

namespace Velomine.Server.Features.Clubs;

public sealed class ListAdminClubsRequest
{
    /// <summary>The Next value from the previous page. Omit for the first page.</summary>
    [QueryParam]
    public string? Cursor { get; set; }

    /// <summary>How many clubs to return, 1 to 200. Omit for every club at once, as before paging.</summary>
    [QueryParam]
    public int? Limit { get; set; }
}

public sealed class ListAdminClubsValidator : Validator<ListAdminClubsRequest>
{
    public ListAdminClubsValidator() =>
        RuleFor(x => x.Limit).InclusiveBetween(1, AdminCursor.MaxLimit).When(x => x.Limit.HasValue);
}

/// <summary>Every club on the server, newest first and a page at a time, for the admin pages. Counts only, no member data.</summary>
public sealed class ListAdminClubs(VelomineDbContext db) : Endpoint<ListAdminClubsRequest, AdminClubListResponse>
{
    public override void Configure()
    {
        Get("admin/clubs");
        Roles(Accounts.Roles.Admin);
        Description(d => d.Produces<AdminClubListResponse>(200).ProducesProblem(400).Produces(401).Produces(403), clearDefaults: true);
    }

    public override async Task HandleAsync(ListAdminClubsRequest req, CancellationToken ct)
    {
        var query = db.Clubs.AsNoTracking();
        if (req.Cursor is not null)
        {
            if (!AdminCursor.TryParse(req.Cursor, out var lastAt, out var lastId))
            {
                AddError(r => r.Cursor!, AdminCursor.InvalidMessage);
                await Send.ErrorsAsync(400, ct);
                return;
            }

            query = query.Where(c => c.CreatedAt < lastAt || (c.CreatedAt == lastAt && c.Id.CompareTo(lastId) < 0));
        }

        var ordered = query.OrderByDescending(c => c.CreatedAt).ThenByDescending(c => c.Id);
        var clubs = req.Limit is { } limit
            ? await ordered.Take(limit + 1).ToListAsync(ct)
            : await ordered.ToListAsync(ct);
        string? next = null;
        if (req.Limit is { } pageSize && clubs.Count > pageSize)
        {
            clubs.RemoveAt(pageSize);
            next = AdminCursor.Format(clubs[^1].CreatedAt, clubs[^1].Id);
        }

        var list = new List<AdminClubResponse>(clubs.Count);
        foreach (var club in clubs) list.Add(await ClubQueries.AdminAsync(db, club, ct));
        await Send.OkAsync(new AdminClubListResponse([.. list], next), ct);
    }
}
