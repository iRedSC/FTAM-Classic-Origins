#!/usr/bin/env bash
# Installs or updates an FTAM Classic: Origins Forge server from this repo and starts it.
# Runs on Linux and in Git Bash on Windows.
#
#   scripts/server.sh [server-dir]
#
# server-dir defaults to ./server in the repo, or ./server-<branch> off main (both gitignored).
# FTAM_SERVER_MEMORY sets the max heap (default 6G); JAVA8 points at a Java 8 binary.

set -euo pipefail

MINECRAFT=1.7.10
FORGE=10.13.4.1614
FORGE_FULL="$MINECRAFT-$FORGE-$MINECRAFT"
FORGE_JAR="forge-$FORGE_FULL-universal.jar"
INSTALLER_URL="https://maven.minecraftforge.net/net/minecraftforge/forge/$FORGE_FULL/forge-$FORGE_FULL-installer.jar"
MEMORY="${FTAM_SERVER_MEMORY:-6G}"

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Any branch but main (dev builds) gets its own server folder, so it never touches the main world.
BRANCH="$(git -C "$REPO" rev-parse --abbrev-ref HEAD)"
if [ "$BRANCH" = main ]; then DEFAULT_SERVER="$REPO/server"; else DEFAULT_SERVER="$REPO/server-$BRANCH"; fi
SERVER="${1:-$DEFAULT_SERVER}"

fail() {
    printf '\033[31m%s\033[0m\n' "$*" >&2
    exit 1
}

say() {
    printf '\033[36m%s\033[0m\n' "$*"
}

# Each step before Java starts is timed, and one line before launch says where the wait went.
now_ms() { date +%s%3N; }
seconds() { printf '%d.%d' $(($1 / 1000)) $(($1 % 1000 / 100)); }
START_MS="${FTAM_START_MS:-$(now_ms)}"
STEPS="${FTAM_STEPS:-}"
timed() {
    local label="$1" start
    shift
    start="$(now_ms)"
    "$@"
    STEPS+="${STEPS:+, }$label $(seconds $(($(now_ms) - start)))"
}

is_java8() {
    [ -x "$1" ] && "$1" -version 2>&1 | head -n 1 | grep -q '"1\.8\.'
}

# Forge 1.7.10 only runs on Java 8, and most machines have something newer on PATH.
find_java8() {
    local candidate
    for candidate in "${JAVA8:-}" "$(command -v java || true)" \
        "$HOME"/.gradle/jdks/*-8-*/bin/java \
        "$HOME"/.local/jdks/*8u*/bin/java \
        /usr/lib/jvm/*-8-*/bin/java /usr/lib/jvm/*8*/jre/bin/java \
        "/c/Program Files/Java/"jre1.8*/bin/java.exe "/c/Program Files/Java/"jdk1.8*/bin/java.exe \
        "/c/Program Files/Eclipse Adoptium/"jdk-8*/bin/java.exe "/c/Program Files/Eclipse Adoptium/"jre-8*/bin/java.exe \
        "/c/Program Files/Zulu/"zulu-8*/bin/java.exe; do
        if [ -n "$candidate" ] && is_java8 "$candidate"; then
            echo "$candidate"
            return
        fi
    done
    fail 'Java 8 not found. Install Temurin 8, or set JAVA8 to its bin/java.'
}

update_repo() {
    say 'Pulling latest pack...'
    # play.cmd pulls the same repo, so a run started alongside it can briefly hit git's lock.
    local attempt
    for attempt in 1 2 3 4 5; do
        git -C "$REPO" pull --ff-only && return
        sleep 2
    done
    fail 'git pull failed. Resolve it in the repo, then run this again.'
}

install_forge() {
    # The marker records which Forge is installed, so changing FORGE above reinstalls it.
    if [ -f "$SERVER/$FORGE_JAR" ] && [ "$(cat "$SERVER/.forge-version" 2>/dev/null)" = "$FORGE_FULL" ]; then
        return
    fi
    say "Installing Forge $FORGE_FULL..."
    local installer="$SERVER/forge-installer.jar"
    curl -fsSL -o "$installer" "$INSTALLER_URL" || fail "Couldn't download the Forge installer from $INSTALLER_URL"
    (cd "$SERVER" && "$JAVA" -jar forge-installer.jar --installServer > forge-installer.log 2>&1) \
        || fail "Forge install failed. See $SERVER/forge-installer.log"
    rm -f "$installer" "$SERVER/forge-installer.log" "$SERVER/forge-installer.jar.log"
    echo "$FORGE_FULL" > "$SERVER/.forge-version"
}

sync_mods() {
    local mods="$SERVER/mods" side jar name
    declare -A wanted=()
    for side in shared server; do
        for jar in "$REPO/mods/$side"/*.jar; do
            [ -e "$jar" ] || continue
            name="$(basename "$jar")"
            [ -z "${wanted[$name]:-}" ] || fail "$name is in both mods/shared and mods/server. Keep one."
            wanted[$name]="$jar"
        done
    done

    mkdir -p "$mods"
    local added=0 updated=0 removed=0 existing

    # The top level of mods mirrors the repo exactly. Subfolders like mods/1.7.10 belong
    # to CodeChickenCore's dependency loader and are left alone.
    for existing in "$mods"/*; do
        [ -f "$existing" ] || continue
        name="$(basename "$existing")"
        if [ -z "${wanted[$name]:-}" ]; then
            rm -f "$existing"
            printf '\033[33m  - %s\033[0m\n' "$name"
            removed=$((removed + 1))
        fi
    done
    while IFS= read -r name; do
        if [ ! -f "$mods/$name" ]; then
            cp "${wanted[$name]}" "$mods/$name"
            printf '\033[32m  + %s\033[0m\n' "$name"
            added=$((added + 1))
        elif ! cmp -s "${wanted[$name]}" "$mods/$name"; then
            cp "${wanted[$name]}" "$mods/$name"
            printf '\033[36m  ~ %s\033[0m\n' "$name"
            updated=$((updated + 1))
        fi
    done < <(printf '%s\n' "${!wanted[@]}" | sort)

    echo "Mods: ${#wanted[@]} total, $added added, $updated updated, $removed removed"
}

sync_plugins() {
    # Foundation loads plugins from the server's plugins/, not mods/, so it can reload one while the server runs.
    # Its top-level jars mirror mods/plugin exactly; folders (plugins' own data) and other files are left alone.
    local plugins="$SERVER/plugins" jar name existing
    declare -A wanted=()
    for jar in "$REPO/mods/plugin"/*.jar; do
        [ -e "$jar" ] || continue
        wanted[$(basename "$jar")]="$jar"
    done
    mkdir -p "$plugins"
    local added=0 updated=0 removed=0
    for existing in "$plugins"/*.jar; do
        [ -f "$existing" ] || continue
        name="$(basename "$existing")"
        if [ -z "${wanted[$name]:-}" ]; then
            rm -f "$existing"
            printf '\033[33m  - %s\033[0m\n' "$name"
            removed=$((removed + 1))
        fi
    done
    for name in "${!wanted[@]}"; do
        if [ ! -f "$plugins/$name" ]; then
            cp "${wanted[$name]}" "$plugins/$name"
            printf '\033[32m  + %s\033[0m\n' "$name"
            added=$((added + 1))
        elif ! cmp -s "${wanted[$name]}" "$plugins/$name"; then
            cp "${wanted[$name]}" "$plugins/$name"
            printf '\033[36m  ~ %s\033[0m\n' "$name"
            updated=$((updated + 1))
        fi
    done
    echo "Plugins: ${#wanted[@]} total, $added added, $updated updated, $removed removed"
}

sync_game() {
    # game/ holds the server's settings: mod configs and MineTweaker scripts. Each file in it replaces the
    # server's copy on every start; files it doesn't have, such as ones mods write themselves, are left alone.
    # NEI is client only, and one mods.nei call the server can't resolve makes MineTweaker skip the whole
    # script, so scripts reach the server without those lines.
    # Comparing file by file forked thousands of processes (18s on the dev box, worse on Windows), so the server's
    # copy is built in a staging folder and one md5sum pass names the files that differ.
    local file count=0 stage sums
    stage="$(mktemp -d)"
    sums="$(mktemp)"
    cp -R "$REPO/game/." "$stage/"
    # The server crashes on an entity or tile entity that errors instead of deleting it: a deleted machine, chest or
    # NPC is a player's work gone with one log line, while a crash report names the culprit. Clients keep removing
    # theirs, since a client's copy is only a picture of the server's.
    sed -i -E 's/^([[:space:]]*B:removeErroring(Entities|TileEntities))=true/\1=false/' "$stage/config/forge.cfg"
    while IFS= read -r -d '' file; do
        grep -v '^[[:space:]]*mods\.nei\.' "$REPO/game/$file" > "$stage/$file" || true
    done < <(cd "$REPO/game" && find . -type f -name '*.zs' -printf '%P\0')
    (cd "$stage" && find . -type f -print0 | xargs -0 md5sum) > "$sums"
    # A file the server lacks or holds differently fails the check; the rest pass silently.
    while IFS= read -r file; do
        file="${file#./}"
        mkdir -p "$SERVER/$(dirname "$file")"
        cp "$stage/$file" "$SERVER/$file"
        printf '\033[36m  ~ %s\033[0m\n' "$file"
        count=$((count + 1))
    done < <(cd "$SERVER" && md5sum -c --quiet "$sums" 2>/dev/null | sed -n 's/: FAILED.*$//p')
    rm -rf "$stage" "$sums"
    # A file the pack used to ship and has since deleted goes too, or a removed mod's script keeps running
    # against items that no longer exist. Files the pack never shipped are left alone.
    local removed=0
    while IFS= read -r file; do
        file="${file#game/}"
        [ -n "$file" ] && [ ! -e "$REPO/game/$file" ] && [ -f "$SERVER/$file" ] || continue
        # Moved to settings/, which now owns only some of its lines.
        [ ! -e "$REPO/settings/always/$file" ] && [ ! -e "$REPO/settings/once/$file" ] || continue
        rm -f "$SERVER/$file"
        printf '\033[31m  - %s\033[0m\n' "$file"
        removed=$((removed + 1))
    done < <(git -C "$REPO" -c core.quotePath=false log --format= --name-only --no-renames --diff-filter=D HEAD -- game | sort -u)
    echo "Settings: $count updated, $removed removed from game/"
}

sync_settings() {
    # settings/always and settings/once hold only the pack's lines in files the server also owns; the rest of each
    # file is left alone. always lines are put back on every start, once lines only the first time the pack ships
    # them (remembered in .ftam-settings-once). scripts/merge-settings.awk says how lines are matched; play.ps1 does
    # the same on players' PCs.
    local rel sep always once state="$SERVER/.ftam-settings-once" new tmp count=0
    touch "$state"
    while IFS= read -r rel; do
        sep='='
        case "$rel" in *.txt) sep=':' ;; esac
        always="$REPO/settings/always/$rel"; [ -f "$always" ] || always=/dev/null
        once="$REPO/settings/once/$rel"; [ -f "$once" ] || once=/dev/null
        new="$(mktemp)"; tmp="$(mktemp)"
        local target="$SERVER/$rel"
        [ -f "$target" ] || target=/dev/null
        awk -v SEP="$sep" -v FILE="$rel" -v NEWSTATE="$new" -f "$REPO/scripts/merge-settings.awk" \
            part=state "$state" part=once "$once" part=always "$always" part=target "$target" > "$tmp" \
            || fail "Couldn't merge the pack's lines into $rel"
        if [ "$target" = /dev/null ] || ! cmp -s "$tmp" "$target"; then
            mkdir -p "$SERVER/$(dirname "$rel")"
            cp "$tmp" "$SERVER/$rel"
            printf '\033[36m  ~ %s\033[0m\n' "$rel"
            count=$((count + 1))
        fi
        # Recorded only once the file is written, so a failed write tries again next start.
        cat "$new" >> "$state"
        rm -f "$new" "$tmp"
    done < <(cd "$REPO/settings" 2>/dev/null && find always once -type f 2>/dev/null | sed 's#^[^/]*/##' | sort -u)
    echo "Pack lines: $count files updated"
}

sync_bans() {
    # Item Blacklist enforces exactly the items scripts/banned-*.zs take recipes from. The forge-1.7.10-mods release
    # writes those from House Rules' list, so it stays the one ban list.
    # <mod:item> without a meta bans every variant, which covers damaged tools and armor. Item Blacklist stops
    # the server over a name it doesn't know, so a typo there fails loudly on start instead of banning nothing.
    local entries
    entries="$(sed -n 's/^recipes\.remove(<\([^>]*\)>);.*/\1/p' "$REPO"/game/scripts/banned-*.zs 2>/dev/null | awk -F: '
        !seen[$0]++ { printf "%s    {\"item\": \"%s:%s\", \"damage\": \"%s\"}", (n++ ? ",\n" : ""), $1, $2, (NF > 2 ? $3 : "*") }')"
    [ -n "$entries" ] || fail "game/scripts/banned-*.zs ban nothing, so Item Blacklist would let everything through."
    mkdir -p "$SERVER/config"
    printf '{\n  "__GLOBAL__": [\n%s\n  ]\n}\n' "$entries" > "$SERVER/config/ItemBlacklist.json"
    echo "Bans: $(grep -c '"item"' "$SERVER/config/ItemBlacklist.json") items from banned-*.zs"
}

# live-configs.txt names the release whose server-only configs this server runs, and that set's sha256. The live
# server's configs (market, crates, admin...) aren't in this public repo: forge-1.7.10-mods' ./release prod stages them
# on the server through LiveMcp, signed, in plugins/LiveMcp/staged/<release>/, laid out as the server folder.
# Prints the set's folder when this server takes configs from the pack and has that set; nothing for a server that
# doesn't take them (no LiveMcp, or nothing named). Fails when it takes them and the set is missing or different.
live_configs_set() {
    [ -f "$REPO/live-configs.txt" ] && [ -d "$SERVER/plugins/LiveMcp" ] || return 0
    local tag sum dir
    read -r tag sum < "$REPO/live-configs.txt"
    dir="$SERVER/plugins/LiveMcp/staged/$tag"
    [ -f "$dir/.sha256" ] && [ "$(tr -d '[:space:]' < "$dir/.sha256")" = "$sum" ] || return 1
    echo "$dir"
}

sync_live_configs() {
    # Each file of the set replaces the server's copy on every start: the forge repo is where they're edited.
    local dir="$1" file count=0
    [ -n "$dir" ] || return 0
    while IFS= read -r -d '' file; do
        [ "$file" = .sha256 ] && continue
        cmp -s "$dir/$file" "$SERVER/$file" && continue
        mkdir -p "$SERVER/$(dirname "$file")"
        cp "$dir/$file" "$SERVER/$file"
        printf '\033[36m  ~ %s\033[0m\n' "$file"
        count=$((count + 1))
    done < <(cd "$dir" && find . -type f -printf '%P\0')
    echo "Server configs: $count updated from $(basename "$dir")"
}

mkdir -p "$SERVER"
JAVA="$(find_java8)"

# A pull that changed this script reruns it, so the new version does this run's work.
if [ -z "${FTAM_PULLED:-}" ]; then
    before="$(git -C "$REPO" hash-object "${BASH_SOURCE[0]}")"
    timed pull update_repo
    [ "$(git -C "$REPO" hash-object "${BASH_SOURCE[0]}")" = "$before" ] \
        || FTAM_PULLED=1 FTAM_START_MS="$START_MS" FTAM_STEPS="$STEPS" exec bash "${BASH_SOURCE[0]}" "$@"
fi
timed forge install_forge

# A hot fix (LiveMcp's hotfix tool) holds this server's own mods, plugins, configs and scripts on the release it was
# made on: pack-hotfix names that release, and starts of it skip the sync, so what was changed live survives. A start
# of any other release removes the mark and syncs as usual, so the next release, which carries the fix, takes over.
HOTFIX="$SERVER/pack-hotfix"
RELEASE="$(git -C "$REPO" config --get ftam.release || true)"
HELD="$(head -n 1 "$HOTFIX" 2>/dev/null | tr -d '\r[:space:]' || true)"
if [ -n "$HELD" ] && [ "$HELD" != "$RELEASE" ]; then
    rm -f "$HOTFIX"
    say "The hot fix held on $HELD ends: ${RELEASE:-this pack} replaces it."
    HELD=""
fi
# Configs and jars change together: new jars with the last release's configs could break a plugin, so a server that
# takes its configs from the pack but lacks this release's set keeps everything as it is, as a hot fix would.
CONFIGS=""
if [ -n "$HELD" ]; then
    say "Hot fixed on $HELD: mods, plugins, configs and scripts stay as this server has them (pack-hotfix)."
    STEPS+="${STEPS:+, }sync skipped (hot fix)"
elif ! CONFIGS="$(live_configs_set)"; then
    printf '\033[31m%s\033[0m\n' "The configs live-configs.txt names aren't staged on this server, so mods, plugins, configs and scripts stay as they are. Rerun ./release prod in forge-1.7.10-mods." >&2
    STEPS+="${STEPS:+, }sync skipped (configs not staged)"
else
    timed mods sync_mods
    timed plugins sync_plugins
    timed settings sync_game
    timed pack-lines sync_settings
    timed bans sync_bans
    timed configs sync_live_configs "$CONFIGS"
fi

# Running this script is agreeing to the Minecraft EULA: https://aka.ms/MinecraftEULA
[ -f "$SERVER/eula.txt" ] || echo 'eula=true' > "$SERVER/eula.txt"

say "Ready in $(seconds $(($(now_ms) - START_MS)))s ($STEPS). Starting server with $JAVA ($MEMORY)..."
cd "$SERVER"
# fml.queryResult=confirm answers Forge's startup questions, such as "the world has blocks from a mod that's gone,
# continue?", with yes. Otherwise a restart with no one at the console waits forever for /fml confirm.
# The heap starts at its full size: loading 130k classes would otherwise make G1 grow it again and again.
# sentry.pack is this checkout: Sentry lets players have only the jars in its mods/client and mods/shared. Java on
# Windows can't read Git Bash's /c/... paths, so it gets the Windows one there.
PACK_DIR="$REPO"
if command -v cygpath > /dev/null; then PACK_DIR="$(cygpath -w "$REPO")"; fi
exec "$JAVA" "-Xms$MEMORY" "-Xmx$MEMORY" -XX:+UseG1GC -XX:+UnlockExperimentalVMOptions -XX:MaxGCPauseMillis=100 \
    -XX:+DisableExplicitGC -Dfml.queryResult=confirm "-Dsentry.pack=$PACK_DIR" -jar "$FORGE_JAR" nogui
