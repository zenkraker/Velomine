namespace Velomine.Server.Features.Rides.Ingestion;

/// <summary>
/// The generation of the code that turns an original ride file into numbers. Raise <see cref="Current"/> by one in
/// the same change as any fix to parsing or to a ride metric that should reach rides already stored: the server then
/// reads every older ride again from its original file in the background (<see cref="RideReparseService"/>).
/// A change that must not touch history leaves it alone.
/// </summary>
public static class RideParserVersion
{
    // 10: a ride whose speed is 0 all the way (a trainer without a speed sensor) counts the seconds with power or
    // cadence as moving, so its moving time, TSS and averages per moving second are no longer 0.
    // 9: a file without a distance of its own (a GPX) stores the distance measured from its positions as a stream, so
    // the chart can say how far along a moment is.
    // 8: the 8-minute best effort is stored, so the power curve's 8-minute FTP estimate can fire.
    // 7: normalized power keeps its 30-second windows inside one stretch, so a pause can no longer join two efforts,
    // and Friel's steadiness cut is 1.05, so the stored normalized power, intensity factor, TSS and decoupling change
    // and every ride is read again.
    public const int Current = 10;

    /// <summary>Marks a ride as just read with the current parser and records the profile its training load came from.</summary>
    public static void StampRead(this Ride ride, int? ftpW, int? maxHeartRate, int? thresholdHeartRate)
    {
        ride.ParserVersion = Current;
        ride.ReparseFailedVersion = null;
        ride.LoadFtpW = ftpW ?? 0;
        ride.LoadMaxHeartRate = maxHeartRate ?? 0;
        ride.LoadThresholdHeartRate = thresholdHeartRate ?? 0;
    }

    /// <summary>
    /// The FTP a ride's stored intensity factor and TSS were worked out from, for rides read before it was recorded.
    /// Searches the whole numbers near normalized power / intensity factor for the one that reproduces the stored
    /// values; null when nothing does (no power load was stored, or it came from different numbers).
    /// </summary>
    public static int? RecoverFtp(int? normalizedPowerW, double? movingS, double? intensityFactor, double? tss)
    {
        if (normalizedPowerW is not { } np || np <= 0 || movingS is not { } moving || moving <= 0
            || intensityFactor is not { } intensity || intensity <= 0)
            return null;

        var guess = (int)Math.Round(np / intensity);
        var reach = (int)Math.Ceiling(guess * 0.012) + 1; // intensity is stored to two decimals
        int? sameIntensity = null;
        for (var step = 0; step <= reach; step++)
        {
            foreach (var ftp in step == 0 ? new[] { guess } : new[] { guess - step, guess + step })
            {
                if (ftp <= 0) continue;
                var (i, t) = TrainingLoad.PowerLoad(np, moving, ftp);
                if (i != intensity) continue;
                if (tss is null || t == tss) return ftp;
                sameIntensity ??= ftp;
            }
        }
        return sameIntensity;
    }
}
