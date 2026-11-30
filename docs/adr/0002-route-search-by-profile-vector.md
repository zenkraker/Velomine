# 0002. Routes are found by a measured profile vector, with an optional intent model

Status: accepted.

## Why

Riders will look for routes by feel ("a steep climb that makes me sweat", "something to unwind"), on a map, among routes
other riders shared. A route has no time and no sensor data, so the only honest basis is what can be measured from its
line: how much of it lies at each gradient, its steepest and longest sustained climbs, its climbing per kilometre,
whether it is a loop, its surface, and an estimated moving time at one fixed reference effort. Each route is measured once
when it is saved, and the numbers are stored as a vector in PostgreSQL with `pgvector`. The search ranks by distance to a
target in that space, inside the routes the caller may see.

Words become a target through **intents** (easy, hard, steep climbs, flat, rolling, short, long, loop, road, gravel).
A small multilingual model (IBM Granite Embedding 97M Multilingual R2), run in a container of its own, matches the typed
sentence to the closest intents; each intent is a row of our own, tied to a target and a few hard limits
(`docs/training-models.md` S4). Without the model, a word list in English and Italian does the
same job less cleverly. "Easy" and "hard" are about the rider's effort: a route is easy for you when you can ride all of
it at your Zone 2 power without dropping below a minimum speed on its steepest climb, and hard when you cannot.

## Considered options

- **Embed a text description of each route** and compare it with the embedded query. Rejected: it works in a different
  space from the measured numbers, so the physical profile would not take part in ranking, and a generated description
  can only repeat the tags.
- **A language model that writes the target numbers.** Deferred, not rejected: it understands any wording, but it cannot
  run on the small VPS the hosted environments use, and a hosted one would receive what riders type. It can be added later
  through an operator-set, OpenAI-compatible endpoint and fill the same target.
- **Plain columns and a sort, no pgvector.** Enough for ten numbers and a few thousand routes; pgvector was chosen by
  the owner for the single distance operator, the index, and "routes like this activity" without extra code.
- **A word list only.** Kept as the fallback.

## Consequences

- The Postgres image changes from `postgres:17` to a pgvector build of the same major version, in `docker-compose.yml`
  and in the Testcontainers setup, which must use the same image. Self-hosters pull a different image, and the release
  notes say so. A migration enables the extension.
- A route's profile and its analysis version are stored with it. A change to how a route is measured raises the
  version and the routes are measured again, as `RideParserVersion` does for rides.
- The intent model runs in a **separate container**, Hugging Face's Text Embeddings Inference (TEI) CPU image, with the
  model baked in at a pinned revision so it never downloads at start. The server calls it over HTTP on the internal
  network. This avoids converting a ModernBERT model for an in-process runtime, keeps a model crash out of the API, and
  lets the demo and dev environments share one copy on the 2 GB VPS. The container has a memory limit, so a crash is one
  container and says why. TEI is not published by the model's owner, so it is a community dependency the owner approved.
- The model is on by default. `VELOMINE__ROUTES__INTENTS__MODEL__ENABLED=false` turns the feature off, and an unset or
  unreachable address does the same: the word list answers, the server runs, and the failure is logged once. A
  self-hoster can leave the container out of their stack.
- The typed sentence goes only to our own container, never to a third party, and is never logged or stored.
- The estimated time is the same for every rider. A rider's own time and effort are worked out when they search, from
  their FTP and weight, and are not stored on the route.
- Rides are never searched by vector. A ride's line can be measured with the same function, to find routes like it.
- `docs/training-models.md` gains the reference effort and the easy and hard test, with tests against known values.
