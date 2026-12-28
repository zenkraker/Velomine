using Microsoft.AspNetCore.Http;

namespace Velomine.Server.Features.Connections;

public static class ConnectionsSetup
{
    public static IServiceCollection AddConnections(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<ConnectionsOptions>().BindConfiguration("Velomine:Connections")
            .Validate(o => o.Wahoo.Valid, "Set both Velomine:Connections:Wahoo:ClientId and ClientSecret, or neither.")
            .Validate(o => o.Hammerhead.Valid, "Set both Velomine:Connections:Hammerhead:ClientId and ClientSecret, or neither.")
            .ValidateOnStart();
        services.AddScoped<ConnectionTokens>();
        services.AddScoped<ConnectionSignIn>();

        // The keys are read now because an OAuth handler must be registered at startup.
        var apps = configuration.GetSection("Velomine:Connections").Get<ConnectionsOptions>() ?? new();
        // user_read names the rider for the webhook, workouts_read lists the rides, offline_data keeps the approval
        // working (and the webhook coming) while the rider is away.
        AddService<WahooClient>(services, ConnectionServices.Wahoo, apps.Wahoo,
            WahooClient.AuthorizeUrl, WahooClient.TokenUrl, "user_read", "workouts_read", "offline_data");
        // Covers the webhook too.
        AddService<HammerheadClient>(services, ConnectionServices.Hammerhead, apps.Hammerhead,
            HammerheadClient.AuthorizeUrl, HammerheadClient.TokenUrl, "activity:read");

        services.AddSingleton<ConnectionSync>();
        if (configuration.GetValue("Velomine:Background:Enabled", true))
            services.AddHostedService(sp => sp.GetRequiredService<ConnectionSync>());
        return services;
    }

    private static void AddService<TClient>(
        IServiceCollection services, string service, ServiceOptions app, string authorizeUrl, string tokenUrl, params string[] scopes)
        where TClient : ServiceClient
    {
        services.AddHttpClient<TClient>(client => client.Timeout = TimeSpan.FromSeconds(30));
        services.AddTransient<ServiceClient>(sp => sp.GetRequiredService<TClient>());
        if (!app.Enabled) return;

        services.AddAuthentication().AddOAuth(service, o =>
        {
            o.ClientId = app.ClientId!;
            o.ClientSecret = app.ClientSecret!;
            o.AuthorizationEndpoint = authorizeUrl;
            o.TokenEndpoint = tokenUrl;
            o.CallbackPath = $"/api/v1/connections/{service}/callback";
            foreach (var scope in scopes) o.Scope.Add(scope);
            o.EventsType = typeof(ConnectionSignIn);
            // The service comes back with a plain redirect, so a Lax cookie works on http and https.
            o.CorrelationCookie.SameSite = SameSiteMode.Lax;
            o.CorrelationCookie.SecurePolicy = CookieSecurePolicy.SameAsRequest;
        });
    }
}
