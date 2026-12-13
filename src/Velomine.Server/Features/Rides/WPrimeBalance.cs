using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Rides.Ingestion;
using Velomine.Server.Features.Sharing;

namespace Velomine.Server.Features.Rides;

/// <summary>
/// How much W′ is left through a ride, by Skiba's differential model (Skiba et al. 2015), GoldenCheetah's default: above
/// critical power the balance drops by the watts over it; below it the deficit closes in proportion to how far below CP
/// the rider is and how empty the reserve is. Pauses carry the balance over unchanged. The balance never goes below 0:
/// a ride that needed more than the W′ in use stops at empty and says so, because a fitted W′ then underestimates the rider.
/// </summary>
public static class WPrimeBalance
{
    /// <summary>One second at <paramref name="watts"/>: the balance after it, between 0 and W′.</summary>
    private static double Step(double balance, double wPrime, int cpW, double watts) =>
        Math.Clamp(watts > cpW ? balance - (watts - cpW) : balance + (cpW - watts) * (wPrime - balance) / wPrime, 0, wPrime);

    /// <summary>
    /// The balance of one ride for the rider's critical power and W′ in use (their own, or the fit over the last 90 days
    /// as of this request). Null when the rider has neither, the ride has no power, or the viewer has no analytics grant.
    /// </summary>
    public static async Task<WPrimeRide?> ForCoachAsync(
        VelomineDbContext db, TimeProvider time, Guid clubId, Guid viewerId, Guid userId, RideStreams streams, CancellationToken ct) =>
        await SharingRules.CanViewAsync(db, clubId, viewerId, userId, DataTypes.Analytics, ct)
            ? ForRide(streams, await FitnessQueries.CriticalPowerAsync(db, await MemberClock.ForAsync(db, userId, time, ct), userId, ct))
            : null;

    /// <summary>
    /// The balance for the stored samples, second by second as normalized power reads them. A sample shows the balance
    /// of its stretch after the seconds up to it, and a stretch holds the balance it ended on.
    /// </summary>
    public static WPrimeRide? ForRide(RideStreams streams, CriticalPowerInUse? cp)
    {
        if (cp is null || streams.Power is not { } power || streams.Time.Length < 2) return null;

        var samples = new Sample[streams.Time.Length];
        for (var i = 0; i < samples.Length; i++)
            samples[i] = new Sample(streams.Time[i], Power: power.Length > i ? power[i] : null);

        var seconds = RideMetrics.Seconds(samples, s => s.Power, RideMetrics.PauseThresholdS(samples));
        if (seconds.Length == 0) return null;

        var wPrime = cp.WPrimeJ;
        double balance = wPrime, lowest = wPrime;
        var ranOut = false;
        var perSample = new int?[samples.Length];
        var stretch = 0;
        for (var i = 0; i < seconds.Length; i++)
        {
            var (secondsStretch, _, last, value) = seconds[i];
            if (i > 0 && secondsStretch != stretch)
            {
                // A stretch ended: it holds the balance it ended on, up to its last sample.
                for (var s = seconds[i - 1].First; s <= seconds[i - 1].Last && s < perSample.Length; s++)
                    perSample[s] = (int)Math.Round(balance);
            }

            ranOut |= value - cp.CpW > balance;
            balance = Step(balance, wPrime, cp.CpW, value);
            lowest = Math.Min(lowest, balance);
            perSample[Math.Min(last, perSample.Length - 1)] = (int)Math.Round(balance);
            stretch = secondsStretch;
        }

        // After the ride the balance is what it ended on: the last reading, and a stop, show that.
        for (var i = 0; i < perSample.Length; i++)
            perSample[i] ??= i > 0 ? perSample[i - 1] : (int)Math.Round(balance);

        return new WPrimeRide(perSample, (int)Math.Round(lowest), wPrime, ranOut, cp.SetByRider);
    }

    /// <summary>The balance after every second of riding, in joules. The whole formula, on its own.</summary>
    public static double[] Series(IReadOnlyList<double> power1Hz, CriticalPowerInUse cp)
    {
        var wPrime = (double)cp.WPrimeJ;
        var balance = wPrime;
        var result = new double[power1Hz.Count];
        for (var i = 0; i < power1Hz.Count; i++)
            result[i] = balance = Step(balance, wPrime, cp.CpW, power1Hz[i]);

        return result;
    }
}

/// <summary>
/// A ride's balance: one entry per stored sample, the lowest it got, the W′ it started from, and whether the ride
/// needed more than that W′.
/// </summary>
public sealed record WPrimeRide(int?[] PerSample, int? MinJ, int WPrimeJ, bool RanOut, bool SetByRider = false);
