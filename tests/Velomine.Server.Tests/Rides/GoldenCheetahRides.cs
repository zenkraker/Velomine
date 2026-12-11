using System.Globalization;
using System.IO.Compression;
using Velomine.Server.Features.Demo;
using Velomine.Server.Features.Rides.Ingestion;

namespace Velomine.Server.Tests.Rides;

/// <summary>What GoldenCheetah itself worked out for a ride, from the athlete's OpenData summary.</summary>
public sealed record GoldenCheetahMetrics(
    double AvgPowerW, double NormalizedPowerW, double? DistanceKm, double? AvgHeartRate, double Best1MinW, double Best5MinW, double Best20MinW);

/// <summary>
/// Real rides from GoldenCheetah OpenData (CC0 1.0), with what real sensors do to a ride: power dropouts, a strap
/// stuck at an impossible heart rate, a second device recording the same ride. They are the demo's rides
/// (<c>Features/Demo/Rides</c>) and a few more under <c>Rides/Samples/goldencheetah</c>, named by athlete and start.
/// </summary>
public static class GoldenCheetahRides
{
    private static readonly string Folder = Path.Combine(AppContext.BaseDirectory, "Rides", "Samples", "goldencheetah");

    /// <summary>The samples of a demo ride, by its file name (<c>3-2017_05_23_17_46_28.csv.gz</c>), or of a sample here.</summary>
    public static IReadOnlyList<Sample> Samples(string name)
    {
        using var stream = typeof(DemoRides).Assembly.GetManifestResourceStream("demo-rides/" + name)
            ?? File.OpenRead(Path.Combine(Folder, name));
        return DemoRides.Read(stream);
    }

    /// <summary>The ride as the gzipped TCX a bike computer exports, starting at <paramref name="start"/> on a drawn loop.</summary>
    public static byte[] Tcx(string name, DateTimeOffset start)
    {
        var ride = new DemoRide(name, start, 0, Samples(name));
        using var buffer = new MemoryStream();
        using (var gzip = new GZipStream(buffer, CompressionLevel.Fastest, leaveOpen: true))
            DemoRides.WriteTcx(gzip, start, DemoRides.Record(ride, powerMeter: true, strap: true, 46.0, 11.0));
        return buffer.ToArray();
    }

    /// <summary>GoldenCheetah's own numbers for the 56 demo rides its summaries cover, by file name.</summary>
    public static IReadOnlyDictionary<string, GoldenCheetahMetrics> Metrics { get; } = File
        .ReadLines(Path.Combine(Folder, "goldencheetah-metrics.csv"))
        .Skip(1)
        .Select(line => line.Split(','))
        .ToDictionary(p => p[0], p =>
        {
            double? Number(int i) => p[i].Length > 0 ? double.Parse(p[i], CultureInfo.InvariantCulture) : null;
            return new GoldenCheetahMetrics(
                Number(1)!.Value, Number(2)!.Value, Number(3), Number(4), Number(5)!.Value, Number(6)!.Value, Number(7)!.Value);
        });
}
