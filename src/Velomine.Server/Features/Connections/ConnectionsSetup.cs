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
        services.AddSingleton<ConnectionStateTokens>();
        services.AddSingleton<WahooSync>();
        if (configuration.GetValue("Velomine:Background:Enabled", true))
            services.AddHostedService(sp => sp.GetRequiredService<WahooSync>());
        return services;
    }
}
