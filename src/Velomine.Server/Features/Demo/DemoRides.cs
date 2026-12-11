using System.Globalization;
using System.IO.Compression;
using System.Reflection;
using System.Xml;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Ingestion;
using Environments = Velomine.Server.Features.Rides.Environments;

namespace Velomine.Server.Features.Demo;

/// <summary>One demo ride: a real ride's samples, moved to a recent day.</summary>
/// <param name="Samples">Everything the rider's devices recorded, before the member's own sensors are applied.</param>
public sealed record DemoRide(string Source, DateTimeOffset Start, int UtcOffsetMinutes, IReadOnlyList<Sample> Samples)
{
    /// <summary>A trainer: the altitude never moved more than 5 m.</summary>
    public string Environment => Samples.Select(s => s.Altitude).OfType<float>().ToList() is { Count: > 0 } altitudes
        && altitudes.Max() - altitudes.Min() >= 5
            ? Environments.Outdoor
            : Environments.Indoor;

    /// <summary>The road bike carries the power meter; a ride recorded without one was on the gravel bike.</summary>
    public string BikeKind => Samples.Any(s => s.Power > 0) ? "road" : "gravel";

    public string Discipline => BikeKind == "gravel" ? Disciplines.Gravel : Disciplines.Road;
}

/// <summary>A ride as the member's devices recorded it: a sample a second, and the time each lap starts.</summary>
public sealed record DemoRecording(IReadOnlyList<Sample> Samples, IReadOnlyList<double> LapStartsS);

/// <summary>
/// The demo's rides: real rides from the GoldenCheetah OpenData project (CC0 1.0), one anonymous athlete per member,
/// chosen as <c>Rides/README.md</c> says. Their samples are what those riders' devices recorded; only the day moves, to
/// the last three months, and the route is drawn, because the published data has no positions. Nothing here works out
/// a number Velomine shows: the server reads the files written from these like any upload.
/// </summary>
public static class DemoRides
{
    private const string ResourcePrefix = "demo-rides/";
    private const double AutoLapM = 10_000;

    /// <summary>The demo rider, the one the auto training week belongs to, by the order the members joined in.</summary>
    public const int DemoRiderMember = 3;

    /// <summary>
    /// The rides of the member who joined <paramref name="member"/>-th (1 to 5), at the local time they were ridden. They
    /// keep their weekdays and end in the last week, except the demo rider's: their last ride is yesterday's, two days
    /// after the one before it, which is the week <see cref="DemoTrainingWeek"/> is built on.
    /// </summary>
    public static IReadOnlyList<DemoRide> For(int member, MemberClock clock)
    {
        var assembly = Assembly.GetExecutingAssembly();
        var prefix = $"{ResourcePrefix}{member}-";
        var files = assembly.GetManifestResourceNames()
            .Where(name => name.StartsWith(prefix, StringComparison.Ordinal))
            .Select(name => (Name: name, Local: DateTime.ParseExact(
                name[prefix.Length..^".csv.gz".Length], "yyyy_MM_dd_HH_mm_ss", CultureInfo.InvariantCulture)))
            .OrderBy(file => file.Local)
            .ToList();
        if (files.Count == 0) throw new InvalidOperationException("The demo rides are missing from the build.");

        var days = clock.Today.AddDays(-1).DayNumber - DateOnly.FromDateTime(files[^1].Local).DayNumber;
        if (member != DemoRiderMember) days -= days % 7;
        return [.. files.Select(file =>
        {
            var local = file.Local.AddDays(days);
            var offset = clock.Zone.GetUtcOffset(local);
            using var stream = assembly.GetManifestResourceStream(file.Name)!;
            return new DemoRide(file.Name[ResourcePrefix.Length..], new DateTimeOffset(local, offset).ToUniversalTime(),
                (int)offset.TotalMinutes, Read(stream));
        })];
    }

    /// <summary>
    /// A GoldenCheetah OpenData ride, gzipped: <c>secs,km,power,hr,cad,alt</c> a second apart, with a gap where the device
    /// paused and 0 or nothing where a sensor had no value. The speed is the distance's over four seconds, smoothed as a
    /// device smooths its own: the distance is in whole metres.
    /// </summary>
    public static IReadOnlyList<Sample> Read(Stream gzippedCsv)
    {
        using var reader = new StreamReader(new GZipStream(gzippedCsv, CompressionMode.Decompress));
        reader.ReadLine(); // the header
        var rows = new List<double?[]>();
        while (reader.ReadLine() is { Length: > 0 } line)
            rows.Add([.. line.Split(',').Select(v => double.TryParse(v, CultureInfo.InvariantCulture, out var d) ? d : (double?)null)]);

        static short? Whole(double? value) => value is { } v ? (short)Math.Round(v) : null;
        var samples = new Sample[rows.Count];
        for (var i = 0; i < rows.Count; i++)
        {
            var (before, after) = (rows[Math.Max(0, i - 2)], rows[Math.Min(rows.Count - 1, i + 2)]);
            var seconds = after[0] - before[0];
            samples[i] = new Sample(
                rows[i][0]!.Value,
                Altitude: (float?)rows[i][5],
                Speed: seconds is > 0 and <= 4 ? (float?)((after[1] - before[1]) * 1000 / seconds) : null,
                Distance: (float?)(rows[i][1] * 1000),
                HeartRate: rows[i][3] > 0 ? Whole(rows[i][3]) : null,
                Power: Whole(rows[i][2]),
                Cadence: Whole(rows[i][4]));
        }

        // A ride with no watts at all had no power meter: its zeros are not readings.
        return samples.Any(s => s.Power > 0) ? samples : [.. samples.Select(s => s with { Power = null })];
    }

    /// <summary>
    /// The ride as this member records it: without the power meter, or the heart-rate strap and cadence sensor, they do
    /// not have; a lap every 10 km, as a bike computer laps on its own; and outdoors a route from home and back
    /// (<paramref name="homeLatitude"/>, <paramref name="homeLongitude"/>) that measures the distance recorded.
    /// </summary>
    public static DemoRecording Record(DemoRide ride, bool powerMeter, bool strap, double homeLatitude, double homeLongitude)
    {
        var samples = ride.Samples
            .Select(s => s with
            {
                Power = powerMeter ? s.Power : null,
                HeartRate = strap ? s.HeartRate : null,
                Cadence = strap ? s.Cadence : null,
            })
            .ToList();

        var laps = new List<double> { samples[0].T };
        for (var i = 1; i < samples.Count; i++)
            if (Math.Floor((samples[i].Distance ?? 0) / AutoLapM) > Math.Floor((samples[i - 1].Distance ?? 0) / AutoLapM))
                laps.Add(samples[i].T);

        if (ride.Environment == Environments.Indoor) return new DemoRecording(samples, laps);
        var positions = Loop(samples, homeLatitude, homeLongitude, phase: samples.Count % 360 * Math.PI / 180);
        return new DemoRecording(
            [.. samples.Select((s, i) => s with { Latitude = positions[i].Latitude, Longitude = positions[i].Longitude })],
            laps);
    }

    /// <summary>
    /// Positions on one closed loop from home and back, its shape a wobbly circle scaled to the ride's distance and
    /// walked by arc length, so the track measures the distance the device recorded.
    /// </summary>
    private static (double Latitude, double Longitude)[] Loop(
        IReadOnlyList<Sample> samples, double homeLatitude, double homeLongitude, double phase)
    {
        const int Points = 4096;
        var x = new double[Points + 1];
        var y = new double[Points + 1];
        var length = new double[Points + 1];
        for (var k = 0; k <= Points; k++)
        {
            var theta = 2 * Math.PI * k / Points;
            var radius = 1 + 0.22 * Math.Sin(3 * theta + phase) + 0.08 * Math.Cos(5 * theta);
            (x[k], y[k]) = (radius * Math.Cos(theta), radius * Math.Sin(theta));
            if (k > 0) length[k] = length[k - 1] + Math.Sqrt(Math.Pow(x[k] - x[k - 1], 2) + Math.Pow(y[k] - y[k - 1], 2));
        }

        var scale = samples.Max(s => s.Distance ?? 0) / length[Points];
        var metresPerLongitude = 111_320 * Math.Cos(homeLatitude * Math.PI / 180);
        var result = new (double, double)[samples.Count];
        for (var i = 0; i < samples.Count; i++)
        {
            var along = scale > 0 ? (samples[i].Distance ?? 0) / scale : 0;
            var k = Array.BinarySearch(length, along);
            if (k < 0) k = Math.Max(0, ~k - 1);
            k = Math.Min(k, Points - 1);
            var part = length[k + 1] > length[k] ? (along - length[k]) / (length[k + 1] - length[k]) : 0;
            var east = (x[k] + (x[k + 1] - x[k]) * part - x[0]) * scale;
            var north = (y[k] + (y[k + 1] - y[k]) * part - y[0]) * scale;
            result[i] = (homeLatitude + north / 111_320, homeLongitude + east / metresPerLongitude);
        }

        return result;
    }


    /// <summary>A TCX file as a Garmin export writes one: a lap per lap, a trackpoint per recorded second.</summary>
    public static void WriteTcx(Stream output, DateTimeOffset start, DemoRecording recording)
    {
        const string tcx = "http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2";
        const string tpx = "http://www.garmin.com/xmlschemas/ActivityExtension/v2";
        static string Number(double value) => value.ToString("0.#######", CultureInfo.InvariantCulture);
        static string Instant(DateTimeOffset t) => t.UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss.fff'Z'", CultureInfo.InvariantCulture);

        var samples = recording.Samples;
        var laps = recording.LapStartsS;
        using var xml = XmlWriter.Create(output);
        xml.WriteStartElement("TrainingCenterDatabase", tcx);
        xml.WriteStartElement("Activities", tcx);
        xml.WriteStartElement("Activity", tcx);
        xml.WriteAttributeString("Sport", "Biking");
        xml.WriteElementString("Id", tcx, Instant(start));
        for (var lap = 0; lap < laps.Count; lap++)
        {
            var from = laps[lap];
            var to = lap + 1 < laps.Count ? laps[lap + 1] : samples[^1].T;
            xml.WriteStartElement("Lap", tcx);
            xml.WriteAttributeString("StartTime", Instant(start.AddSeconds(from)));
            xml.WriteElementString("TotalTimeSeconds", tcx, Number(to - from));
            xml.WriteStartElement("Track", tcx);
            foreach (var s in samples.Where(s => s.T >= from && (s.T < to || lap == laps.Count - 1)))
            {
                xml.WriteStartElement("Trackpoint", tcx);
                xml.WriteElementString("Time", tcx, Instant(start.AddSeconds(s.T)));
                if (s.Latitude is { } latitude && s.Longitude is { } longitude)
                {
                    xml.WriteStartElement("Position", tcx);
                    xml.WriteElementString("LatitudeDegrees", tcx, Number(latitude));
                    xml.WriteElementString("LongitudeDegrees", tcx, Number(longitude));
                    xml.WriteEndElement();
                }

                if (s.Altitude is { } altitude) xml.WriteElementString("AltitudeMeters", tcx, Number(altitude));
                if (s.Distance is { } distance) xml.WriteElementString("DistanceMeters", tcx, Number(distance));
                if (s.HeartRate is { } heartRate)
                {
                    xml.WriteStartElement("HeartRateBpm", tcx);
                    xml.WriteElementString("Value", tcx, heartRate.ToString(CultureInfo.InvariantCulture));
                    xml.WriteEndElement();
                }

                if (s.Cadence is { } cadence) xml.WriteElementString("Cadence", tcx, cadence.ToString(CultureInfo.InvariantCulture));
                xml.WriteStartElement("Extensions", tcx);
                xml.WriteStartElement("TPX", tpx);
                if (s.Speed is { } speed) xml.WriteElementString("Speed", tpx, Number(speed));
                if (s.Power is { } power) xml.WriteElementString("Watts", tpx, power.ToString(CultureInfo.InvariantCulture));
                xml.WriteEndElement();
                xml.WriteEndElement();
                xml.WriteEndElement();
            }

            xml.WriteEndElement();
            xml.WriteEndElement();
        }

        xml.WriteEndElement();
        xml.WriteEndElement();
        xml.WriteEndElement();
    }
}
