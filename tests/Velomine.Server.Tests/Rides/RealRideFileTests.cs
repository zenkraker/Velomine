using Velomine.Server.Features.Rides.Ingestion;

namespace Velomine.Server.Tests.Rides;

/// <summary>
/// Files as devices write them, committed under <c>Rides/Samples</c>, with the values they must give. The synthetic
/// files the other tests build describe the shape they want; these describe what a Garmin, a Wahoo and a FIT device
/// actually put on disk, so a parser that only works on the test's own output fails here. The real rides of
/// GoldenCheetah OpenData (the demo's, and <c>Rides/Samples/goldencheetah</c>) are checked against GoldenCheetah's own
/// reading of them, so the metrics are proven on unsteady power, real heart rate and sensor faults.
/// </summary>
public sealed class RealRideFileTests
{
    private static byte[] Sample(string name) =>
        File.ReadAllBytes(Path.Combine(AppContext.BaseDirectory, "Rides", "Samples", name));

    [Fact]
    public void GpxParser_ShouldReadADeviceTrack_WhenItIsAGarminEdgeExport()
    {
        var ride = Assert.Single(RideFileParser.Parse(Sample("garmin-edge.gpx")));

        Assert.Equal("Morning commute", ride.Title);
        Assert.Equal(new DateTimeOffset(2026, 10, 3, 8, 0, 0, TimeSpan.Zero), ride.StartTime);
        Assert.Equal(5, ride.Samples.Count);
        var first = ride.Samples[0];
        Assert.Equal((short?)132, first.HeartRate);
        Assert.Equal((short?)78, first.Cadence);
        Assert.Equal(300f, first.Altitude);
        // 0.0005 of latitude is about 55.6 m, in ten seconds: 5.56 m/s from the positions, not from a speed field.
        Assert.InRange(ride.Samples[1].Latitude!.Value, 46.0004, 46.0006);
    }

    [Fact]
    public void TcxParser_ShouldReadAPowerMeterTrack_WhenItIsAWahooExport()
    {
        var ride = Assert.Single(RideFileParser.Parse(Sample("wahoo-elemnt.tcx")));

        Assert.Equal(new DateTimeOffset(2026, 10, 3, 8, 0, 0, TimeSpan.Zero), ride.StartTime);
        Assert.Equal(5, ride.Samples.Count);
        // A steady, ordered power ramp, which the file states in watts on the extension.
        Assert.Equal([180, 200, 240, 260], ride.Samples.Skip(1).Select(s => (int)s.Power!.Value));
        Assert.Equal((short?)120, ride.Samples[0].HeartRate);
        Assert.Equal(302f, ride.Samples[1].Altitude);
        Assert.Single(ride.Laps);
    }

    [Fact]
    public void FitParser_ShouldReadADeviceFile_WhenItIsATenMinuteRide()
    {
        var ride = Assert.Single(RideFileParser.Parse(Sample("garmin-edge-600s.fit")));

        Assert.Equal("Garmin", ride.Device);
        Assert.Equal(600, ride.Samples.Count);
        Assert.All(ride.Samples, s =>
        {
            Assert.Equal((short?)150, s.HeartRate);
            Assert.Equal((short?)200, s.Power);
        });
    }

    public static TheoryData<string> RidesGoldenCheetahRead => new(GoldenCheetahRides.Metrics.Keys.Order());

    [Theory]
    [MemberData(nameof(RidesGoldenCheetahRead))]
    public void RideMetrics_ShouldAgreeWithGoldenCheetah_WhenBothReadTheSameRealRide(string file)
    {
        var expected = GoldenCheetahRides.Metrics[file];

        var read = RideMetrics.Compute(GoldenCheetahRides.Samples(file));

        // Both tools hold a sample for its second and leave recording gaps out, so on these 56 rides the averages, the
        // distance and the best efforts agree to within 0.4 %, and the average power to 1.0 % on the two rides where it
        // differs at all. Normalized power is up to 1.2 % apart, Velomine a little higher on most rides. Climbing is
        // left out: each tool smooths altitude its own way. TSS is left out: it depends on the FTP each tool was given.
        Near(expected.AvgPowerW, read.AvgPowerW, 0.011);
        Near(expected.NormalizedPowerW, read.NormalizedPowerW, 0.013);
        Near(expected.Best1MinW, read.PowerBests![4], 0.005);
        Near(expected.Best5MinW, read.PowerBests[6], 0.005);
        Near(expected.Best20MinW, read.PowerBests[9], 0.005);
        // A ride without a heart-rate strap, or a trainer ride without a speed sensor, has none in either tool.
        if (expected.AvgHeartRate is { } bpm) Near(bpm, read.AvgHeartRate, 0.005);
        if (expected.DistanceKm is { } km) Near(km, read.DistanceM / 1000, 0.001);

        void Near(double goldenCheetah, double? velomine, double share) =>
            Assert.True(velomine is { } v && Math.Abs(v - goldenCheetah) <= share * goldenCheetah,
                $"{file}: GoldenCheetah {goldenCheetah}, Velomine {velomine}.");
    }

    [Fact]
    public void RideMetrics_ShouldCountTheMovingTimeGoldenCheetahDoes_WhenATrainerRecordsNoSpeed()
    {
        // A real 35-minute trainer ride whose distance stays 0: GoldenCheetah counts 2,022 s of riding out of 2,085 s.
        // Velomine holds each sample until the next, so the last sample adds no second: 2,021.
        var read = RideMetrics.Compute(GoldenCheetahRides.Samples("1-2016_06_03_14_11_43.csv.gz"));

        Assert.Equal(2021, read.MovingS);
    }
}
