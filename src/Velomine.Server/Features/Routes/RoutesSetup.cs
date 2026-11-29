namespace Velomine.Server.Features.Routes;

public static class RoutesSetup
{
    public static IServiceCollection AddRoutes(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddSingleton<RouteDownloadTokens>();
        services.AddSingleton<RouteProfileWorker>();
        if (configuration.GetValue("Velomine:Background:Enabled", true))
            services.AddHostedService(sp => sp.GetRequiredService<RouteProfileWorker>());
        return services;
    }
}
