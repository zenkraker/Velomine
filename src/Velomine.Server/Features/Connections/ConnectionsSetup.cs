using Microsoft.AspNetCore.Http;

namespace Velomine.Server.Features.Connections;

public static class ConnectionsSetup
{
    public static IServiceCollection AddConnections(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<ConnectionsOptions>().BindConfiguration("Velomine:Connections")
            .Validate(o => o.Wahoo.Valid, "Set both Velomine:Connections:Wahoo:ClientId and ClientSecret, or neither.")
            .ValidateOnStart();
        services.AddHttpClient<WahooClient>(client => client.Timeout = TimeSpan.FromSeconds(30));
        services.AddScoped<WahooConnections>();
        services.AddScoped<WahooSignIn>();
        AddWahooSignIn(services, configuration.GetSection("Velomine:Connections:Wahoo").Get<WahooOptions>() ?? new());
        services.AddSingleton<WahooSync>();
        if (configuration.GetValue("Velomine:Background:Enabled", true))
            services.AddHostedService(sp => sp.GetRequiredService<WahooSync>());
        return services;
    }

    // The keys are read now because the OAuth handler must be registered at startup.
    private static void AddWahooSignIn(IServiceCollection services, WahooOptions wahoo)
    {
        if (!wahoo.Enabled) return;

        services.AddAuthentication().AddOAuth(ConnectionServices.Wahoo, o =>
        {
            o.ClientId = wahoo.ClientId!;
            o.ClientSecret = wahoo.ClientSecret!;
            o.AuthorizationEndpoint = WahooClient.Base + "/oauth/authorize";
            o.TokenEndpoint = WahooClient.Base + "/oauth/token";
            o.CallbackPath = WahooSignIn.CallbackPath;
            // user_read names the rider for the webhook, workouts_read lists the rides, offline_data keeps the approval
            // working (and the webhook coming) while the rider is away.
            o.Scope.Add("user_read");
            o.Scope.Add("workouts_read");
            o.Scope.Add("offline_data");
            o.EventsType = typeof(WahooSignIn);
            // Wahoo comes back with a plain redirect, so a Lax cookie works on http and https.
            o.CorrelationCookie.SameSite = SameSiteMode.Lax;
            o.CorrelationCookie.SecurePolicy = CookieSecurePolicy.SameAsRequest;
        });
    }
}
