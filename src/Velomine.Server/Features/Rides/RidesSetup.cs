using Velomine.Server.Features.Rides.Import;
using Velomine.Server.Features.Rides.Ingestion;
using Velomine.Server.Features.Rides.Watch;

namespace Velomine.Server.Features.Rides;

public static class RidesSetup
{
    public static IServiceCollection AddRides(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<RidesOptions>().BindConfiguration("Velomine");
        services.AddOptions<RideImportOptions>().BindConfiguration("Velomine:Imports")
            .Validate(o => o.MaxArchiveMb > 0, "Velomine:Imports:MaxArchiveMb must be 1 or more.")
            .ValidateOnStart();
        // The operator of the cloud service has no members' folders, and a path set there by mistake must not open one.
        var watching = !string.IsNullOrWhiteSpace(configuration["Velomine:Watch:Path"]);
        services.AddOptions<WatchFolderOptions>().BindConfiguration("Velomine:Watch")
            .Validate(_ => !watching || !configuration.GetValue("Velomine:Accounts:Cloud", false),
                "Velomine:Watch:Path is for a self-hosted server and cannot be set with Velomine:Accounts:Cloud.")
            .ValidateOnStart();
        services.AddSingleton<RideFileStore>();
        services.AddSingleton<ImportStore>();
        services.AddSingleton<IngestionQueue>();
        services.AddSingleton<ImportQueue>();
        services.AddSingleton<PowerBestsBackfill>();
        services.AddSingleton<RideReparseService>();
        services.AddSingleton<WatchFolderService>();
        if (configuration.GetValue("Velomine:Background:Enabled", true))
        {
            services.AddHostedService<RideIngestionService>();
            services.AddHostedService<ImportService>();
            services.AddHostedService(sp => sp.GetRequiredService<PowerBestsBackfill>());
            services.AddHostedService(sp => sp.GetRequiredService<RideReparseService>());
            if (watching) services.AddHostedService(sp => sp.GetRequiredService<WatchFolderService>());
        }
        return services;
    }
}
