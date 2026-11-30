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
- [ ] The model runs in its own container, a Hugging Face Text Embeddings Inference (TEI) CPU image pinned by exact version tag, with IBM Granite Embedding 97M Multilingual R2 baked in at a pinned revision, so it never downloads from the internet when it starts. The server calls it over plain HTTP on the internal network and matches the sentence to the closest intents (about a dozen phrases per language, embedded once and kept).
- [ ] `docker-compose.yml` has the `embedder` service with a memory limit, no published port, and a health check; on the shared VPS one embedder project serves demo and dev, as Traefik's own project does, and a self-hoster can leave it out.
- [x] Two settings, validated on start: `VELOMINE__ROUTES__INTENTS__MODEL__ENABLED` (default `true`; `false` turns the feature off) and `VELOMINE__ROUTES__INTENTS__MODEL__URL` (the container's address, defaulting to the compose service). With the model off, unset, unreachable or failing, a bilingual word list answers, the server starts and runs, the failure is logged once with the route template only, and the rest of the search is unchanged.
- [x] Conflicting intents (easy with hard, flat with steep climbs) appear as chips with a one-line note, and the rider taps the one they meant.
- [x] Wishes the app cannot measure ("scenic", "quiet roads") are listed under the box as "couldn't use", and the rest still applies.
- [ ] The sentence goes only to our own container over the internal network, never to a third party, and is never logged or stored; the container writes no request log.
- [x] A gauge for the embedder's reachability and one log line at start saying the model answered and how long it took.
- [x] Tests run sentences in both languages against a fixed set of intents, including close pairs (easy and flat), and a test proves the fallback gives a defined answer with the model off.
- [ ] `docs/dependencies/approved.md` records the TEI image and the model file with exact versions and licences, and the demo and dev environments share the one container.

## Out of scope

- A language model through an operator endpoint, rider-written tags, searching activities.

## Open questions

- None for the choice: **the owner chose IBM Granite Embedding 97M Multilingual R2 on 28 Nov 2026** (Apache 2.0, 97M parameters, 384 numbers per text, 200+ languages), run in a TEI container (decided the same day). Reasoning, as of that date: the shortlist on size, CPU fit and licence was Granite first, multilingual-e5-small as the baseline and Horizon-Labs multilingual-embedding-small as an outsider; EmbeddingGemma (about 308M) was left out as larger with an unconfirmed licence. Every score was the vendor's own and none Italian-specific, so the Italian test phrases decide.
- To do first, in this story: confirm TEI loads this model and gives sensible vectors (TEI's docs list the ModernBERT design, but not this model by name, and one third-party page says it uses CLS pooling, unconfirmed on the official card); pin the revision; measure the container's memory on the 2 GB VPS; run the Italian test phrases. If any of them fails, the story stops and returns to the owner.
- None for the numbers. (Approved 28 Nov by the owner and written in `docs/training-models.md` S4.)

## Notes

Built and verified (server and app tests, with a faked embedder behind the settings): the ten wishes with the limits and targets of `docs/training-models.md` S4 (limits in SQL, targets ranking the candidates by distance to the target on the dimensions each wish aims at, in the profile vector); the bilingual word list; `POST /routes/intents`; the two settings, validated on start, with the word list answering when the model is off, empty, unreachable or failing and the failure logged once without text; the gauge and the one start-up log line; the sentence box, wish chips, conflict chips and the "couldn't use" line in the app.

What remains, and why it was not done here (no TEI image, model files, network access to the model or the 2 GB VPS):

- The `embedder` service in `docker-compose.yml` (TEI CPU image pinned by an exact version tag, IBM Granite Embedding 97M Multilingual R2 baked in at a pinned revision, memory limit, no published port, a health check, one shared project on the VPS, no request log). The tag and the revision are not chosen, and an unpinned image is not allowed.
- Confirming that TEI loads this model and gives sensible vectors (the pooling is unconfirmed), and measuring the container's memory on the 2 GB VPS. If either fails the story returns to the owner.
- The Italian test phrases against the real model: `IntentService.MinSimilarity` (0.55) is a first guess, and the tests prove the matching, the fallback and the settings with a faked embedder only. The phrases are in `IntentService.Phrases` (12 English and 12 Italian, one more pair for easy and hard each).
- `docs/dependencies/approved.md` still names the TEI image and the model "exact revision pinned in `route-search-intents`"; the exact versions and licences are to be recorded when they are pinned, with the demo and dev environments sharing the one container.
- That the container writes no request log, which is a property of how it is run.
- "Hard" ranks by its target only; S2 asks that the further and longer a route falls under 6 km/h the harder it ranks, which needs per-step data the profile does not store.
- Wishes the app cannot measure are recognised from a short word list in both languages, also when the model is on; a wish outside the list is not named back.
