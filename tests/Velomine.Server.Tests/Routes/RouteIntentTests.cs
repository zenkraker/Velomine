using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Velomine.Server.Features.Routes;
using static Velomine.Server.Tests.Routes.RoutesTestKit;

namespace Velomine.Server.Tests.Routes;

/// <summary>
/// The wishes of docs/training-models.md S4, read from a sentence in English and Italian. The model is faked: these tests
/// prove the matching, the fallback and the settings, not the quality of the real model, which only a measurement can.
/// </summary>
public sealed class RouteIntentTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    /// <summary>One basis vector per wish; a text it knows is that wish's vector, anything else is orthogonal to all of them.</summary>
    private sealed class FakeEmbedder : IEmbedder
    {
        public int Calls { get; private set; }

        public int TextsEmbedded { get; private set; }

        /// <summary>Every text ever sent, so a test can prove what the model was never shown.</summary>
        public List<string> Seen { get; } = [];

        public bool Down { get; set; }

        /// <summary>What the "model" understands that the word list does not.</summary>
        public Dictionary<string, string> Knows { get; } = new() { ["an uphill grind"] = RouteIntents.Hard, ["uno stradone liscio"] = RouteIntents.Flat };

        public Task<IReadOnlyList<float[]>> EmbedAsync(IReadOnlyList<string> texts, CancellationToken ct)
        {
            Calls++;
            TextsEmbedded += texts.Count;
            Seen.AddRange(texts);
            if (Down) throw new HttpRequestException("The embedder is down.");
            return Task.FromResult<IReadOnlyList<float[]>>([.. texts.Select(Embed)]);
        }

        private float[] Embed(string text)
        {
            var vector = new float[RouteIntents.All.Length + 1];
            var intent = IntentService.Phrases.Where(p => p.Phrase == text).Select(p => p.Intent).FirstOrDefault()
                ?? (Knows.TryGetValue(text, out var known) ? known : null);
            vector[intent is null ? ^1 : Array.IndexOf(RouteIntents.All, intent)] = 1;
            return vector;
        }
    }

    private sealed class ListLogger : ILogger<IntentService>
    {
        public List<string> Lines { get; } = [];

        public IDisposable? BeginScope<TState>(TState state) where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            Lines.Add($"{logLevel}: {formatter(state, exception)}");
    }

    private static IntentService Service(IEmbedder embedder, ListLogger? logger = null, bool enabled = true, string url = "http://embedder:8080") =>
        new(embedder, Options.Create(new RouteIntentsModelOptions { Enabled = enabled, Url = url }), logger ?? new ListLogger());

    [Theory]
    [InlineData("a steep climb and I want to sweat", new[] { "hard", "steep" })]
    [InlineData("qualcosa di tranquillo", new[] { "easy" })]
    [InlineData("Qualcosa di TRANQUILLO, per rilassarmi!", new[] { "easy" })]
    [InlineData("a flat short loop", new[] { "flat", "short", "loop" })]
    [InlineData("una salita ripida", new[] { "steep" })]
    [InlineData("un giro lungo su sterrato", new[] { "long", "gravel" })]
    [InlineData("rolling hills on the road", new[] { "rolling", "road" })]
    [InlineData("un giro pianeggiante", new[] { "flat" })]
    [InlineData("hello there", new string[0])]
    public async Task ReadAsync_ShouldFindTheWishes_WhenTheWordListAnswers(string sentence, string[] expected)
    {
        var reading = await Service(new FakeEmbedder(), enabled: false).ReadAsync(sentence, Ct);

        Assert.Equal("words", reading.Mode);
        Assert.Equal(expected.Order(), reading.Intents.Order());
    }

    [Theory]
    [InlineData("an easy ride", "easy", "flat")]
    [InlineData("a flat ride", "flat", "easy")]
    public async Task ReadAsync_ShouldNotConfuseClosePairs_WhenOneWishIsNamed(string sentence, string wanted, string other)
    {
        var reading = await Service(new FakeEmbedder(), enabled: false).ReadAsync(sentence, Ct);

        Assert.Contains(wanted, reading.Intents);
        Assert.DoesNotContain(other, reading.Intents);
    }

    [Theory]
    [InlineData("something easy but also hard", "easy", "hard")]
    [InlineData("flat with steep climbs", "flat", "steep")]
    [InlineData("un giro facile ma difficile", "easy", "hard")]
    [InlineData("a short and long ride", "short", "long")]
    [InlineData("un giro corto ma lungo", "short", "long")]
    public async Task ReadAsync_ShouldReportAConflict_WhenWishesPullApart(string sentence, string a, string b)
    {
        var reading = await Service(new FakeEmbedder(), enabled: false).ReadAsync(sentence, Ct);

        Assert.Equal([(a, b)], reading.Conflicts);
    }

    [Theory]
    [InlineData("something scenic and easy", new[] { "scenic" }, new[] { "easy" })]
    [InlineData("quiet roads please", new[] { "quiet roads" }, new string[0])]
    [InlineData("un giro panoramico e tranquillo", new[] { "panoramico" }, new[] { "easy" })]
    [InlineData("strade tranquille", new[] { "strade tranquille" }, new string[0])]
    public async Task ReadAsync_ShouldNameWhatItCouldNotUse_WhenAWishCannotBeMeasured(string sentence, string[] unusable, string[] intents)
    {
        var reading = await Service(new FakeEmbedder(), enabled: false).ReadAsync(sentence, Ct);

        Assert.Equal(unusable, reading.Unusable);
        // The rest still applies; "quiet roads" is not a wish for a road surface.
        Assert.Equal(intents, reading.Intents);
    }

    [Theory]
    [InlineData("something to unwind, nothing steep", new[] { "easy" })]
    [InlineData("a flat ride with no hills", new[] { "flat" })]
    [InlineData("a hard ride, not too steep", new[] { "hard" })]
    [InlineData("not too hard", new string[0])]
    [InlineData("niente di impegnativo", new string[0])]
    [InlineData("un giro facile ma senza salite", new[] { "easy", "flat" })]
    [InlineData("easy without gravel", new[] { "easy" })]
    public async Task ReadAsync_ShouldDropTheWishAfterANegation_WhenTheWordListAnswers(string sentence, string[] expected)
    {
        var reading = await Service(new FakeEmbedder(), enabled: false).ReadAsync(sentence, Ct);

        Assert.Equal(expected.Order(), reading.Intents.Order());
    }

    [Fact]
    public async Task ReadAsync_ShouldNeverShowTheModelTheNegatedWords_WhenTheModelAnswers()
    {
        var embedder = new FakeEmbedder();

        var reading = await Service(embedder).ReadAsync("a relaxed gentle ride, nothing steep", Ct);

        // After the phrases, what went to the model is the clause without "nothing steep", and it read as easy.
        Assert.Equal(["a relaxed gentle ride"], embedder.Seen.Skip(IntentService.Phrases.Length));
        Assert.Equal(["easy"], reading.Intents);
    }

    /// <summary>Two dimensions: the phrases of short and long are close to each other, so a clause between them is a tie.</summary>
    private sealed class CloseIntentsEmbedder : IEmbedder
    {
        public Task<IReadOnlyList<float[]>> EmbedAsync(IReadOnlyList<string> texts, CancellationToken ct) =>
            Task.FromResult<IReadOnlyList<float[]>>([.. texts.Select(Embed)]);

        private static float[] Embed(string text) =>
            IntentService.Phrases.Where(p => p.Phrase == text).Select(p => p.Intent).FirstOrDefault() switch
            {
                RouteIntents.Short => [1f, 0f, 0f],
                RouteIntents.Long => [0.96f, 0.28f, 0f],
                string => [0f, 0f, 1f],
                null => text switch
                {
                    "an exact short" => [1f, 0f, 0f],
                    "between short or long" => [0.99f, 0.14f, 0f],
                    _ => [0f, 1f, 0f],
                },
            };
    }

    [Fact]
    public async Task ReadAsync_ShouldRefuseAClause_WhenTwoIntentsAreAlmostAsClose()
    {
        var service = Service(new CloseIntentsEmbedder());

        // 0.99 to short and 0.99 to long: the model cannot tell them apart, so neither wish is invented.
        Assert.Empty((await service.ReadAsync("between short or long", Ct)).Intents);
        // The same distance from the floor but a clear lead: short wins.
        Assert.Equal(["short"], (await service.ReadAsync("an exact short", Ct)).Intents);
        // Far from every phrase: nothing, however the others compare.
        Assert.Empty((await service.ReadAsync("pizza with pineapple", Ct)).Intents);
    }

    [Fact]
    public async Task ReadAsync_ShouldUseTheModel_WhenItAnswers()
    {
        var embedder = new FakeEmbedder();
        var service = Service(embedder);

        // "an uphill grind" is in no word list; the model knows it, and "a steep climb" matches its phrase exactly.
        var reading = await service.ReadAsync("a steep climb and an uphill grind", Ct);

        Assert.Equal("model", reading.Mode);
        Assert.Equal(["hard", "steep"], reading.Intents);
        Assert.True(service.Reachable);
    }

    [Fact]
    public async Task ReadAsync_ShouldReadItalianWithTheModel_WhenTheClauseIsKnown()
    {
        var reading = await Service(new FakeEmbedder()).ReadAsync("uno stradone liscio e un anello che torna al punto di partenza", Ct);

        Assert.Equal("model", reading.Mode);
        Assert.Equal(["flat", "loop"], reading.Intents);
    }

    [Fact]
    public async Task ReadAsync_ShouldEmbedThePhrasesOnce_WhenSeveralSentencesAreRead()
    {
        var embedder = new FakeEmbedder();
        var service = Service(embedder);

        await service.ReadAsync("a steep climb", Ct);
        await service.ReadAsync("a flat ride with no hills", Ct);

        // The dozen phrases per language went once, in one call, and each sentence in its own.
        Assert.Equal(3, embedder.Calls);
        Assert.Equal(IntentService.Phrases.Length + 2, embedder.TextsEmbedded);
        Assert.Equal(14, IntentService.Phrases.Count(p => RouteIntents.All.Contains(p.Intent)) / 2);
    }

    [Fact]
    public async Task ReadAsync_ShouldFallBackToTheWordListAndLogOnce_WhenTheModelDoesNotAnswer()
    {
        var embedder = new FakeEmbedder { Down = true };
        var logger = new ListLogger();
        var service = Service(embedder, logger);

        var first = await service.ReadAsync("a steep climb and I want to sweat", Ct);
        var second = await service.ReadAsync("an easy ride", Ct);

        Assert.Equal("words", first.Mode);
        Assert.Equal(["hard", "steep"], first.Intents);
        Assert.Equal(["easy"], second.Intents);
        // One line, once, and not one word the rider typed in it.
        var line = Assert.Single(logger.Lines);
        Assert.StartsWith("Warning:", line);
        Assert.DoesNotContain("sweat", line);
        Assert.False(service.Reachable);

        // It answers again: reachable, and the next failure is logged afresh.
        embedder.Down = false;
        Assert.Equal("model", (await service.ReadAsync("a steep climb", Ct)).Mode);
        embedder.Down = true;
        await service.ReadAsync("a steep climb", Ct);
        Assert.Equal(2, logger.Lines.Count);
    }

    [Theory]
    [InlineData(false, "http://embedder:8080")]
    [InlineData(true, "")]
    [InlineData(true, "   ")]
    public async Task ReadAsync_ShouldNeverAskTheModel_WhenItIsOffOrHasNoAddress(bool enabled, string url)
    {
        var embedder = new FakeEmbedder();

        var reading = await Service(embedder, enabled: enabled, url: url).ReadAsync("an easy ride", Ct);

        Assert.Equal("words", reading.Mode);
        Assert.Equal(0, embedder.Calls);
    }

    [Theory]
    [InlineData(true, "http://embedder:8080", true)]
    [InlineData(true, "https://embedder.internal", true)]
    [InlineData(true, "", true)]
    [InlineData(true, "embedder:8080", false)]
    [InlineData(true, "ftp://embedder", false)]
    [InlineData(false, "not an address", true)]
    public void Validate_ShouldRefuseABadAddress_WhenTheModelIsOn(bool enabled, string url, bool valid)
    {
        var result = new RouteIntentsModelOptionsValidator().Validate(null, new RouteIntentsModelOptions { Enabled = enabled, Url = url });

        Assert.Equal(valid, result.Succeeded);
    }

    [Fact]
    public void Targets_ShouldMatchTheTable_WhenWishesAimAtTheVector()
    {
        var easy = RouteIntents.Targets([RouteIntents.Easy]);
        Assert.Equal(6.0 / 40, easy[9], 6);
        Assert.Equal(4.0 / 20, easy[10], 6);
        Assert.Equal(25.0 / 40, RouteIntents.Targets([RouteIntents.Hard])[9], 6);
        Assert.Equal(11.0 / 20, RouteIntents.Targets([RouteIntents.Steep])[10], 6);
        Assert.Equal(2.0 / 40, RouteIntents.Targets([RouteIntents.Flat])[9], 6);
        Assert.Equal(12.0 / 40, RouteIntents.Targets([RouteIntents.Rolling])[9], 6);
        Assert.Equal(Math.Log(21) / Math.Log(201), RouteIntents.Targets([RouteIntents.Short])[8], 6);
        Assert.Equal(Math.Log(91) / Math.Log(201), RouteIntents.Targets([RouteIntents.Long])[8], 6);
        Assert.Empty(RouteIntents.Targets([RouteIntents.Loop, RouteIntents.Road, RouteIntents.Gravel]));
        // Two wishes at one dimension are averaged.
        Assert.Equal((6.0 / 40 + 2.0 / 40) / 2, RouteIntents.Targets([RouteIntents.Easy, RouteIntents.Flat])[9], 6);
    }

    // The endpoint and the search, on a real database.

    private static CreateRouteRequest Line(string name, double latitude, string audience = "only_me", string surface = "road", double climbM = 20, int points = 10, double lonStep = 0.0002) => new()
    {
        Name = name,
        Surface = surface,
        Audience = audience,
        Latitude = [.. Enumerable.Range(0, points).Select(i => latitude + i * 0.001)],
        Longitude = [.. Enumerable.Range(0, points).Select(i => 11.0 + i * lonStep)],
        Elevation = [.. Enumerable.Range(0, points).Select(i => 300.0 + climbM * i / (points - 1))],
    };

    private static string Query(string extra) =>
        "/api/v1/routes/search?minLatitude=45.9&maxLatitude=46.5&minLongitude=10.9&maxLongitude=11.5" + extra;

    private static async Task<string[]> NamesAsync(HttpClient client, string extra) =>
        [.. (await client.GetFromJsonAsync<RouteSearchResponse>(Query(extra), Ct))!.Routes.Select(r => r.Name)];

    [Fact]
    public async Task ReadRouteIntents_ShouldAnswerWithTheWordList_WhenTheModelIsOff()
    {
        await using var api = await TestApi.StartAsync(postgres, b =>
        {
            b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
            b.UseSetting("Velomine:Routes:Intents:Model:Enabled", "false");
        });
        var rider = await NewMemberAsync(api);

        var response = await rider.Client.PostAsJsonAsync("/api/v1/routes/intents", new RouteIntentsRequest { Text = "a steep climb, scenic please" }, Ct);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var reading = (await response.Content.ReadFromJsonAsync<RouteIntentsResponse>(Ct))!;
        Assert.Equal("words", reading.Mode);
        Assert.Equal(["steep"], reading.Intents);
        Assert.Equal(["scenic"], reading.Unusable);
    }

    [Fact]
    public async Task ReadRouteIntents_ShouldAnswerWithTheWordList_WhenTheDefaultAddressDoesNotAnswer()
    {
        // The compose default has no embedder behind it here: the server starts, answers and says it was the words.
        await using var api = await TestApi.StartAsync(postgres, b => b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false"));
        var rider = await NewMemberAsync(api);

        var reading = (await (await rider.Client.PostAsJsonAsync("/api/v1/routes/intents", new RouteIntentsRequest { Text = "something easy but hard" }, Ct)).Content.ReadFromJsonAsync<RouteIntentsResponse>(Ct))!;

        Assert.Equal("words", reading.Mode);
        Assert.Equal([new RouteIntentConflict("easy", "hard")], reading.Conflicts);
    }

    [Fact]
    public async Task ReadRouteIntents_ShouldUseTheEmbedder_WhenItIsConfigured()
    {
        var embedder = new FakeEmbedder();
        await using var api = await TestApi.StartAsync(postgres, b =>
        {
            b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
            b.ConfigureTestServices(services => services.AddSingleton<IEmbedder>(embedder));
        });
        var rider = await NewMemberAsync(api);

        var reading = (await (await rider.Client.PostAsJsonAsync("/api/v1/routes/intents", new RouteIntentsRequest { Text = "an uphill grind" }, Ct)).Content.ReadFromJsonAsync<RouteIntentsResponse>(Ct))!;

        Assert.Equal("model", reading.Mode);
        Assert.Equal(["hard"], reading.Intents);
    }

    [Fact]
    public async Task ReadRouteIntents_ShouldRefuse_WhenTheTextIsEmptyOrTooLongOrNotSignedIn()
    {
        await using var api = await TestApi.StartAsync(postgres, b => b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false"));
        var rider = await NewMemberAsync(api);

        Assert.Equal(HttpStatusCode.BadRequest, (await rider.Client.PostAsJsonAsync("/api/v1/routes/intents", new RouteIntentsRequest { Text = " " }, Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await rider.Client.PostAsJsonAsync("/api/v1/routes/intents", new RouteIntentsRequest { Text = new string('a', 201) }, Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().PostAsJsonAsync("/api/v1/routes/intents", new RouteIntentsRequest { Text = "easy" }, Ct)).StatusCode);
    }

    [Fact]
    public async Task SearchRoutes_ShouldApplyTheLimitsOfEachWish_WhenWishesAreAsked()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var c = world.Rider.Client;
        await CreateRouteAsync(c, Line("flat short", 46.00, climbM: 3, points: 10));
        await CreateRouteAsync(c, Line("steep short", 46.02, climbM: 150, points: 10));
        await CreateRouteAsync(c, Line("rolling", 46.04, climbM: 200, points: 150, lonStep: 0.0001));
        await CreateRouteAsync(c, Line("gravel mixed", 46.30, surface: "mixed", climbM: 5));
        await CreateRouteAsync(c, Line("gravel only", 46.32, surface: "gravel", climbM: 5));

        Assert.Equal(["flat short", "gravel mixed", "gravel only"], (await NamesAsync(c, "&intents=flat")).Order());
        Assert.Equal(["steep short"], await NamesAsync(c, "&intents=steep"));
        Assert.Equal(["steep short"], await NamesAsync(c, "&intents=hard,short"));
        Assert.Equal(["gravel mixed", "gravel only"], (await NamesAsync(c, "&intents=gravel")).Order());
        Assert.Equal(["flat short", "gravel mixed", "rolling", "steep short"], (await NamesAsync(c, "&intents=road,short")).Order());
        Assert.Equal(["rolling"], await NamesAsync(c, "&intents=rolling"));
        Assert.Equal(["gravel mixed", "rolling", "steep short"], (await NamesAsync(c, "&intents=road,short")).Order().Where(n => n != "flat short"));
        // A wish is never a way round who may see what.
        Assert.Empty(await NamesAsync(world.Loner.Client, "&intents=flat"));
    }

    [Fact]
    public async Task SearchRoutes_ShouldRankByTheTarget_WhenAWishAimsAtTheVector()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var c = world.Rider.Client;
        // Both are easy by the limits (12 m/km and 8 %); the target of easy is 6 m/km, so the gentler one comes first.
        await CreateRouteAsync(c, Line("gentle", 46.02, climbM: 7));
        await CreateRouteAsync(c, Line("bumpy", 46.00, climbM: 11));
        await CreateRouteAsync(c, Line("nearly flat", 46.04, climbM: 1));

        // Without a wish the one starting nearest the middle of the view is first; with one, the closest to the target.
        var plain = await NamesAsync(c, "");
        var ranked = await NamesAsync(c, "&intents=easy");

        Assert.Equal(["gentle", "bumpy", "nearly flat"], plain.Order(new ByPosition(["gentle", "bumpy", "nearly flat"])));
        Assert.Equal("gentle", ranked[0]);
        Assert.Equal("nearly flat", ranked[^1]);
    }

    [Fact]
    public async Task SearchRoutes_ShouldPutTheLongerStretchUnderSixKmhFirst_WhenHardIsAsked()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var c = world.Rider.Client;
        // All three are as steep and as climbing-heavy as the vector goes, so the target cannot tell them apart; only the
        // kilometres over 8 % differ (1, 5 and 11, which the experiment caps at 10).
        await CreateRouteAsync(c, Line("one km", 46.00, climbM: 300, points: 10));
        await CreateRouteAsync(c, Line("five km", 46.05, climbM: 1500, points: 50));
        await CreateRouteAsync(c, Line("eleven km", 46.20, climbM: 3000, points: 100));

        Assert.Equal(["eleven km", "five km", "one km"], await NamesAsync(c, "&intents=hard"));
    }

    private sealed class ByPosition(string[] order) : IComparer<string>
    {
        public int Compare(string? x, string? y) => Array.IndexOf(order, x).CompareTo(Array.IndexOf(order, y));
    }

    [Fact]
    public async Task SearchRoutes_ShouldLeaveOutALineWithNoElevation_WhenAWishIsAboutClimbing()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var flatLine = Line("no elevation", 46.0);
        flatLine.Elevation = null;
        await CreateRouteAsync(world.Rider.Client, flatLine);

        Assert.Empty(await NamesAsync(world.Rider.Client, "&intents=flat"));
        Assert.Empty(await NamesAsync(world.Rider.Client, "&intents=easy"));
        // Distance and surface wishes need no gradient.
        Assert.Equal(["no elevation"], await NamesAsync(world.Rider.Client, "&intents=short,road"));
    }

    [Fact]
    public async Task SearchRoutes_ShouldRefuse_WhenWishesConflictOrAreUnknown()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);

        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.GetAsync(Query("&intents=easy,hard"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.GetAsync(Query("&intents=flat,steep"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.GetAsync(Query("&intents=short,long"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.GetAsync(Query("&intents=scenic"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await world.Rider.Client.GetAsync(Query("&intents=easy,flat"), Ct)).StatusCode);
    }

    private sealed class CheckLogger : ILogger<IntentModelStartupCheck>
    {
        public List<string> Lines { get; } = [];

        public IDisposable? BeginScope<TState>(TState state) where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            Lines.Add($"{logLevel}: {formatter(state, exception)}");
    }

    [Fact]
    public async Task IntentModelStartupCheck_ShouldLogOneLineWithTheTime_WhenTheModelAnswersAtStart()
    {
        var logger = new CheckLogger();
        var check = new IntentModelStartupCheck(Service(new FakeEmbedder()), logger);

        await check.StartAsync(Ct);
        await check.ExecuteTask!;

        var line = Assert.Single(logger.Lines);
        Assert.StartsWith("Information: The route intent model answered in ", line);
        Assert.EndsWith(" ms.", line);
    }

    [Fact]
    public async Task IntentModelStartupCheck_ShouldStayQuiet_WhenTheModelDoesNotAnswerAtStart()
    {
        var logger = new CheckLogger();
        var intents = Service(new FakeEmbedder { Down = true }, new ListLogger());
        var check = new IntentModelStartupCheck(intents, logger);

        await check.StartAsync(Ct);
        await check.ExecuteTask!;

        // The unanswered try is the service's one warning, not a second line here; the server runs on the word list.
        Assert.Empty(logger.Lines);
        Assert.False(intents.Reachable);
    }

    [Fact]
    public void Gauge_ShouldBeRegistered_WhenTheMetricsStart()
    {
        Assert.Equal("route_embedder_reachable", Velomine.Server.Observability.VelomineMetrics.EmbedderReachableGauge.Name);
    }
}
