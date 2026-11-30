using System.Net.Http.Json;
using Microsoft.Extensions.Options;
using Velomine.Server.Observability;

namespace Velomine.Server.Features.Routes;

/// <summary>
/// Bound from "Velomine:Routes:Intents:Model" (<c>VELOMINE__ROUTES__INTENTS__MODEL__ENABLED</c> and
/// <c>VELOMINE__ROUTES__INTENTS__MODEL__URL</c>). The model is the embedder container of ADR 0002; without it, or when
/// it does not answer, a word list in English and Italian does the same job less cleverly and nothing else changes.
/// </summary>
public sealed class RouteIntentsModelOptions
{
    /// <summary>False turns the model off: the word list answers and no request is ever made.</summary>
    public bool Enabled { get; set; } = true;

    /// <summary>The embedder's address on the internal network. Empty counts as off. Never a third party.</summary>
    public string Url { get; set; } = "http://embedder:8080";
}

public sealed class RouteIntentsModelOptionsValidator : IValidateOptions<RouteIntentsModelOptions>
{
    public ValidateOptionsResult Validate(string? name, RouteIntentsModelOptions options) =>
        options.Enabled && !string.IsNullOrWhiteSpace(options.Url)
            && !(Uri.TryCreate(options.Url, UriKind.Absolute, out var uri) && uri.Scheme is "http" or "https")
            ? ValidateOptionsResult.Fail("Velomine:Routes:Intents:Model:Url must be an http or https address, or empty to turn the model off.")
            : ValidateOptionsResult.Success;
}

/// <summary>Turns texts into vectors. The real one asks the embedder container over plain HTTP; a test brings its own.</summary>
public interface IEmbedder
{
    Task<IReadOnlyList<float[]>> EmbedAsync(IReadOnlyList<string> texts, CancellationToken ct);
}

/// <summary>
/// Hugging Face Text Embeddings Inference's <c>POST /embed</c>. The texts go only to the address in the settings, on
/// the internal network, and are never logged here or kept.
/// </summary>
public sealed class HttpEmbedder(HttpClient http, IOptions<RouteIntentsModelOptions> options) : IEmbedder
{
    public async Task<IReadOnlyList<float[]>> EmbedAsync(IReadOnlyList<string> texts, CancellationToken ct)
    {
        using var response = await http.PostAsJsonAsync(
            new Uri(new Uri(options.Value.Url, UriKind.Absolute), "embed"),
            new { inputs = texts, normalize = true, truncate = true },
            ct);
        response.EnsureSuccessStatusCode();
        var vectors = await response.Content.ReadFromJsonAsync<float[][]>(ct) ?? [];
        if (vectors.Length != texts.Count) throw new InvalidOperationException("The embedder answered with the wrong number of vectors.");
        return vectors;
    }
}

/// <summary>What the search understood of a sentence.</summary>
public sealed record IntentReading(string Mode, string[] Intents, (string A, string B)[] Conflicts, string[] Unusable);

/// <summary>
/// Reads a typed sentence into wishes (<see cref="RouteIntents"/>). With the model on and answering, each clause of the
/// sentence is matched to the closest of about a dozen phrases per language, embedded once and kept; otherwise the word
/// list answers. The sentence is never logged or stored, a failure is logged once with no text in it, and whether the
/// embedder answered is a gauge.
/// </summary>
public sealed class IntentService(
    IEmbedder embedder,
    IOptions<RouteIntentsModelOptions> options,
    ILogger<IntentService> logger)
{
    public const string ModelMode = "model";
    public const string WordsMode = "words";

    /// <summary>
    /// How alike a clause and a phrase must be, as cosine similarity of normalised vectors. shortcut: this number is a
    /// first guess, not tuned on the real model and the Italian test phrases; the owner's measurement sets it.
    /// </summary>
    public const float MinSimilarity = 0.55f;

    /// <summary>About a dozen phrases per language, each tied to the wish it names.</summary>
    public static readonly (string Intent, string Phrase)[] Phrases =
    [
        (RouteIntents.Easy, "something easy to unwind"), (RouteIntents.Easy, "a relaxed gentle ride"),
        (RouteIntents.Hard, "a hard ride that makes me sweat"), (RouteIntents.Hard, "a tough challenging effort"),
        (RouteIntents.Steep, "a steep climb"), (RouteIntents.Flat, "a flat ride with no hills"),
        (RouteIntents.Rolling, "rolling hills up and down"), (RouteIntents.Short, "a short quick ride"),
        (RouteIntents.Long, "a long endurance ride"), (RouteIntents.Loop, "a loop that ends where I started"),
        (RouteIntents.Road, "on tarmac roads"), (RouteIntents.Gravel, "gravel and dirt tracks"),
        (RouteIntents.Easy, "qualcosa di tranquillo per rilassarmi"), (RouteIntents.Easy, "un giro facile e rilassato"),
        (RouteIntents.Hard, "un giro duro che mi faccia sudare"), (RouteIntents.Hard, "uno sforzo impegnativo"),
        (RouteIntents.Steep, "una salita ripida"), (RouteIntents.Flat, "un giro pianeggiante senza salite"),
        (RouteIntents.Rolling, "colline con saliscendi"), (RouteIntents.Short, "un giro corto e veloce"),
        (RouteIntents.Long, "un giro lungo di fondo"), (RouteIntents.Loop, "un anello che torna al punto di partenza"),
        (RouteIntents.Road, "su strada asfaltata"), (RouteIntents.Gravel, "su sterrato e strade bianche"),
    ];

    private readonly object gate = new();
    private Task<IReadOnlyList<float[]>>? phraseVectors;
    private bool failureLogged;

    /// <summary>Whether the last try at the embedder answered; null until it was tried or while the model is off.</summary>
    public bool? Reachable { get; private set; }

    private bool ModelOn => options.Value.Enabled && !string.IsNullOrWhiteSpace(options.Value.Url);

    public async Task<IntentReading> ReadAsync(string text, CancellationToken ct)
    {
        var (rest, unusable) = RouteIntents.SplitUnsupported(text);
        string[]? intents = null;
        var mode = WordsMode;
        if (ModelOn)
        {
            try
            {
                intents = await MatchByModelAsync(rest, ct);
                mode = ModelMode;
                Succeeded();
            }
            catch (Exception ex) when (ex is not OperationCanceledException || !ct.IsCancellationRequested)
            {
                Failed();
            }
        }

        intents ??= RouteIntents.MatchWords(rest);
        return new IntentReading(mode, intents, [.. RouteIntents.ConflictsIn(intents)], unusable);
    }

    /// <summary>Asks the embedder once, for the start log line and the gauge; true when it answered.</summary>
    public async Task<bool> ProbeAsync(CancellationToken ct)
    {
        if (!ModelOn) return false;
        try
        {
            await PhraseVectorsAsync(ct);
            Succeeded();
            return true;
        }
        catch (Exception ex) when (ex is not OperationCanceledException || !ct.IsCancellationRequested)
        {
            Failed();
            return false;
        }
    }

    private async Task<string[]> MatchByModelAsync(string rest, CancellationToken ct)
    {
        var phrases = await PhraseVectorsAsync(ct);
        // One sentence can carry several wishes: each clause is matched on its own.
        var clauses = rest.Split([" and ", " but ", " e ", " ma ", " poi "], StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        if (clauses.Length == 0) return [];
        var vectors = await embedder.EmbedAsync(clauses, ct);
        var matched = new HashSet<string>();
        foreach (var vector in vectors)
        {
            string? best = null;
            var bestScore = MinSimilarity;
            for (var i = 0; i < Phrases.Length; i++)
            {
                var score = Cosine(vector, phrases[i]);
                if (score >= bestScore) (best, bestScore) = (Phrases[i].Intent, score);
            }

            if (best is not null) matched.Add(best);
        }

        return [.. RouteIntents.All.Where(matched.Contains)];
    }

    private Task<IReadOnlyList<float[]>> PhraseVectorsAsync(CancellationToken ct)
    {
        lock (gate)
        {
            // Embedded once and kept; a failed try is forgotten so the next sentence tries again.
            var task = phraseVectors ??= embedder.EmbedAsync([.. Phrases.Select(p => p.Phrase)], CancellationToken.None);
            if (task.IsFaulted) phraseVectors = null;
            return task.WaitAsync(ct);
        }
    }

    private static float Cosine(float[] a, float[] b)
    {
        float dot = 0, na = 0, nb = 0;
        for (var i = 0; i < Math.Min(a.Length, b.Length); i++)
        {
            dot += a[i] * b[i];
            na += a[i] * a[i];
            nb += b[i] * b[i];
        }

        return na == 0 || nb == 0 ? 0 : dot / MathF.Sqrt(na * nb);
    }

    private void Succeeded()
    {
        Reachable = true;
        VelomineMetrics.EmbedderReachable = 1;
        failureLogged = false;
    }

    private void Failed()
    {
        lock (gate) phraseVectors = null;
        Reachable = false;
        VelomineMetrics.EmbedderReachable = 0;
        // Once, until it answers again, and with no text in it: the word list answers meanwhile.
        if (failureLogged) return;
        failureLogged = true;
        logger.LogWarning("The route intent model did not answer on POST routes/intents; the word list answers instead.");
    }
}
