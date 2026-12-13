using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;

namespace Velomine.Server.Features.Routes;

/// <summary>A route with its profile, the shape the search works on.</summary>
public sealed class RouteAndProfile
{
    public required CyclingRoute Route { get; init; }

    public required RouteProfile Profile { get; init; }
}

/// <summary>
/// The wishes the route search understands (docs/training-models.md S4): each has hard limits that filter in SQL and,
/// for some, a target in the profile vector that ranks. The words that name a wish, in English and Italian, are the
/// fallback that answers when the model does not; they are also what the tests pin down.
/// </summary>
public static class RouteIntents
{
    public const string Easy = "easy";
    public const string Hard = "hard";
    public const string Steep = "steep";
    public const string Flat = "flat";
    public const string Rolling = "rolling";
    public const string Short = "short";
    public const string Long = "long";
    public const string Loop = "loop";
    public const string Road = "road";
    public const string Gravel = "gravel";

    public static readonly string[] All = [Easy, Hard, Steep, Flat, Rolling, Short, Long, Loop, Road, Gravel];

    /// <summary>Wishes that pull in different directions: the rider is asked which one they meant (S4).</summary>
    public static readonly (string A, string B)[] Conflicts = [(Easy, Hard), (Flat, Steep), (Short, Long)];

    /// <summary>
    /// EXPERIMENTAL (30 Nov 2026): when "hard" is asked, also rank by how many kilometres of the route fall under 6 km/h
    /// for the reference rider (S2), read from the profile as the share of the distance over 8 % times the distance, up to
    /// <see cref="HardSlowKmCap"/>. The owner wants to see how it works out before it is a rule; false puts the ranking back
    /// to the target alone.
    /// </summary>
    public static readonly bool ExperimentalHardRanking = true;

    /// <summary>Kilometres under 6 km/h that count as fully hard in the experimental ranking: a first guess.</summary>
    public const double HardSlowKmCap = 10;

    /// <summary>Whether two of these conflict, and which pair.</summary>
    public static IEnumerable<(string A, string B)> ConflictsIn(IReadOnlyCollection<string> intents) =>
        Conflicts.Where(c => intents.Contains(c.A) && intents.Contains(c.B));

    /// <summary>
    /// S4 limits, applied in SQL on the route and its profile. A route with no elevation has no gradient to test, so a
    /// wish about climbing leaves it out: it is unknown, never flat.
    /// </summary>
    public static IQueryable<RouteAndProfile> Limit(IQueryable<RouteAndProfile> routes, string intent) => intent switch
    {
        Easy => routes.Where(x => x.Profile.HasElevation && x.Profile.SteepestGradePct <= 8
            && x.Route.ClimbingM * 1000 / x.Route.DistanceM <= 12),
        Hard => routes.Where(x => x.Profile.HasElevation && (x.Profile.SteepestGradePct >= 8
            || x.Route.ClimbingM * 1000 / x.Route.DistanceM >= 20)),
        Steep => routes.Where(x => x.Profile.HasElevation && x.Profile.SteepestGradePct >= 8),
        Flat => routes.Where(x => x.Profile.HasElevation && x.Route.ClimbingM * 1000 / x.Route.DistanceM <= 5
            && x.Profile.SteepestGradePct <= 3),
        Rolling => routes.Where(x => x.Profile.HasElevation
            && x.Route.ClimbingM * 1000 / x.Route.DistanceM >= 8 && x.Route.ClimbingM * 1000 / x.Route.DistanceM <= 18
            && x.Profile.SteepestGradePct <= 8),
        Short => routes.Where(x => x.Route.DistanceM <= 30_000),
        Long => routes.Where(x => x.Route.DistanceM >= 60_000),
        Loop => routes.Where(x => x.Profile.IsLoop),
        // "Mixed" matches either surface.
        Road => routes.Where(x => x.Route.Surface == RouteSurfaces.Road || x.Route.Surface == RouteSurfaces.Mixed),
        Gravel => routes.Where(x => x.Route.Surface == RouteSurfaces.Gravel || x.Route.Surface == RouteSurfaces.Mixed),
        _ => routes,
    };

    /// <summary>
    /// S4 targets as the vector dimensions they aim at (S3: 8 distance, 9 climbing per km, 10 steepest grade), each
    /// scaled as the vector scales it. Two wishes aiming at the same dimension are averaged.
    /// </summary>
    public static Dictionary<int, double> Targets(IEnumerable<string> intents)
    {
        var sums = new Dictionary<int, (double Sum, int Count)>();
        void Aim(int dimension, double value) =>
            sums[dimension] = sums.TryGetValue(dimension, out var s) ? (s.Sum + value, s.Count + 1) : (value, 1);
        foreach (var intent in intents)
        {
            switch (intent)
            {
                case Easy: Aim(9, 6.0 / 40); Aim(10, 4.0 / 20); break;
                case Hard: Aim(9, 25.0 / 40); Aim(10, 10.0 / 20); break;
                // "steepest 10 to 12 %": the middle of it.
                case Steep: Aim(10, 11.0 / 20); break;
                case Flat: Aim(9, 2.0 / 40); break;
                case Rolling: Aim(9, 12.0 / 40); break;
                case Short: Aim(8, Math.Log(1 + 20) / Math.Log(1 + 200)); break;
                case Long: Aim(8, Math.Log(1 + 90) / Math.Log(1 + 200)); break;
            }
        }

        return sums.ToDictionary(p => p.Key, p => p.Value.Sum / p.Value.Count);
    }

    /// <summary>Lower case, no accents, letters and digits only, one space between words: what the word list is matched against.</summary>
    public static string Normalise(string text)
    {
        var decomposed = text.Normalize(NormalizationForm.FormD);
        var builder = new StringBuilder(decomposed.Length);
        foreach (var c in decomposed)
        {
            var category = CharUnicodeInfo.GetUnicodeCategory(c);
            if (category == UnicodeCategory.NonSpacingMark) continue;
            builder.Append(char.IsLetterOrDigit(c) ? char.ToLowerInvariant(c) : ' ');
        }

        return string.Join(' ', builder.ToString().Split(' ', StringSplitOptions.RemoveEmptyEntries));
    }

    /// <summary>The words that name each wish, in English and Italian, already normalised. Longer phrases are listed first where they matter.</summary>
    private static readonly Dictionary<string, string[]> Words = new()
    {
        [Easy] = ["easy", "relaxed", "relaxing", "relax", "gentle", "unwind", "chill", "calm", "tranquillo", "tranquilla", "tranquilli", "facile", "facili", "rilassante", "rilassarmi", "rilassato", "senza fatica", "dolce"],
        [Hard] = ["hard", "tough", "sweat", "sweaty", "suffer", "challenging", "demanding", "difficult", "difficile", "duro", "dura", "faticoso", "faticosa", "sudare", "sudata", "impegnativo", "impegnativa", "mettermi alla prova"],
        [Steep] = ["steep", "steep climb", "steep climbs", "ramp", "ramps", "ripida", "ripide", "ripido", "salita ripida", "salite ripide", "strappo", "strappi", "pendenza"],
        [Flat] = ["flat", "pancake", "no hills", "pianeggiante", "piatto", "piatta", "pianura", "senza salite"],
        [Rolling] = ["rolling", "rolling hills", "hilly", "undulating", "ondulato", "ondulata", "saliscendi", "collinare", "colline"],
        [Short] = ["short", "quick", "brief", "corto", "corta", "breve", "veloce giro"],
        [Long] = ["long", "endurance", "all day", "lungo", "lunga", "fondo", "tutto il giorno"],
        [Loop] = ["loop", "circular", "round trip", "circuito", "anello", "giro ad anello", "ad anello", "circolare"],
        [Road] = ["road", "roads", "tarmac", "asphalt", "strada", "strade", "asfalto"],
        [Gravel] = ["gravel", "dirt", "unpaved", "off road", "sterrato", "sterrata", "ghiaia", "strada bianca", "strade bianche"],
    };

    /// <summary>Wishes the app cannot measure. They are named back to the rider as "couldn't use" and the rest still applies.</summary>
    private static readonly string[] Unsupported =
    [
        "scenic", "views", "view", "quiet roads", "quiet road", "traffic free", "no traffic", "low traffic", "shade", "shady", "cafe", "coffee",
        "panoramico", "panoramica", "panorama", "viste", "vista", "strade tranquille", "strada tranquilla", "poco traffico", "senza traffico",
        "ombra", "ombreggiato", "caffe",
    ];

    /// <summary>The wishes the app cannot measure in a sentence, and the sentence without them, both normalised.</summary>
    public static (string Remaining, string[] Unusable) SplitUnsupported(string text) => SplitUnsupported(text, Unsupported);

    /// <summary>
    /// The phrases of a list in a sentence, and the sentence without them, both normalised. Other readers of a sentence
    /// (the goal sentence) pass their own list, so there is one way to take a wish out of a sentence.
    /// </summary>
    public static (string Remaining, string[] Unusable) SplitUnsupported(string text, IEnumerable<string> unsupported)
    {
        var rest = " " + Normalise(text) + " ";
        var found = new List<string>();
        // Longest first, so "quiet roads" goes before "roads" could be mistaken for a surface.
        foreach (var phrase in unsupported.OrderByDescending(p => p.Length))
        {
            var padded = " " + phrase + " ";
            if (!rest.Contains(padded, StringComparison.Ordinal)) continue;
            found.Add(phrase);
            rest = rest.Replace(padded, " ", StringComparison.Ordinal);
        }

        return (string.Join(' ', rest.Split(' ', StringSplitOptions.RemoveEmptyEntries)), [.. found]);
    }

    private static readonly string[] Negations = ["no", "not", "nothing", "never", "without", "dont", "cant", "wont", "non", "mai", "senza", "niente", "nessun", "nessuno", "nessuna"];

    /// <summary>Words that end what a negation covers: "not faster but fitter" drops "faster" and keeps "fitter".</summary>
    private static readonly string[] Contrasts = ["but", "just", "only", "instead", "though", "ma", "invece", "solo", "pero"];

    /// <summary>"don't", "can't": the normalised text holds "don t".</summary>
    private static readonly Regex NegatedContraction = new(
        @" (?:don|doesn|didn|won|can|isn|aren|wasn|couldn|wouldn|shouldn) t(?= )", RegexOptions.CultureInvariant | RegexOptions.Compiled);

    /// <summary>The sentence without what a negation covers, for route wishes: <see cref="DropNegated(string, IEnumerable{string}, int)"/> with the route wishes' own phrases and the two words after it.</summary>
    public static string DropNegated(string normalised) => DropNegated(normalised, Words.Values.SelectMany(w => w), 2);

    /// <summary>
    /// The sentence without what a negation covers: a negation word and the <paramref name="reach"/> words after it, up to
    /// a word like "but" ("nothing steep", "not too hard", "senza salite ripide"), because a reader matches the word
    /// "steep" and not the "nothing" before it. Phrases of <paramref name="wishes"/> that are a wish on their own and start
    /// with a negation word ("no hills", "senza salite") stay. shortcut: the rider is not told the wish was dropped and it
    /// does not exclude anything; a rule that excludes needs a field on the search.
    /// </summary>
    public static string DropNegated(string normalised, IEnumerable<string> wishes, int reach)
    {
        var phrases = wishes.ToArray();
        var words = NegatedContraction.Replace(" " + normalised + " ", " not")
            .Split(' ', StringSplitOptions.RemoveEmptyEntries);
        var kept = new List<string>(words.Length);
        for (var i = 0; i < words.Length; i++)
        {
            if (!Negations.Contains(words[i]) || StartsAWish(phrases, words, i))
            {
                kept.Add(words[i]);
                continue;
            }

            var covered = 0;
            while (covered < reach && i + 1 < words.Length && !Contrasts.Contains(words[i + 1]))
            {
                i++;
                covered++;
            }
        }

        return string.Join(' ', kept);
    }

    private static bool StartsAWish(string[] phrases, string[] words, int at) =>
        phrases.Any(phrase => phrase.Split(' ') is [var first, ..] && Negations.Contains(first)
            && string.Join(' ', words.Skip(at).Take(phrase.Count(c => c == ' ') + 1)) == phrase);

    /// <summary>The wishes whose words are in this sentence. It is the fallback, and the same for every rider.</summary>
    public static string[] MatchWords(string normalisedText)
    {
        var matched = MatchingKeys(normalisedText, Words);
        return [.. All.Where(matched.Contains)];
    }

    /// <summary>The keys whose words or phrases are whole words of this normalised sentence, in the order of <paramref name="wordsByKey"/>.</summary>
    public static string[] MatchingKeys(string normalisedText, IEnumerable<KeyValuePair<string, string[]>> wordsByKey)
    {
        var padded = " " + normalisedText + " ";
        return [.. wordsByKey.Where(k => k.Value.Any(word => padded.Contains(" " + word + " ", StringComparison.Ordinal))).Select(k => k.Key)];
    }
}
