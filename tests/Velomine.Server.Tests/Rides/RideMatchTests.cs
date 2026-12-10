using Velomine.Server.Features.Rides.Ingestion;

namespace Velomine.Server.Tests.Rides;

/// <summary>
/// "The same ride from another app": elapsed times at most 60 s apart, and distances at most 200 m or 2 % of the
/// longer ride apart, whichever is larger. Each edge is tested one unit either side, so moving a limit fails here.
/// </summary>
public sealed class RideMatchTests
{
    [Theory]
    [InlineData(3_600, true)]
    [InlineData(3_660, true)] // the limit is inclusive
    [InlineData(3_661, false)]
    [InlineData(3_539, false)]
    public void SameRide_ShouldAllowAMinuteOfElapsedTime_WhenComparingTwoFiles(double otherElapsedS, bool same) =>
        Assert.Equal(same, RideMatch.SameRide(3_600, 40_000, otherElapsedS, 40_000));

    [Theory]
    // 5 km: 2 % is 100 m, so the fixed 200 m applies.
    [InlineData(5_000, 5_200, true)]
    [InlineData(5_000, 5_201, false)]
    [InlineData(5_000, 4_800, true)]
    [InlineData(5_000, 4_799, false)]
    // 20 km with a shorter copy: 2 % of 20 000 m is 400 m.
    [InlineData(20_000, 19_600, true)]
    [InlineData(20_000, 19_599, false)]
    // 20 km with a longer copy: 2 % of the copy, 408.16 m for 20 408 m and 408.18 m for 20 409 m.
    [InlineData(20_000, 20_408, true)]
    [InlineData(20_000, 20_409, false)]
    public void SameRide_ShouldAllowTwoHundredMetresOrTwoPercentOfTheLongerRide_WhenBothHaveADistance(
        double distanceM, double otherDistanceM, bool same) =>
        Assert.Equal(same, RideMatch.SameRide(3_600, distanceM, 3_600, otherDistanceM));

    [Theory]
    [InlineData(null, 20_000.0, 1_830, true)]
    [InlineData(20_000.0, null, 1_830, true)]
    [InlineData(null, null, 1_830, true)]
    [InlineData(null, null, 1_861, false)] // the elapsed time still decides
    public void SameRide_ShouldGoByTheElapsedTimeAlone_WhenEitherRideHasNoDistance(
        double? distanceM, double? otherDistanceM, double otherElapsedS, bool same) =>
        // An indoor ride has no distance.
        Assert.Equal(same, RideMatch.SameRide(1_800, distanceM, otherElapsedS, otherDistanceM));

    [Fact]
    public void SameRide_ShouldNotBeTheSameRide_WhenTheOtherRideHasNoElapsedTime() =>
        Assert.False(RideMatch.SameRide(1_800, 20_000, null, 20_000));
}
