using System.Text.RegularExpressions;
using Velomine.Server.Features.Routes;

namespace Velomine.Server.Features.Training;

/// <summary>What a sentence says about long-term goals. Targets are in SI units: watts, metres, CTL points.</summary>
public sealed record GoalSentence(string[] Kinds, IReadOnlyDictionary<string, double> Targets, string[] Conflicts, string[] CouldNotUse);

/// <summary>
/// Reads "I want to ride faster but with less time" into goal kinds, in English and Italian, the way
/// <see cref="RouteIntents"/> reads a route wish: whole words and phrases from a list, no model. A conflict is reported
/// only when the sentence holds both sides. Wishes the app cannot plan for come back as couldn't use. shortcut: no
/// negation handling ("not faster" still reads as faster); the rider confirms every chip, so upgrade when real sentences
/// show it matters.
/// </summary>
public static partial class GoalSentenceReader
{
    public const string FasterLessTime = "faster_less_time";

    private static readonly Dictionary<string, string[]> Words = new()
    {
        [LongTermGoalKinds.Fitter] = ["fitter", "fit", "get fit", "stay fit", "fitness", "in shape", "in better shape", "shape", "healthier", "in forma", "piu in forma", "forma", "allenato", "piu allenato"],
        [LongTermGoalKinds.Faster] = ["faster", "fast", "quicker", "quick", "speed", "speedier", "stronger", "more power", "piu veloce", "veloce", "veloci", "velocita", "piu forte", "forte", "andare forte", "piu rapido", "rapido", "piu potenza", "potenza"],
        [LongTermGoalKinds.Endurance] = ["endurance", "stamina", "longer", "further", "farther", "long rides", "long ride", "go the distance", "distance", "resistenza", "piu a lungo", "piu lontano", "lunghe distanze", "giri lunghi", "fondo", "distanza"],
    };

    /// <summary>Having less time to ride: the other side of the <see cref="FasterLessTime"/> conflict.</summary>
    private static readonly string[] LessTime =
    [
        "less time", "little time", "not much time", "short on time", "limited time", "fewer hours", "less hours", "time crunched",
        "meno tempo", "poco tempo", "tempo limitato", "meno ore", "non molto tempo",
    ];

    /// <summary>What the app cannot plan for. Longest first, so "lose some weight" goes before "lose".</summary>
    private static readonly string[] Unsupported =
    [
        "lose some weight", "lose weight", "losing weight", "weight loss", "lose fat", "lose", "burn fat", "burn calories", "calories", "build muscle", "muscle", "slim down",
        "climb more", "more climbing", "climb better",
        "perdere qualche chilo", "perdere peso", "perdere", "dimagrire", "calorie", "massa muscolare", "muscoli", "salire di piu", "piu salite",
    ];

    // A number, then its unit when it has one the sentence can use (watts, kilometres, CTL) or one that measures something else.
    [GeneratedRegex(@"(?<![\p{L}\d])(?<n>\d+(?:[.,]\d+)?)\s*(?<unit>watts?|w|kilometers?|kilometres?|kms?|kilometri|chilometri|ctl|mins?|minutes?|minuti|hrs?|hours?|h|ore|kgs?|kilos?|kilograms?|chili|chilogrammi|lbs?|pounds?|weeks?|settimane|days?|giorni|months?|mesi|times|volte|%)?(?!\p{L})", RegexOptions.CultureInvariant)]
    private static partial Regex NumberWithUnit();

    public static GoalSentence Read(string text)
    {
        var kinds = new HashSet<string>();
        var targets = new Dictionary<string, double>();
        var unitless = new List<double>();
        var rest = NumberWithUnit().Replace(text.ToLowerInvariant(), m =>
        {
            var value = double.Parse(m.Groups["n"].Value.Replace(',', '.'), System.Globalization.CultureInfo.InvariantCulture);
            var unit = m.Groups["unit"].Value;
            switch (unit)
            {
                // A bare whole year ("faster by 2027") is a date, never a target.
                case "" when value is >= 1900 and <= 2100 && value % 1 == 0: break;
                case "": unitless.Add(value); break;
                case "w" or "watt" or "watts": Use(LongTermGoalKinds.Faster, value); break;
                case "ctl": Use(LongTermGoalKinds.Fitter, value); break;
                case "km" or "kms" or "kilometer" or "kilometers" or "kilometre" or "kilometres" or "kilometri" or "chilometri":
                    Use(LongTermGoalKinds.Endurance, value * 1000);
                    break;
                    // Any other unit measures something else (minutes, kilograms, weeks): the number is not a target.
            }

            return " ";
        });

        void Use(string kind, double value)
        {
            kinds.Add(kind);
            targets[kind] = value;
        }

        var (padded, couldNotUse) = SplitUnsupported(rest);
        foreach (var (kind, words) in Words)
            if (words.Any(w => padded.Contains(" " + w + " ", StringComparison.Ordinal))) kinds.Add(kind);

        // A number with no unit belongs to the one goal the sentence names, and only then.
        if (kinds.Count == 1 && unitless.Count == 1 && !targets.ContainsKey(kinds.Single()))
            targets[kinds.Single()] = unitless[0] * (kinds.Single() == LongTermGoalKinds.Endurance ? 1000 : 1);

        var conflicts = kinds.Contains(LongTermGoalKinds.Faster) && LessTime.Any(w => padded.Contains(" " + w + " ", StringComparison.Ordinal))
            ? new[] { FasterLessTime }
            : [];

        return new GoalSentence(
            [.. LongTermGoalKinds.All.Where(kinds.Contains)],
            targets.Where(t => t.Value > 0 && t.Value <= LongTermGoalKinds.MaxTarget(t.Key)).ToDictionary(t => t.Key, t => t.Value),
            conflicts,
            couldNotUse);
    }

    /// <summary>The sentence normalised and padded with spaces, without the wishes the app cannot plan for, and those wishes.</summary>
    private static (string Padded, string[] CouldNotUse) SplitUnsupported(string text)
    {
        var rest = " " + RouteIntents.Normalise(text) + " ";
        var found = new List<string>();
        foreach (var phrase in Unsupported.OrderByDescending(p => p.Length))
        {
            var padded = " " + phrase + " ";
            if (!rest.Contains(padded, StringComparison.Ordinal)) continue;
            found.Add(phrase);
            rest = rest.Replace(padded, " ", StringComparison.Ordinal);
        }

        return (rest, [.. found]);
    }
}
