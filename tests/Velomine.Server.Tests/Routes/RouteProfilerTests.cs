using Velomine.Server.Features.Routes;

namespace Velomine.Server.Tests.Routes;

/// <summary>docs/training-models.md S1 to S3: the reference time, easy and hard, the measured climbs and the vector.</summary>
public sealed class RouteProfilerTests
{
    private const double MetresPerDegree = 111_195;

    /// <summary>A line due north from 46.0, 11.0: each leg is a length in metres at a grade in percent, a point every 25 m.</summary>
    private static List<RoutePoint> Line(bool elevation, params (double LengthM, double GradePct)[] legs)
    {
        var points = new List<RoutePoint> { new(46.0, 11.0, elevation ? 300f : null) };
        double along = 0, height = 300;
        foreach (var (length, grade) in legs)
        {
            for (var done = 25.0; done <= length + 0.001; done += 25)
            {
                along += 25;
                height += 25 * grade / 100;
                points.Add(new RoutePoint(46.0 + along / MetresPerDegree, 11.0, elevation ? (float)height : null));
            }
        }

        return points;
    }

    private static double Kmh(double gradePct) =>
        RouteProfiler.SpeedMs(gradePct, RouteProfiler.ReferencePowerW, RouteProfiler.ReferenceRiderKg + RouteProfiler.ReferenceBikeKg) * 3.6;

    [Theory]
    [InlineData(0, 28.4)]
    [InlineData(5, 9.6)]
    [InlineData(8, 6.3)]
    [InlineData(10, 5.1)]
    public void SpeedMs_ShouldMatchTheWorkedValues_WhenTheReferenceRiderRidesAGrade(double gradePct, double expectedKmh)
    {
        Assert.Equal(expectedKmh, Kmh(gradePct), 0.1);
    }

    [Fact]
    public void ReferencePowerW_ShouldBe65PercentOfTheStandInFtp_WhenTheRiderIs75Kilos()
    {
        Assert.Equal(121.875, RouteProfiler.ReferencePowerW, 3);
    }

    [Fact]
    public void Measure_ShouldTimeAFlatRouteAtTheFlatSpeed_WhenTheLineIsFlat()
    {
        var measure = RouteProfiler.Measure(Line(true, (10_000, 0)), RouteSurfaces.Road);

        Assert.Equal(measure.DistanceM / (Kmh(0) / 3.6), measure.EstimatedTimeS!.Value, 3);
        Assert.Equal(0, measure.SteepestGradePct!.Value, 0.01);
        Assert.Equal(0, measure.LongestClimbM!.Value);
    }

    [Fact]
    public void Measure_ShouldCapDescentsAt50KilometresAnHour_WhenTheLineGoesDownASteepHill()
    {
        var measure = RouteProfiler.Measure(Line(true, (5_000, -12)), RouteSurfaces.Road);

        // Without the cap a 12 % descent at this effort is faster than 50 km/h.
        Assert.True(Kmh(-12) > 50);
        Assert.Equal(measure.DistanceM / (50 / 3.6), measure.EstimatedTimeS!.Value, 0);
    }

    [Fact]
    public void Measure_ShouldGiveNoGradeFieldsAndNoVector_WhenTheLineHasNoElevation()
    {
        var measure = RouteProfiler.Measure(Line(false, (3_000, 5)), RouteSurfaces.Gravel);

        Assert.False(measure.HasElevation);
        Assert.Null(measure.SteepestGradePct);
        Assert.Null(measure.LongestClimbM);
        Assert.Null(measure.EstimatedTimeS);
        Assert.Null(measure.Vector);
        // The exact filters still have what they need.
        Assert.InRange(measure.DistanceM, 2_990, 3_010);
        Assert.Equal(46.0, measure.MinLatitude, 6);
        Assert.True(measure.MaxLatitude > 46.02);
    }

    [Fact]
    public void Measure_ShouldFindTheLongestSteadyClimb_WhenTheLineClimbsForAKilometre()
    {
        var measure = RouteProfiler.Measure(Line(true, (2_000, 0), (1_000, 5), (2_000, 0)), RouteSurfaces.Road);

        Assert.InRange(measure.LongestClimbM!.Value, 800, 1_300);
        Assert.InRange(measure.SteepestGradePct!.Value, 4.5, 5.5);
    }

    [Fact]
    public void Measure_ShouldNotCountAShortRamp_WhenTheClimbIsUnder500Metres()
    {
        var measure = RouteProfiler.Measure(Line(true, (2_000, 0), (300, 9), (2_000, 0)), RouteSurfaces.Road);

        Assert.Equal(0, measure.LongestClimbM!.Value);
        Assert.True(measure.SteepestGradePct > 7);
    }

    [Fact]
    public void Measure_ShouldTellALoopFromOutAndBack_WhenTheEndIsNearTheStart()
    {
        var outAndBack = Line(true, (3_000, 0));
        var loop = new List<RoutePoint>(outAndBack) { new(46.0 + 100 / MetresPerDegree, 11.0, 300f) };

        Assert.False(RouteProfiler.Measure(outAndBack, RouteSurfaces.Road).IsLoop);
        Assert.True(RouteProfiler.Measure(loop, RouteSurfaces.Road).IsLoop);
    }

    [Fact]
    public void Measure_ShouldFillTheVectorWithinZeroAndOne_WhenTheLineHasElevation()
    {
        var measure = RouteProfiler.Measure(Line(true, (1_000, 0), (1_000, 5), (1_000, -7)), RouteSurfaces.Mountain);

        var vector = measure.Vector!;
        Assert.Equal(RouteProfiler.VectorLength, vector.Length);
        Assert.All(vector, v => Assert.InRange(v, 0f, 1f));
        // The eight band shares are shares of the distance.
        Assert.Equal(1.0, vector[..8].Sum(), 0.001);
        // Flat, 5 % up (4 to 6 band) and 7 % down (-6 to -2 is not it: below -6 is).
        Assert.True(vector[2] > 0.2);
        Assert.True(vector[4] > 0.2);
        Assert.True(vector[0] > 0.2);
        // Surface is one value each: mountain is the third.
        Assert.Equal([0f, 0f, 1f, 0f], vector[14..18]);
        Assert.Equal(0f, vector[13]);
    }

    [Fact]
    public void Measure_ShouldCapEveryValueAtOne_WhenTheRouteIsFarBeyondTheCaps()
    {
        // 300 km, over 25 km of a 12 % climb: past the distance, climb and time caps.
        var measure = RouteProfiler.Measure(Line(true, (275_000, 0), (25_000, 12)), RouteSurfaces.Mixed);

        var vector = measure.Vector!;
        Assert.Equal(1f, vector[8]);
        Assert.Equal(1f, vector[11]);
        Assert.Equal(1f, vector[12]);
        Assert.Equal(1f, vector[17]);
    }

    [Fact]
    public void ForRide_ShouldMeasureLikeARoute_WhenTheStreamsAreTheSameLine()
    {
        var points = Line(true, (4_000, 4));

        var ride = RouteProfiler.ForRide(
            [.. points.Select(p => (double?)p.Latitude)], [.. points.Select(p => (double?)p.Longitude)], [.. points.Select(p => p.Elevation)]);
        var route = RouteProfiler.Measure(points, RouteSurfaces.Road);

        Assert.Equal(route.EstimatedTimeS, ride.EstimatedTimeS);
        Assert.Equal(route.Vector, ride.Vector);
    }

    [Fact]
    public void ForRide_ShouldLeaveOutPositionsThatAreNotOnEarth_WhenTheStreamHasGaps()
    {
        var points = Line(true, (1_000, 0));
        double?[] latitude = [null, .. points.Select(p => (double?)p.Latitude), 123];
        double?[] longitude = [11, .. points.Select(p => (double?)p.Longitude), 11];
        float?[] altitude = [0, .. points.Select(p => p.Elevation), 0];

        var ride = RouteProfiler.ForRide(latitude, longitude, altitude);

        Assert.InRange(ride.DistanceM, 990, 1_010);
    }

    [Fact]
    public void IsEasyFor_ShouldAgreeWithTheSixKilometreFloor_WhenTheRiderIsTheReferenceRider()
    {
        // No sustained grade above about 8.5 % for the reference rider.
        Assert.True(RouteProfiler.IsEasyFor(8.0, null, null));
        Assert.False(RouteProfiler.IsEasyFor(9.0, null, null));
        Assert.True(RouteProfiler.IsHardFor(9.0, null, null));
        Assert.False(RouteProfiler.IsHardFor(8.0, null, null));
    }

    [Fact]
    public void IsEasyFor_ShouldUseTheRidersOwnFtpAndWeight_WhenTheyHaveThem()
    {
        // 70 kg with 300 W: 195 W is far more than the stand-in's, so a 10 % climb is easy; a 60 kg rider with 120 W is not.
        Assert.True(RouteProfiler.IsEasyFor(10.0, 300, 70));
        Assert.False(RouteProfiler.IsEasyFor(8.0, 120, 60));
    }

    [Fact]
    public void IsEasyFor_ShouldBeNeitherEasyNorHard_WhenTheRouteHasNoElevation()
    {
        Assert.Null(RouteProfiler.IsEasyFor(null, 200, 70));
        Assert.Null(RouteProfiler.IsHardFor(null, 200, 70));
    }
}
