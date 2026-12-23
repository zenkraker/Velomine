using FastEndpoints;
using Microsoft.Extensions.Options;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Admin;
using Velomine.Server.Features.Demo;
using Velomine.Server.Features.Training;
using Velomine.Server.Observability;

namespace Velomine.Server.Features.Server;

/// <summary>What a client needs to know about this server before anyone signs in.</summary>
public sealed record ServerInfoResponse(
    string Name,
    string Version,
    string MapTileUrl,
    string MapAttribution,
    bool EmailAvailable,
    bool TelemetryEnabled,
    string? SentryDsn,
    int TelemetryTermsVersion,
    bool Demo,
    bool AutoTrainingEnabled,
    /// <summary>Velomine's own terms apply here: the hosted service. Nullable because an older server does not send it.</summary>
    bool? TermsApply);

public sealed class GetServerInfo(
    IOptions<MapOptions> map,
    IOptions<SmtpOptions> smtp,
    IOptions<TelemetryOptions> telemetry,
    IOptions<DemoOptions> demo,
    IOptions<TrainingOptions> training,
    IOptions<AccountsOptions> accounts) : EndpointWithoutRequest<ServerInfoResponse>
{
    public override void Configure()
    {
        Get("server");
        AllowAnonymous();
    }

    public override Task HandleAsync(CancellationToken ct)
    {
        var version = BuildInfo.Version;
        var options = telemetry.Value;
        return Send.OkAsync(new ServerInfoResponse(
            "Velomine",
            version,
            map.Value.EffectiveTileUrl,
            map.Value.EffectiveAttribution,
            smtp.Value.Configured && !demo.Value.Enabled,
            options.IsAppActive,
            options.IsAppActive ? options.AppDsn : null,
            TelemetryTerms.Version,
            demo.Value.Enabled,
            training.Value.AutoEnabled,
            LegalConsent.Applies(accounts.Value, demo.Value)), ct);
    }
}
