namespace Velomine.Server.Features.Connections;

/// <summary>
/// Bound from "Velomine:Connections" (environment: VELOMINE__CONNECTIONS__WAHOO__CLIENTID, ...). A service with no app
/// keys is not offered to riders.
/// </summary>
public sealed class ConnectionsOptions
{
    public ServiceOptions Wahoo { get; set; } = new();

    public ServiceOptions Hammerhead { get; set; } = new();

    public ServiceOptions Garmin { get; set; } = new();
}

/// <summary>The app the operator registered at the service.</summary>
public sealed class ServiceOptions
{
    public string? ClientId { get; set; }

    public string? ClientSecret { get; set; }

    /// <summary>
    /// What proves that a webhook comes from the service: Wahoo sends it with every one, Hammerhead signs with it, and
    /// Garmin has it in the address. Unset, the webhook is off and new rides are found by checking, which Garmin does not
    /// allow: there it is required.
    /// </summary>
    public string? WebhookToken { get; set; }

    public bool Enabled => !string.IsNullOrWhiteSpace(ClientId) && !string.IsNullOrWhiteSpace(ClientSecret);

    public bool WebhookEnabled => Enabled && !string.IsNullOrWhiteSpace(WebhookToken);

    /// <summary>Both keys or neither, so a half-set app stops the start instead of hiding the service without a word.</summary>
    public bool Valid => string.IsNullOrWhiteSpace(ClientId) == string.IsNullOrWhiteSpace(ClientSecret);
}
