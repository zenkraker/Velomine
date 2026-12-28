using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Demo;

namespace Velomine.Server.Features.Accounts;

/// <summary>
/// The terms and the health data consent of the hosted service. They are Velomine's own agreement with a member, so a
/// self-hosted server (its operator has its own) and the demo (example data) ask for neither.
/// </summary>
public static class LegalConsent
{
    /// <summary>The version printed on velomine.eu/terms/. Raise both together: every member is then asked again.</summary>
    public const int TermsVersion = 1;

    /// <summary>The wording of the health data consent (app strings <c>healthConsent*</c>). Raise it when that changes.</summary>
    public const int HealthVersion = 1;

    /// <summary>The <c>code</c> of the 403 that refuses health data without consent.</summary>
    public const string HealthRequiredCode = "health_consent_required";

    /// <summary>What stores health data, as method and route template. The profile refuses its own health fields itself.</summary>
    private static readonly HashSet<(string Method, string Route)> StoresHealthData =
    [
        ("POST", "rides/uploads"),
        ("POST", "rides/imports"),
        ("PUT", "accounts/me/ftp"),
        ("PUT", "accounts/me/heart-rate/{kind}"),
        ("PUT", "accounts/me/critical-power"),
        ("POST", "connections/{service}/start"),
    ];

    public static bool Applies(AccountsOptions accounts, DemoOptions demo) => accounts.Cloud && !demo.Enabled;

    public static bool TermsRequired(User user) => user.TermsVersion != TermsVersion;

    public static bool HealthRequired(User user) => user.HealthConsentVersion != HealthVersion;

    public static bool NeedsHealthConsent(string method, string? routeTemplate)
    {
        if (routeTemplate is null) return false;
        var route = routeTemplate.Trim('/');
        if (route.StartsWith("api/v1/", StringComparison.OrdinalIgnoreCase)) route = route["api/v1/".Length..];
        return StoresHealthData.Contains((method.ToUpperInvariant(), route));
    }

    public static ProblemDetails HealthProblem() => new()
    {
        Status = StatusCodes.Status403Forbidden,
        Title = "Health data needs your consent.",
        Detail = "Allow health data in your privacy settings first.",
        Extensions = { ["code"] = HealthRequiredCode },
    };

    /// <summary>Refuses health data before the request body is read. Runs after authorization and the demo lock.</summary>
    public static IApplicationBuilder UseHealthConsent(this IApplicationBuilder app) => app.Use(async (context, next) =>
    {
        if (context.User.Identity?.IsAuthenticated == true
            && context.GetEndpoint() is RouteEndpoint endpoint
            && NeedsHealthConsent(context.Request.Method, endpoint.RoutePattern.RawText)
            && Applies(
                context.RequestServices.GetRequiredService<IOptions<AccountsOptions>>().Value,
                context.RequestServices.GetRequiredService<IOptions<DemoOptions>>().Value))
        {
            var userId = context.User.UserId();
            var db = context.RequestServices.GetRequiredService<VelomineDbContext>();
            if (!await db.Users.AnyAsync(u => u.Id == userId && u.HealthConsentVersion == HealthVersion, context.RequestAborted))
            {
                await Results.Problem(HealthProblem()).ExecuteAsync(context);
                return;
            }
        }

        await next(context);
    });
}
