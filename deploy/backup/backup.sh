#!/usr/bin/env bash
# Encrypted backups of a hosted environment (docker-compose.yml with compose.hosted.yaml) to object storage, with restic.
# Runs on the host as root, next to the running stack; docs/production.md has the setup and the cron line.
#
#   deploy/backup/backup.sh backup         the database, the ride files and the keys, as one snapshot
#   deploy/backup/backup.sh restore-test   the newest snapshot into throwaway containers, checked, then deleted
#   deploy/backup/backup.sh restore        the newest snapshot into this environment, only while its database is empty
#   deploy/backup/backup.sh restic ...     any restic command, for example: init, snapshots
#
# Settings are in the git-ignored .env next to this file (.env.example).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
set -a
# shellcheck source=/dev/null
. deploy/backup/.env
set +a

# Pinned like the compose files' images; Dependabot does not read scripts, so it is updated by hand.
restic_image=restic/restic:0.20.0@sha256:93999df80d4ac6cb148e82d2ef1fe6a81996f17ff535e772723538211b31555a

die() { echo "FAIL $*" >&2; exit 1; }
ok() { echo "ok   $*"; }

# restic [docker run options --] <restic arguments>. A fixed host name: restic groups snapshots by it.
restic() {
  local options=()
  if [[ " $* " == *" -- "* ]]; then
    while [[ "$1" != "--" ]]; do options+=("$1"); shift; done
    shift
  fi
  docker run --rm --hostname velomine -v velomine-restic-cache:/root/.cache/restic \
    -e RESTIC_REPOSITORY -e RESTIC_PASSWORD -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY -e AWS_DEFAULT_REGION \
    ${options[@]+"${options[@]}"} "$restic_image" "$@"
}

container() {
  local id
  id="$(docker compose ps -aq "$1")"
  [[ -n "$id" ]] || die "this environment has no $1 container"
  echo "$id"
}

# The dump and the restored copy hold members' data: only root reads them, and they are deleted on every exit.
scratch="$(mktemp -d /var/tmp/velomine-backup.XXXXXX)"
test_name="velomine-restore-test-$$"
cleanup() {
  docker rm -fv "$test_name-server" "$test_name-db" >/dev/null 2>&1 || true
  docker network rm "$test_name" >/dev/null 2>&1 || true
  rm -rf "$scratch"
}
trap cleanup EXIT

backup() {
  # The database first: a ride's file is saved before its row, so every ride in the dump has its file in the copy after it.
  # Uncompressed, because restic compresses and then stores only what changed since the last snapshot.
  docker compose exec -T postgres pg_dump -Fc -Z0 -U velomine velomine > "$scratch/velomine.dump"
  restic unlock # only locks whose process is gone, from a run that was cut off
  restic -v "$scratch:/db:ro" --volumes-from "$(container server):ro" -- \
    backup --exclude /data/files/imports --exclude /data/files/tmp /db /data/files /data/keys
  # The privacy policy promises that deleted data is out of the backups within 90 days, so snapshots go by age, never by
  # count, and no unused data stays behind in the bucket.
  restic forget --keep-within 2d --keep-within-daily 14d --keep-within-weekly 80d --prune --max-unused 0
  # Uptime Kuma expects this call and alerts when it does not come (docs/production.md).
  if [[ -n "${BACKUP_PING_URL:-}" ]]; then curl -fsS --max-time 20 --retry 3 -o /dev/null "$BACKUP_PING_URL"; fi
  ok "backup finished"
}

restore() {
  docker compose pull -q postgres server # the released images, never a build from source
  docker compose up -d --wait postgres
  local tables
  tables="$(docker compose exec -T postgres psql -U velomine -d velomine -Atc \
    "SELECT count(*) FROM pg_tables WHERE schemaname NOT IN ('pg_catalog', 'information_schema')")"
  [[ "$tables" == 0 ]] || die "the database is not empty; a restore only goes into a new environment"
  docker compose create server
  restic -v "$scratch:/db" --volumes-from "$(container server)" -- restore latest --target /
  docker compose exec -T postgres pg_restore -U velomine -d velomine --exit-on-error < "$scratch/velomine.dump"
  ok "restored; start it with: docker compose up -d --wait"
}

restore_test() {
  local db="$test_name-db" server="$test_name-server" db_image server_image sha rides=0
  db_image="$(docker inspect --format '{{.Config.Image}}' "$(container postgres)")"
  server_image="$(docker inspect --format '{{.Config.Image}}' "$(container server)")"

  restic snapshots --latest 1
  restic -v "$scratch:/restore" -- restore latest --target /restore
  ok "downloaded and decrypted"

  # An internal network: the restored copy reaches no one, so it can send no email.
  docker network create --internal "$test_name" >/dev/null
  docker run -d --name "$db" --network "$test_name" -e POSTGRES_DB=velomine -e POSTGRES_USER=velomine \
    -e POSTGRES_PASSWORD=restore-test "$db_image" >/dev/null
  for _ in $(seq 1 60); do
    # Over TCP: the image's first start answers on the socket before it is ready.
    docker exec "$db" pg_isready -h 127.0.0.1 -U velomine -d velomine >/dev/null 2>&1 && break
    sleep 1
  done
  docker exec -i "$db" pg_restore -U velomine -d velomine --exit-on-error < "$scratch/db/velomine.dump"
  ok "database restored"

  docker exec "$db" psql -v ON_ERROR_STOP=1 -U velomine -d velomine -Atc \
    "SELECT DISTINCT file_sha256 FROM rides.rides WHERE file_sha256 <> ''" > "$scratch/files.txt"
  while read -r sha; do
    [[ "$(sha256sum < "$scratch/data/files/originals/${sha:0:2}/$sha")" == "$sha  -" ]] || die "ride file $sha is missing or damaged"
    rides=$((rides + 1))
  done < "$scratch/files.txt"
  ok "all $rides ride files are there and undamaged"

  compgen -G "$scratch/data/keys/*.xml" >/dev/null || die "the keys are missing"
  ok "the keys are there"

  docker run -d --name "$server" --network "$test_name" -v "$scratch/data:/data" \
    -e CONNECTIONSTRINGS__VELOMINE="Host=$db;Database=velomine;Username=velomine;Password=restore-test" \
    -e VELOMINE__PUBLICURL=http://localhost:8080 -e VELOMINE__BACKGROUND__ENABLED=false "$server_image" >/dev/null
  for _ in $(seq 1 60); do
    if docker exec "$server" wget -q -O /dev/null http://127.0.0.1:8080/health 2>/dev/null; then
      ok "Velomine starts on the restored data"
      docker exec "$db" psql -U velomine -d velomine -c \
        "SELECT (SELECT count(*) FROM accounts.users) AS members, (SELECT count(*) FROM rides.rides) AS activities"
      ok "restore test passed; compare the numbers with the admin overview"
      return
    fi
    sleep 2
  done
  docker logs --tail 30 "$server" >&2
  die "Velomine does not start on the restored data"
}

case "${1:-}" in
  backup) backup ;;
  restore) restore ;;
  restore-test) restore_test ;;
  restic) shift; restic -- "$@" ;;
  *) die "usage: deploy/backup/backup.sh backup | restore-test | restore | restic <arguments>" ;;
esac
