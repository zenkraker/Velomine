namespace Velomine.Server.Features.Connections;

/// <summary>
/// Bound from "Velomine:Connections" (environment: VELOMINE__CONNECTIONS__WAHOO__CLIENTID, ...). A service with no app
/// keys is not offered to riders.
/// </summary>
public sealed class ConnectionsOptions
{
    public WahooOptions Wahoo { get; set; } = new();
}

/// <summary>The app the operator registered at Wahoo.</summary>
public sealed class WahooOptions
{
    public string? ClientId { get; set; }

    public string? ClientSecret { get; set; }

    /// <summary>The token Wahoo sends with every webhook. Unset, the webhook is off and new rides are found by checking.</summary>
    public string? WebhookToken { get; set; }

    public bool Enabled => !string.IsNullOrWhiteSpace(ClientId) && !string.IsNullOrWhiteSpace(ClientSecret);

    public bool WebhookEnabled => Enabled && !string.IsNullOrWhiteSpace(WebhookToken);

    /// <summary>Both keys or neither, so a half-set app stops the start instead of hiding the service without a word.</summary>
    public bool Valid => string.IsNullOrWhiteSpace(ClientId) == string.IsNullOrWhiteSpace(ClientSecret);
}
