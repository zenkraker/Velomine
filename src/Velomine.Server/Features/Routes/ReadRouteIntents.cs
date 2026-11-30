using System.Diagnostics;
using FastEndpoints;
using FluentValidation;

namespace Velomine.Server.Features.Routes;

public sealed class RouteIntentsRequest
{
    /// <summary>What the rider feels like riding, in their own words, English or Italian. At most 200 characters.</summary>
    public required string Text { get; set; }
}

public sealed class RouteIntentsValidator : Validator<RouteIntentsRequest>
{
    public RouteIntentsValidator()
    {
        RuleFor(x => x.Text).NotEmpty().MaximumLength(200);
    }
}

/// <summary>Two wishes that pull in different directions: the rider is asked which one they meant.</summary>
public sealed record RouteIntentConflict(string A, string B);

/// <summary>
/// What a sentence meant. Mode is "model" when the embedder answered and "words" when the word list did. Intents are
/// among easy, hard, steep, flat, rolling, short, long, loop, road and gravel. Unusable are the wishes the app cannot
/// measure ("scenic", "quiet roads"), in the form they were recognised; the rest of the sentence still applies.
/// </summary>
public sealed record RouteIntentsResponse(string Mode, string[] Intents, RouteIntentConflict[] Conflicts, string[] Unusable);

/// <summary>
/// Reads a typed sentence into wishes for the route search. It is a POST so the sentence is in a body, never in an
/// address; it goes only to our own embedder container, is never logged or stored, and the call shares the search's
/// rate limit.
/// </summary>
public sealed class ReadRouteIntents(IntentService intents) : Endpoint<RouteIntentsRequest, RouteIntentsResponse>
{
    public override void Configure()
    {
        Post("routes/intents");
        Options(b => b.RequireRateLimiting("route-search"));
        Description(d => d.Accepts<RouteIntentsRequest>("application/json").Produces<RouteIntentsResponse>(200).ProducesProblem(400).Produces(401).ProducesProblem(429), clearDefaults: true);
    }

    public override async Task HandleAsync(RouteIntentsRequest req, CancellationToken ct)
    {
        var reading = await intents.ReadAsync(req.Text, ct);
        await Send.OkAsync(
            new RouteIntentsResponse(reading.Mode, reading.Intents, [.. reading.Conflicts.Select(c => new RouteIntentConflict(c.A, c.B))], reading.Unusable),
            ct);
    }
}

/// <summary>
/// Asks the embedder once when the server starts and says in one log line whether it answered and how long it took.
/// It runs only where the model is on and background work is enabled; a model that does not answer is not an error.
/// </summary>
public sealed class IntentModelStartupCheck(IntentService intents, ILogger<IntentModelStartupCheck> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var started = Stopwatch.StartNew();
        if (await intents.ProbeAsync(stoppingToken))
            logger.LogInformation("The route intent model answered in {ElapsedMs} ms.", started.ElapsedMilliseconds);
    }
}
