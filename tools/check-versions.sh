#!/usr/bin/env bash
# Fails when the pinned Flutter release differs between app/Dockerfile (the web image, and the pin CI reads) and
# .devcontainer/Dockerfile (the development image), or when compose.yml, the tests and the docs name different database
# images: Dependabot updates only compose.yml.
# docs/rules/environment.md: the Flutter version and checksum in both files change in the same commit.
# CI reads the pin from app/Dockerfile (.github/actions/setup-flutter), so it is the reference.
set -euo pipefail
cd "$(dirname "$0")/.."

ref_version="$(sed -n 's/^ARG FLUTTER_VERSION=//p' app/Dockerfile)"
ref_sha="$(sed -n 's/^ARG FLUTTER_SHA256=//p' app/Dockerfile)"
dev_version="$(sed -n 's/^ARG FLUTTER_VERSION=//p' .devcontainer/Dockerfile)"
dev_sha="$(sed -n 's/^ARG FLUTTER_SHA256=//p' .devcontainer/Dockerfile)"

status=0
check() { # what, reference, other, other's name
  if [[ -z "$2" || "$2" != "$3" ]]; then
    echo "Flutter $1 differs: app/Dockerfile '${2}' vs ${4} '${3}'" >&2
    status=1
  fi
}
check version "$ref_version" "$dev_version" .devcontainer/Dockerfile
check checksum "$ref_sha" "$dev_sha" .devcontainer/Dockerfile
[[ $status -eq 0 ]] && echo "Flutter ${ref_version}: app/Dockerfile and .devcontainer/Dockerfile agree."

# The Italian guide names the image an old release introduced, so it is left out.
images=("pgvector/pgvector:[a-z0-9.-]+" -- ':!docs-site/src/content/docs/it')
databases="$(git grep -hoE "${images[@]}" | sort -u)"
if [[ "$(wc -l <<<"$databases")" -ne 1 ]]; then
  echo "The database image differs between files:" >&2
  git grep -nE "${images[@]}" | cut -c1-160 >&2
  status=1
fi
exit $status
