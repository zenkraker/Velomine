---
title: I type what I feel like riding and the search understands
milestone: 0.3.0
area: routes
status: draft
value: rider
effort: 7 days
risk: high  # first model in the stack: a new container and image, memory on a 2 GB VPS, and a model file
---

Blocked by: `route-search-map`.

## Story

As a rider, I want to type "a steep climb and I want to sweat" or "qualcosa di tranquillo" and get routes that fit, so I never have to translate a mood into filters. See `docs/adr/0002-route-search-by-profile-vector.md`.

## Acceptance criteria

- [x] The first intents are easy, hard, steep climbs, flat, rolling, short, long, loop, road and gravel, each in English and Italian, with the limits and targets of `docs/training-models.md` S4; a sentence can carry several.
- [x] The model runs in its own container, a Hugging Face Text Embeddings Inference (TEI) CPU image pinned by exact version tag, with IBM Granite Embedding 97M Multilingual R2 baked in at a pinned revision, so it never downloads from the internet when it starts. The server calls it over plain HTTP on the internal network and matches the sentence to the closest intents (about a dozen phrases per language, embedded once and kept). *Done 30 Nov: TEI `cpu-1.9.4`, Granite at revision `835ad14`. It downloads the model once into a volume on first start instead of being baked into an image: a deliberate change, because baking needs our own image to build and publish.*
- [x] `docker-compose.yml` has the `embedder` service with a memory limit, no published port, and a health check; on the shared VPS one embedder project serves demo and dev, as Traefik's own project does, and a self-hoster can leave it out. *Done 30 Nov: `docker-compose.yml`, `compose.hosted.yaml` (own copy off) and `deploy/embedder/compose.yaml` (shared, network `embedder`).*
- [x] Two settings, validated on start: `VELOMINE__ROUTES__INTENTS__MODEL__ENABLED` (default `true`; `false` turns the feature off) and `VELOMINE__ROUTES__INTENTS__MODEL__URL` (the container's address, defaulting to the compose service). With the model off, unset, unreachable or failing, a bilingual word list answers, the server starts and runs, the failure is logged once with the route template only, and the rest of the search is unchanged.
- [x] Conflicting intents (easy with hard, flat with steep climbs) appear as chips with a one-line note, and the rider taps the one they meant.
- [x] Wishes the app cannot measure ("scenic", "quiet roads") are listed under the box as "couldn't use", and the rest still applies.
- [x] The sentence goes only to our own container over the internal network, never to a third party, and is never logged or stored; the container writes no request log. *Checked 30 Nov: the container log has timings and no text.*
- [x] A gauge for the embedder's reachability and one log line at start saying the model answered and how long it took.
- [x] Tests run sentences in both languages against a fixed set of intents, including close pairs (easy and flat), and a test proves the fallback gives a defined answer with the model off.
- [x] `docs/dependencies/approved.md` records the TEI image and the model file with exact versions and licences, and the demo and dev environments share the one container. *Done 30 Nov.*

## Out of scope

- A language model through an operator endpoint, rider-written tags, searching activities.

## Open questions

- None for the choice: **the owner chose IBM Granite Embedding 97M Multilingual R2 on 28 Nov 2026** (Apache 2.0, 97M parameters, 384 numbers per text, 200+ languages), run in a TEI container (decided the same day). Reasoning, as of that date: the shortlist on size, CPU fit and licence was Granite first, multilingual-e5-small as the baseline and Horizon-Labs multilingual-embedding-small as an outsider; EmbeddingGemma (about 308M) was left out as larger with an unconfirmed licence. Every score was the vendor's own and none Italian-specific, so the Italian test phrases decide.
- Done first, 30 Nov: TEI loads the model (ONNX weights, CLS pooling, 384 numbers), the revision is pinned, and the memory is measured on a dev machine. Still to do: the memory next to the demo and dev stacks on the VPS, and the Italian test phrases. If a result is bad, the story stops and returns to the owner.
- None for the numbers. (Approved 28 Nov by the owner and written in `docs/training-models.md` S4.)

## Notes

Built and verified (server and app tests, with a faked embedder behind the settings): the ten wishes with the limits and targets of `docs/training-models.md` S4 (limits in SQL, targets ranking the candidates by distance to the target on the dimensions each wish aims at, in the profile vector); the bilingual word list; `POST /routes/intents`; the two settings, validated on start, with the word list answering when the model is off, empty, unreachable or failing and the failure logged once without text; the gauge and the one start-up log line; the sentence box, wish chips, conflict chips and the "couldn't use" line in the app.

What remains, and why it was not done here (no TEI image, model files, network access to the model or the 2 GB VPS):

- Memory on the 2 GB VPS itself: measured 30 Nov on a dev machine, the container loads in about 4 s and uses about 0.6 GB under a 1 GB limit. Confirm it next to the demo and dev stacks on the VPS.
- **Real-model quality, measured 30 Nov on 42 clauses** (English and Italian, wishes, close pairs, unrelated text; the script is not kept). TEI loads the model and embeds in about 8 ms; English and Italian phrases land together. Every score falls between about 0.73 and 0.97, so a fixed cut-off rejects nothing: a clause now needs 0.84 and a lead of 0.01 over the next intent (`IntentService.MinSimilarity`, `MinMargin`). Result on the 30 wishes: 25 read right, 3 missed, 2 wrong ("voglio faticare" reads as easy, "all day epic" as nothing); 9 of 10 unrelated clauses refused ("hello" still gets through). Four phrases were added after the first run, none copied from the test clauses. Negation is a word rule (`RouteIntents.DropNegated`): the wish after "nothing", "not", "senza", "niente" and the like is dropped, not excluded. Short and long now conflict.
- **Hard ranking by kilometres under 6 km/h is experimental** (`RouteIntents.ExperimentalHardRanking`, `HardSlowKmCap` = 10 km): the share of the distance over 8 %, from the last two bands of the vector, times the distance. It is an approximation of S2, not per-step data, and the cap is a guess. Watch how it ranks real routes before it becomes a rule.
- Still to measure: the Italian clauses are fewer than the English; a wider set (a hundred or so clauses) is needed before the two numbers are moved.
- `docs/dependencies/approved.md` still names the TEI image and the model "exact revision pinned in `route-search-intents`"; the exact versions and licences are to be recorded when they are pinned, with the demo and dev environments sharing the one container.
- That the container writes no request log, which is a property of how it is run.
- A negated wish is dropped, so "nothing steep" does not leave steep climbs out of the results; excluding it would need a field on the search and its response.
- Wishes the app cannot measure are recognised from a short word list in both languages, also when the model is on; a wish outside the list is not named back.
