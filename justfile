avd := "velomine"
device := "medium_phone"
image := "system-images;android-36;google_apis_playstore;x86_64"

# Every docker compose command below runs the stack with Dex, the local single sign-on provider.
export COMPOSE_FILE := "docker-compose.yml:compose.development.yaml"

# list commands
default:
    @just --list

# one-time setup: .NET tools and Flutter packages
setup:
    dotnet tool restore
    cd app && flutter pub get

# build and start the whole stack, with Dex, in Docker on http://localhost:8080; run it again after any change
up:
    docker compose up --build -d --wait --remove-orphans

# follow the server's log
logs:
    docker compose logs -f server web

# stop containers (data is kept)
down:
    docker compose down

# stop containers and delete the database, ride files and keys
nuke:
    docker compose down -v

# open psql on the database inside the postgres container
db:
    docker compose exec postgres psql -U velomine velomine

# run the app on the Android emulator: starts it if needed, then hot-reloads against the stack from `just up`
# (needs the Android emulator and a system image, which the dev container does not have: use `just phone` there)
emu:
    #!/usr/bin/env bash
    set -euo pipefail
    avdmanager list avd -c | grep -qx {{avd}} || echo no | avdmanager create avd -n {{avd}} -k "{{image}}" -d {{device}}
    device=$(adb devices | awk '/^emulator-/ {print $1; exit}')
    if [ -z "$device" ]; then
      flutter emulators --launch {{avd}}
      until device=$(adb devices | awk '/^emulator-/ {print $1; exit}') && [ -n "$device" ] \
        && [ "$(adb -s "$device" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 2; done
    fi
    adb -s "$device" reverse tcp:8080 tcp:8080
    adb -s "$device" reverse tcp:5556 tcp:5556
    cd app && flutter run -d "$device"

# run the app on a phone over Wi-Fi adb: `just phone 192.168.1.20:5555`, or `just phone` if it is already connected
phone address="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -n "{{address}}" ]; then adb connect "{{address}}"; fi
    device="{{address}}"
    [ -n "$device" ] || device=$(adb devices | awk 'NR > 1 && $2 == "device" && $1 !~ /^emulator-/ {print $1; exit}')
    [ -n "$device" ] || { echo "No phone connected. Pair it with Wireless debugging, then run: just phone <ip:port>"; exit 1; }
    adb -s "$device" reverse tcp:8080 tcp:8080
    adb -s "$device" reverse tcp:5556 tcp:5556
    cd app && flutter run -d "$device"

# add an EF Core migration: just migration AddSomething
migration name:
    dotnet tool restore
    dotnet ef migrations add {{name}} --project src/Velomine.Server --output-dir Data/Migrations

# regenerate the Dart API client after changing an endpoint
api-client:
    tools/generate-api-client.sh

# regenerate the Riverpod providers after changing a @riverpod declaration
codegen:
    cd app && dart run build_runner build

# regenerate the Dart, Kotlin and Swift channel code after changing app/pigeons/native_api.dart
pigeon:
    cd app && dart run pigeon --input pigeons/native_api.dart && dart format lib/core/native

# run the Kotlin tests: the FIT encoder and the recorder models
android-test:
    cd app/android && ./gradlew :app:testDebugUnitTest -x compileFlutterBuildDebug

# run the app tests against the server built from this tree: `just test-app` for all, or name files
test-app *files:
    docker build -q -t "${VELOMINE_TEST_SERVER_IMAGE:-velomine-server:test}" . >/dev/null
    # The biggest files start first, so the long ones do not run on alone at the end while the other cores sit idle.
    cd app && flutter test {{ if files == "" { "$(ls -S test/*_test.dart)" } else { files } }}

# every check to run before a commit
check:
    @just check-server
    cd app && dart run build_runner build && dart format --set-exit-if-changed lib test && flutter analyze
    @just test-app
    cd app/android && ./gradlew :app:testDebugUnitTest -x compileFlutterBuildDebug

# the server half of `check`: enough for a change that touches no file under app/
check-server:
    dotnet format Velomine.slnx --verify-no-changes
    dotnet test --solution Velomine.slnx
