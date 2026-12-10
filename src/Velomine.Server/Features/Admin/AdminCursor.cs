namespace Velomine.Server.Features.Admin;

/// <summary>
/// The cursor of the admin lists: the last item's creation time and id, so an account or a club added meanwhile never
/// shifts a page. A list that pages omits its limit only for clients from before paging, which read everything.
/// </summary>
internal static class AdminCursor
{
    public const string InvalidMessage = "The cursor is not valid.";
    public const int MaxLimit = 200;

    public static string Format(DateTimeOffset createdAt, Guid id) => $"{createdAt.UtcTicks}.{id}";

    public static bool TryParse(string value, out DateTimeOffset createdAt, out Guid id)
    {
        createdAt = default;
        id = default;
        var parts = value.Split('.');
        if (parts.Length != 2
            || !long.TryParse(parts[0], out var ticks)
            || ticks < 0
            || ticks > DateTimeOffset.MaxValue.UtcTicks
            || !Guid.TryParse(parts[1], out id))
        {
            return false;
        }

        createdAt = new DateTimeOffset(ticks, TimeSpan.Zero);
        return true;
    }
}
