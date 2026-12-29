# Development

How to set up a machine for **working on** Velomine, and the binding [rules](#rules) for the dev container, compose files, CI and releases. To only **run** it, see the [README](../README.md).

The toolchain is a dev container in `.devcontainer/`: the editor, the agents and every SDK at pinned versions. Nothing is installed on your machine but Docker and VS Code.

## How it works

- **[VS Code's Dev Containers extension](https://code.visualstudio.com/docs/devcontainers/containers)** builds the image and attaches the editor to it, so the terminal, the agents, the language servers and the debuggers all run inside.
- **Docker runs inside the container.** `just up` and the tests' Testcontainers start their containers in its own daemon, so your host's Docker socket is never mounted. The container is `--privileged` for that daemon. Ports 8080 (the stack) and 5556 (Dex) are forwarded to your machine.
- **The server is never run from a shell.** `just up` runs `compose.yml`, the same file a self-hoster uses, plus `compose.local.yml`, which adds Dex. Settings go in `.env`; `.env.example` lists every one.
- **What you make stays in three places:**

| Place | What | To delete it |
|-------|------|--------------|
| The `velomine-state` volume | Logins, settings and sessions of the agents and the editor | `docker volume rm velomine-state` |
| The `velomine-cache` volume | Build caches (NuGet, pub, Gradle, npm), the Android home | `docker volume rm velomine-cache`; the next build downloads them again |
| `.dev/` in the repository, git-ignored | Screenshots, local keys | `rm -rf .dev` |

The versions are in `.devcontainer/Dockerfile`, `devcontainer.json` and `post-create.sh`. The image is Debian 12, the last Debian whose apt has JDK 17, which Gradle, CI and the OpenAPI generator need.

**Not in the container:** an Android emulator (use a phone with `just phone`) and a browser to work in (open the forwarded port on your machine). iOS builds need macOS with Xcode.

## Set up

1. **Install Docker Engine with Compose, and [VS Code](https://code.visualstudio.com/)** from Microsoft's build, with the Dev Containers extension (`ms-vscode-remote.remote-containers`). On Arch and CachyOS that is the AUR package `visual-studio-code-bin`: Microsoft's extension refuses to run in the open-source `code` package.
2. **Open the folder**, then choose *Dev Containers: Reopen in Container*. The first start downloads several GB; later starts take seconds.
3. **Set up the project:**

   ```
   just setup                # .NET tools and Flutter packages
   codegraph telemetry off   # once per machine
   codegraph init            # the code index the agents read, in .codegraph/ (git-ignored)
   ```

4. **Sign in once**, inside the container. The logins survive a rebuild.
   - Claude Code: run `claude`, then `/mcp` for the Sentry server.
   - Scaleway: `scw init -p velomine-readonly`, with the read-only key described below.
5. **Try it:** run `just up`, open http://localhost:8080 and sign in as `admin@velomine.local` / `Velomine-dev-1`. After a change, run `just up` again.

For Android, connect the phone once by USB on the host, run `adb tcpip 5555`, then `just phone <phone-ip>:5555` in the container. Android 11+ can pair with *Wireless debugging* instead (`adb pair`).

The presentation site is not served locally: open `site/index.html` in a browser.

## Agents

**Claude Code** reads the project rules from `AGENTS.md`. Do not add a `CLAUDE.md`, here or in a folder above: it would make Claude Code skip `AGENTS.md`. Its version is pinned in `post-create.sh`, and it never updates itself. `post-create.sh` copies the shared defaults in `.devcontainer/config/claude/` into the `velomine-state` volume and never overwrites a file already there: to take a changed default, delete the file in the volume and run `bash .devcontainer/post-create.sh`. That folder is committed, so never put credentials in it.

**Plugins.** `.claude/settings.json` declares them; accept their marketplaces and plugins when Claude Code asks. To install them by hand:

```
claude plugin marketplace add DietrichGebert/ponytail
claude plugin marketplace add flutter/agent-plugins
claude plugin marketplace add dotnet/skills
claude plugin install ponytail@ponytail
claude plugin install dart-flutter@dart-flutter
claude plugin install dotnet-data@dotnet-agent-skills
claude plugin install dotnet-test@dotnet-agent-skills
```

- **ponytail** is mandatory and keeps changes small. The status line shows `[PONYTAIL NOT INSTALLED]` until it is set up. Use `/ponytail-review` before a pull request.
- **dart-flutter**, **dotnet-data** and **dotnet-test** are the official skills for Flutter and Dart, EF Core and .NET tests. `AGENTS.md` wins where a skill disagrees with it.

**MCP servers** are in `.mcp.json`:

| Server | What it gives | Limits |
|--------|---------------|--------|
| CodeGraph | `codegraph_explore`: the source of the relevant symbols with their call paths | Local index only |
| Dart | Analysis, tests and hot reload | The one bundled with the pinned SDK; do not install another |
| Sentry | Errors, traces and logs of the hosted environments | Read-only (`inspect,triage`), hosted |
| Playwright | A headless browser for http://localhost:8080 (`tools/playwright-mcp.json`) | Its `browser_run_code_unsafe` runs any code in the MCP process and it has no browser sandbox, so keep it to this container |
| Scaleway | The hosting resources (`scw mcp`) | Read-only, under the CLI profile `velomine-readonly` |

**The Scaleway key.** In the console, create an IAM application for agents, with a policy scoped to the Velomine project and only these permission sets: `InstancesReadOnly`, `RelationalDatabasesReadOnly`, `DomainsDNSReadOnly`, `ObjectStorageReadOnly`, `IAMReadOnly`, `ContainerRegistryReadOnly` and `VPCReadOnly`. Generate an API key for it and store it with `scw init -p velomine-readonly`. Never use the account key, and never commit a key. Infrastructure is changed by hand, never through the MCP.

## Telemetry

The local stack never sends any: `compose.local.yml` forces `VELOMINE__TELEMETRY__ENABLED=false`, even when your `.env` is a copy of the demo's. Release builds do not upload debug symbols or web source maps.

## Daily work

Run `just` on its own to list every command. The ones used most are in [AGENTS.md](../AGENTS.md); `just db` opens psql on the database.

A debug build of the phone app logs the recorder: `adb logcat -s VelomineRecorder flutter`. `--dart-define=VELOMINE_URL=...` pre-fills its server address.

`flutter run -d web-server` works for quick UI work, but password sign-in needs the cookie, which only works when the web image serves the app. Use `just up` for anything that needs a session.

### Screenshots of the app

A change that alters what a page looks like is checked with screenshots taken in this run, never claimed from reading code. The agent uses the Playwright MCP server on the stack from `just up`:

1. Sign in as the dev account.
2. Set each width with `browser_resize`: 390, 600, 820 and 1300. Pick Day or Night with `browser_emulate_media` (`prefers-color-scheme`).
3. Open each changed route and take `browser_take_screenshot`; the files go to `.dev/playwright/`. `browser_snapshot` lists a page by the names of its buttons, headings and fields.
4. Compare with the page's screen in Google Stitch at 390 and 1300, and at 600 and 820 when the page changes structure there.

A missing browser or MCP server means the check failed, not passed. A blank, unstyled or sign-in screenshot is a harness failure to fix and retake.

Every changed page also gets a width test with fake data (`<Screen>_ShouldNotOverflow_WhenWidthIs<N>` at the same four widths). Fix a "RenderFlex overflowed" error in the layout; do not hide it with `ClipRect`.

## Rules

- **The dev container is the toolchain.** Everything needed to develop, build or test goes into `.devcontainer/` at a pinned version and checksum. The host needs only Docker and VS Code: no install scripts, no host requirements.
- **A tool in the dev container is found through the image**, never through `remoteEnv`, which reaches only the editor's own processes and not the agent or its MCP servers. A single binary goes into `/usr/local/bin`, by download or symlink. A tool with a `bin` folder of its own, or one that fills up after the build, gets an entry in the Dockerfile's `ENV PATH`.
- **The dev container holds no workaround.** Prefer the setting that already exists: flags live on the tool in `.mcp.json`, not in a wrapper script, and a fix that upstream shipped is deleted from the image.
- **Versions agree everywhere** (`tools/check-versions.sh`); how to change one is in *Updating tools*. CI reads the Flutter pin from `app/Dockerfile`.
- **One way to run the server: `compose.yml`, plus an overlay per use.** The root file is the whole stack a self-hoster runs, with no development or hosting extras; it needs Docker only. `compose.local.yml` adds Dex (`just up`). Each hosted environment has exactly one file, `compose.demo.yml`, `compose.dev.yml` or `compose.prod.yml`. What their server runs once is in `compose.shared.yml`, a project of its own, so taking one environment down never stops another. A file holds only what its use changes; a service two of them need is written once and reused with `extends`.
- **Production shares the VPS with the demo and dev.** Every demo and dev container has a memory limit, and production's data is on a disk of its own; keep both true when adding a container.
- **The VPS is set up by hand.** Nothing in the repository provisions it, GitHub has no access to it, and its secrets live only in a git-ignored `.env` per environment.
- **CI gates every change** (`ci.yml`): the `just check` checks, plus generated files committed, API client current and pinned versions agreeing. Dependabot opens its pull requests against `dev`, so `main` only receives merges from `dev`.
- **Build once, promote the same digest** (`release.yml`). Both images are built together with one version, pushed by digest, smoke-tested together, and tagged only then. Merging `dev` into `main` with exactly the files of a dev release gives its images the production tags; anything else is built and tested again.
- **Versions come from git tags.** A push to `dev` is the prerelease `X.Y.Z-dev.N`; a merge to `main` is the next patch version; a minor or major version is a tag `vX.Y.Z` pushed by hand. No versioning action. The demo only runs versions from `main`.
- **Deploying is manual** (`docs/hosting.md`, *Deploy a version*) and never rebuilds.

## Updating tools

After changing the image, rebuild the container (*Dev Containers: Rebuild Container*).

- **Flutter:** change `FLUTTER_VERSION` and `FLUTTER_SHA256` in `app/Dockerfile` **and** `.devcontainer/Dockerfile`, in the same commit (`tools/check-versions.sh`). Take both from Flutter's [release list](https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json). A new minor version may ask for newer Android SDK, NDK, Gradle or Kotlin versions: `packages/flutter_tools/lib/src/android/gradle_utils.dart` names them. Use those in `app/android/` and in the Dockerfile's `sdkmanager` line.
- **.NET, Node, Docker:** change the `version` in `devcontainer.json`, rebuild, and commit the updated `devcontainer-lock.json`.
- **Release binaries** (`just`, CodeGraph, Sentry CLI, Scaleway CLI, `gh`, the Android command-line tools): change the `ARG` version **and** its `*_SHA256` in `.devcontainer/Dockerfile`.
- **Claude Code and the Playwright MCP server:** the versions in `post-create.sh`. Run `bash .devcontainer/post-create.sh` to install them into the volume.
- **Plugins:** `claude plugin update`.

## Troubleshooting

| Problem | What to do |
|---------|-----------|
| `npm: command not found` in a script | Node comes from nvm (`/usr/local/share/nvm`), which only login shells get on `PATH`. Source `nvm.sh` first, as `post-create.sh` does. |
| The build of the container fails at `sha256sum -c` | A version was bumped without its checksum. The message names the file. |
| `port is already allocated` on 8080 | Stop the other program, or set `VELOMINE_PORT` in `.env`. |
| Single sign-on through Dex fails | Dex only accepts `http://localhost:8080/signin-oidc`: keep `VELOMINE_PORT` at 8080, or change the redirect address in `deploy/dex/config.yaml` too. |
| Gradle wants an SDK component or NDK version that is not installed | Add the exact version to the `sdkmanager` line in `.devcontainer/Dockerfile` and rebuild. |
| An old database logs a collation version mismatch | `just nuke`, then `just up`. |

To remove everything, delete the container and its image from the Dev Containers view, then the two volumes and `.dev/`.
