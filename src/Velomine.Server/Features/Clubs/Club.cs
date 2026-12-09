namespace Velomine.Server.Features.Clubs;

/// <summary>A club on this server. One server can host several; a member belongs to exactly one.</summary>
public sealed class Club
{
    public Guid Id { get; set; }

    public string Name { get; set; } = "";

    /// <summary>What a person types (or follows in a link) to join. Rotating it revokes the old one.</summary>
    public string JoinCode { get; set; } = "";

    /// <summary>A disabled club keeps its members and data but takes no new joins.</summary>
    public bool IsActive { get; set; } = true;

    /// <summary>Where the club meets, when its owner set it. Both coordinates or neither.</summary>
    public double? Latitude { get; set; }

    public double? Longitude { get; set; }

    /// <summary>Whether riders without a club may find this club by distance and ask to join.</summary>
    public bool IsDiscoverable { get; set; }

    /// <summary>What the owner calls the club's home, a town or a neighbourhood. Free text, shown to riders browsing clubs.</summary>
    public string? HomeBase { get; set; }

    /// <summary>What the club mostly rides: one of <see cref="Rides.Disciplines"/>, or null when the owner has not said.</summary>
    public string? PrimaryDiscipline { get; set; }

    /// <summary>How a rider found by browsing gets in: one of <see cref="JoinPolicies"/>. The join code works under every policy.</summary>
    public string JoinPolicy { get; set; } = JoinPolicies.Request;

    /// <summary>
    /// How many members the club may have; null means no limit. A club at its limit takes no new members until the
    /// operator raises it. Existing members are never affected.
    /// </summary>
    public int? MemberLimit { get; set; }

    /// <summary>
    /// The last day the club's plan is paid for; null means it never ends. After this day the club keeps everything
    /// and works as before, but takes no new members until the operator extends the date.
    /// </summary>
    public DateOnly? PaidUntil { get; set; }

    public DateTimeOffset CreatedAt { get; set; }

    /// <summary>The instance admin who created it. The day-to-day owner is the owner membership.</summary>
    public Guid CreatedBy { get; set; }

    public List<ClubMembership> Memberships { get; set; } = [];
}

/// <summary>One person's place in a club: its owner, a coach, or a rider.</summary>
public sealed class ClubMembership
{
    public Guid Id { get; set; }

    public Guid ClubId { get; set; }

    public Club Club { get; set; } = null!;

    public Guid UserId { get; set; }

    public Accounts.User User { get; set; } = null!;

    public string Role { get; set; } = ClubRoles.Member;

    public DateTimeOffset JoinedAt { get; set; }
}

public static class ClubRoles
{
    public const string Owner = "owner";
    public const string Coach = "coach";
    public const string Member = "member";

    public static readonly string[] All = [Owner, Coach, Member];

    /// <summary>What an owner may set on someone else. Ownership moves only with the instance admin.</summary>
    public static readonly string[] Assignable = [Coach, Member];
}

/// <summary>
/// What a discoverable club asks of a rider who found it by browsing. The join code is the owner's own invitation and
/// works whatever the policy says.
/// </summary>
public static class JoinPolicies
{
    /// <summary>Anyone without a club joins at once, within the club's plan.</summary>
    public const string Open = "open";

    /// <summary>The rider asks and the owner approves. How every club worked before policies existed.</summary>
    public const string Request = "request";

    /// <summary>Only with the join code; browsing shows the club but offers no way in.</summary>
    public const string Code = "code";

    public static readonly string[] All = [Open, Request, Code];
}
