using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Routes;

/// <summary>
/// A line on the map with a name: nothing about when, how fast or how anyone rode it. It belongs to the member who
/// added it, and <see cref="Audience"/> says who else may see it: nobody, their club or everyone on this server.
/// Withdrawing, leaving the club or the club going away ends the share, and the route stays with its owner.
/// </summary>
public sealed class CyclingRoute
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    public User Owner { get; set; } = null!;

    /// <summary>Who may see it besides its owner: one of <see cref="RouteAudiences"/>. A new route is only its owner's.</summary>
    public string Audience { get; set; } = RouteAudiences.OnlyMe;

    /// <summary>The club whose members can see it while <see cref="Audience"/> is "club"; null otherwise.</summary>
    public Guid? ClubId { get; set; }

    public string Name { get; set; } = "";

    public string? Description { get; set; }

    /// <summary>
    /// Who hid the route from the people it was shared with: one of <see cref="RouteHiders"/>, or null while it is
    /// shown. A hidden route stays with its owner, who still sees it and sees that it is hidden.
    /// </summary>
    public string? HiddenBy { get; set; }

    public DateTimeOffset? HiddenAt { get; set; }

    /// <summary>The club whose admin hid the route, while <see cref="HiddenBy"/> is "club"; only that club's admin shows it again.</summary>
    public Guid? HiddenClubId { get; set; }

    public string Surface { get; set; } = RouteSurfaces.Road;

    /// <summary>Measured along the line before it was thinned for storage.</summary>
    public double DistanceM { get; set; }

    /// <summary>Total climbing by the same method as a recorded ride; null when the line has no elevation.</summary>
    public double? ClimbingM { get; set; }

    public DateTimeOffset CreatedAt { get; set; }

    public RouteLine? Line { get; set; }
}

/// <summary>The geometry, one row per route with one array per signal, aligned by index. Elevation is all points or none.</summary>
public sealed class RouteLine
{
    public Guid RouteId { get; set; }

    public double[] Latitude { get; set; } = [];

    public double[] Longitude { get; set; } = [];

    public float[]? Elevation { get; set; }
}

/// <summary>A reader's report that a shared route is wrong or unwelcome. One per reader and route; its text goes to the moderator only.</summary>
public sealed class RouteReport
{
    public Guid Id { get; set; }

    public Guid RouteId { get; set; }

    public Guid ReporterId { get; set; }

    public string Reason { get; set; } = "";

    public DateTimeOffset CreatedAt { get; set; }
}

public static class RouteHiders
{
    /// <summary>A club's admin hid a route shared with that club.</summary>
    public const string Club = "club";

    /// <summary>The server's admin hid a route shared with everyone.</summary>
    public const string Server = "server";

    public static readonly string[] All = [Club, Server];
}

public static class RouteAudiences
{
    /// <summary>Only the owner. The default: a route is a rider's own before it is anyone's.</summary>
    public const string OnlyMe = "only_me";

    /// <summary>The members of the owner's club.</summary>
    public const string Club = "club";

    /// <summary>Every signed-in rider on this server, and nobody outside it.</summary>
    public const string Everyone = "everyone";

    public static readonly string[] All = [OnlyMe, Club, Everyone];
}

public static class RouteSurfaces
{
    public const string Road = "road";
    public const string Gravel = "gravel";
    public const string Mountain = "mountain";
    public const string Mixed = "mixed";

    public static readonly string[] All = [Road, Gravel, Mountain, Mixed];
}
