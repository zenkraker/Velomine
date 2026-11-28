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

- [ ] The first intents are easy, hard, steep climbs, flat, rolling, short, long, loop, road and gravel, each in English and Italian, with the limits and targets of `docs/training-models.md` S4; a sentence can carry several.
- [ ] The model runs in its own container, a Hugging Face Text Embeddings Inference (TEI) CPU image pinned by exact version tag, with IBM Granite Embedding 97M Multilingual R2 baked in at a pinned revision, so it never downloads from the internet when it starts. The server calls it over plain HTTP on the internal network and matches the sentence to the closest intents (about a dozen phrases per language, embedded once and kept).
- [ ] `docker-compose.yml` has the `embedder` service with a memory limit, no published port, and a health check; on the shared VPS one embedder project serves demo and dev, as Traefik's own project does, and a self-hoster can leave it out.
- [ ] Two settings, validated on start: `VELOMINE__ROUTES__INTENTS__MODEL__ENABLED` (default `true`; `false` turns the feature off) and `VELOMINE__ROUTES__INTENTS__MODEL__URL` (the container's address, defaulting to the compose service). With the model off, unset, unreachable or failing, a bilingual word list answers, the server starts and runs, the failure is logged once with the route template only, and the rest of the search is unchanged.
- [ ] Conflicting intents (easy with hard, flat with steep climbs) appear as chips with a one-line note, and the rider taps the one they meant.
- [ ] Wishes the app cannot measure ("scenic", "quiet roads") are listed under the box as "couldn't use", and the rest still applies.
- [ ] The sentence goes only to our own container over the internal network, never to a third party, and is never logged or stored; the container writes no request log.
- [ ] A gauge for the embedder's reachability and one log line at start saying the model answered and how long it took.
- [ ] Tests run sentences in both languages against a fixed set of intents, including close pairs (easy and flat), and a test proves the fallback gives a defined answer with the model off.
- [ ] `docs/dependencies/approved.md` records the TEI image and the model file with exact versions and licences, and the demo and dev environments share the one container.

## Out of scope

- A language model through an operator endpoint, rider-written tags, searching activities.

## Open questions

- None for the choice: **the owner chose IBM Granite Embedding 97M Multilingual R2 on 28 Nov 2026** (Apache 2.0, 97M parameters, 384 numbers per text, 200+ languages), run in a TEI container (decided the same day). Reasoning, as of that date: the shortlist on size, CPU fit and licence was Granite first, multilingual-e5-small as the baseline and Horizon-Labs multilingual-embedding-small as an outsider; EmbeddingGemma (about 308M) was left out as larger with an unconfirmed licence. Every score was the vendor's own and none Italian-specific, so the Italian test phrases decide.
- To do first, in this story: confirm TEI loads this model and gives sensible vectors (TEI's docs list the ModernBERT design, but not this model by name, and one third-party page says it uses CLS pooling, unconfirmed on the official card); pin the revision; measure the container's memory on the 2 GB VPS; run the Italian test phrases. If any of them fails, the story stops and returns to the owner.
- None for the numbers. (Approved 28 Nov by the owner and written in `docs/training-models.md` S4.)
