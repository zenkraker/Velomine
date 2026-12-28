namespace Velomine.Server.Features.Rides.Watch;

/// <summary>Bound from "Velomine:Watch" (environment: VELOMINE__WATCH__PATH).</summary>
public sealed class WatchFolderOptions
{
    /// <summary>The folder that holds one folder per member, named by their email address. Empty: the watch folder is off.</summary>
    public string? Path { get; set; }
}
