# Agent defaults for the dev container

`post-create.sh` copies the files in `claude/` to `~/.state/claude` (`CLAUDE_CONFIG_DIR`) in the `velomine-state` volume when the container is created.

- A file already in the volume is never overwritten, so your changes and logins survive a rebuild. To take a changed default, delete the file in the volume and run `bash .devcontainer/post-create.sh`.
- **Never put credentials here** (`.credentials.json`, API keys, tokens): this folder is committed. Sign in once inside the container; the login stays in the volume.
