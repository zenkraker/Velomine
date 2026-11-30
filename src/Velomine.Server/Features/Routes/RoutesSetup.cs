using Microsoft.Extensions.Options;

namespace Velomine.Server.Features.Routes;

public static class RoutesSetup
{
    public static IServiceCollection AddRoutes(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddSingleton<RouteDownloadTokens>();
        services.AddSingleton<RouteProfileWorker>();
        services.AddOptions<RouteIntentsModelOptions>().BindConfiguration("Velomine:Routes:Intents:Model").ValidateOnStart();
        services.AddSingleton<IValidateOptions<RouteIntentsModelOptions>, RouteIntentsModelOptionsValidator>();
        // The sentence goes to our own container on the internal network and nowhere else; a slow embedder is a fallback, not a wait.
        services.AddHttpClient<IEmbedder, HttpEmbedder>(client => client.Timeout = TimeSpan.FromSeconds(3));
        services.AddSingleton<IntentService>();
        if (configuration.GetValue("Velomine:Background:Enabled", true) && configuration.GetValue("Velomine:Routes:Intents:Model:Enabled", true))
            services.AddHostedService<IntentModelStartupCheck>();
        if (configuration.GetValue("Velomine:Background:Enabled", true))
            services.AddHostedService(sp => sp.GetRequiredService<RouteProfileWorker>());
        return services;
    }
}
