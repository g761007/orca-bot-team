#!/usr/bin/env bash
# Tests for scripts/team-setup.sh and scripts/deploy.sh.
#
# Every case runs against a copy of the repo in a temporary directory, with a
# fake HOME holding a fake ~/.orca/bots tree and a stub `orca` on PATH that
# prints a canned `orca bot list --json`. The real ~/.orca is never read or
# written. Needs jq and sqlite3.
#
# Usage: scripts/tests/team-setup.test.sh
#        TEST_BASH=/bin/bash scripts/tests/team-setup.test.sh   # run the scripts with another bash

set -uo pipefail

SRC_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd -P)"
TEST_BASH="${TEST_BASH:-bash}"
ORIG_PATH="$PATH"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/team-setup-test.XXXXXX")"
WORK="$(CDPATH= cd -- "$WORK" && pwd -P)"
trap 'rm -rf "$WORK"' EXIT

passed=0 failed=0 current=""

ok() { passed=$((passed + 1)); }
not_ok() { failed=$((failed + 1)); echo "FAIL [$current] $*"; }
check() { if eval "$1"; then ok; else not_ok "$2"; fi; }
contains() { case "$1" in *"$2"*) return 0 ;; *) return 1 ;; esac; }
count_of() { printf '%s\n' "$1" | grep -c -- "$2" || true; }

# Every bot in the shipped manifest: Name folder.
TEAM="Nexus nexus
Nova nova
Atlas atlas
Muse muse
Scout scout
Builder builder
Critic critic
Sentinel sentinel
Librarian librarian
Watchdog watchdog"

new_case() {
  current="$1"
  CASE="$WORK/$1"
  mkdir -p "$CASE/repo" "$CASE/bin" "$CASE/home/.orca/bots"
  cp -R "$SRC_ROOT/bots" "$SRC_ROOT/scripts" "$CASE/repo/"
  rm -f "$CASE/repo/bots/team-manifest.local.tsv"
  REPO="$CASE/repo"
  export HOME="$CASE/home"
  BOTS="$HOME/.orca/bots"
  export FAKE_BOTS="$CASE/bots.tsv" ORCA_LOG="$CASE/orca.log"
  : > "$FAKE_BOTS"; : > "$ORCA_LOG"
  unset ORCA_PROFILE_DB
  cat > "$CASE/bin/orca" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$ORCA_LOG"
case "$*" in
  "--version") echo "1.4.312" ;;
  "bot list --json")
    jq -Rn '{id: "stub", ok: true, result: {bots: [inputs | select(length > 0) | split("\t")
      | {id: .[1], name: .[0], agent: .[2], paused: false, linked: [], specialty: "", chats: {count: 1, home: true}}]}}' \
      < "$FAKE_BOTS" ;;
  *) echo "stub orca: unexpected command: $*" >&2; exit 64 ;;
esac
EOF
  chmod +x "$CASE/bin/orca"
  export PATH="$CASE/bin:$ORIG_PATH"
  case "$HOME" in "$WORK"/*) ;; *) echo "Refusing to run: HOME is not under $WORK" >&2; exit 1 ;; esac
}

purpose() { awk '!t && /^# / { t = 1; next } t && NF && !/^#/ { print; exit }' "$REPO/bots/$1/SOUL.md"; }

# Add a bot to the stub's list and create the folder Orca makes for a card-created
# bot (Slice 0, U4): "# <Name>", blank line, purpose, "## How I work", "## Never".
# Args: Name folder [agent] [purpose]
make_bot() {
  local name="$1" folder="$2" agent="${3:-claude}" text="${4:-}" n
  [ -n "$text" ] || text="$(purpose "$folder")"
  n="$(($(wc -l < "$FAKE_BOTS") + 1))"
  printf '%s\t00000000-0000-4000-8000-%012d\t%s\n' "$name" "$n" "$agent" >> "$FAKE_BOTS"
  mkdir -p "$BOTS/$folder/memory" "$BOTS/$folder/skills"
  printf '# %s\n\n%s\n\n## How I work\n\n- Watches: things\n\n## Never\n\n- Change anything until my owner says I can.\n' \
    "$name" "$text" > "$BOTS/$folder/SOUL.md"
  printf '# Memory\n\nOrca default memory for a new bot.\n' > "$BOTS/$folder/MEMORY.md"
}

make_team() { local name folder; while read -r name folder; do make_bot "$name" "$folder"; done <<EOF
$TEAM
EOF
}

tree_sum() { (cd "$HOME" && find . -print | LC_ALL=C sort && find . -type f -exec shasum {} + | LC_ALL=C sort) | shasum; }

run() { out="$("$TEST_BASH" "$REPO/scripts/team-setup.sh" "$@" 2>&1)"; rc=$?; }
run_answering() { local a="$1"; shift; out="$("$TEST_BASH" "$REPO/scripts/team-setup.sh" "$@" 2>&1 < <(yes "$a"))"; rc=$?; }

only_read_commands() { ! grep -v -x -e 'bot list --json' -e '--version' "$ORCA_LOG" | grep -q .; }

profile_db() {
  local db="$HOME/Library/Application Support/orca/profiles/local-default/profile-state.db"
  mkdir -p "$(dirname "$db")"
  rm -f "$db"
  sqlite3 "$db" "$1"
}

# Write Orca 1.4.312's bots record (Slice 0, U8) with the given JSON array.
bots_record() {
  local json="$1"
  profile_db "CREATE TABLE profile_state_documents (domain TEXT PRIMARY KEY, payload TEXT);
    INSERT INTO profile_state_documents VALUES ('botsPermissionDefaultMigrated', 'true');
    INSERT INTO profile_state_documents VALUES ('bots', '$json');"
}

id_of() { awk -F'\t' -v n="$1" '$1 == n { print $2 }' "$FAKE_BOTS"; }

# ------------------------------------------------------------------ cases

new_case only-nexus
make_bot Nexus nexus
before="$(tree_sum)"
run --check
check '[ "$rc" -eq 1 ]' "--check exits 1 while bots are missing (got $rc)"
check 'contains "$out" "Nova       Missing"' "Nova reported Missing"
check 'contains "$out" "Nexus      Created"' "Nexus reported Created"
check 'contains "$out" "waiting for another team bot"' "memory waits for a reference bot"
check '[ "$(tree_sum)" = "$before" ]' "--check wrote nothing"
run --commands
check '[ "$rc" -eq 0 ]' "--commands exits 0"
check '[ "$(count_of "$out" "^orca bot create --offer")" -eq 9 ]' "nine cards, none for Nexus"
check '! contains "$out" "--name '"'"'Nexus'"'"'"' "no card for an existing bot"
check '[ "$(count_of "$out" "--agent '"'"'claude'"'"'")" -eq 9 ]' "every card passes --agent explicitly"
check 'contains "$out" "--name '"'"'Nova'"'"' --purpose '"'"'$(purpose nova)'"'"'"' "card purpose is the SOUL summary line"
check '! contains "$out" "--model"' "no --model when the manifest leaves it blank"
check '[ "$(count_of "$out" "^orca bot look-around set")" -eq 1 ]' "settings only for existing bots"
check '[ "$(tree_sum)" = "$before" ]' "--commands wrote nothing"
run_answering y
check 'contains "$out" "Installed."' "first run installs the skill"
check 'grep -q "$REPO/scripts/team-setup.sh --commands" "$BOTS/nexus/skills/install-team/SKILL.md"' "skill has the repo path filled in"
check '! grep -q "{{REPO_ROOT}}" "$BOTS/nexus/skills/install-team/SKILL.md"' "no template marker left in the skill"
check 'cmp -s "$REPO/bots/nexus/SOUL.md" "$BOTS/nexus/SOUL.md"' "Nexus SOUL deployed"
check '[ ! -e "$BOTS/nexus/memory/team-directory.md" ]' "memory not copied without a reference bot"
check 'only_read_commands' "only orca bot list and orca --version were called"

new_case unrelated-and-mismatch
make_bot Nexus nexus
make_bot Scout scout claude "A personal shopping helper that tracks prices."
make_bot Muse muse codex
run --check
check 'contains "$out" "Scout      Existing-mismatch"' "an unrelated bot with a team name is flagged"
check 'contains "$out" "Muse       Existing-mismatch"' "an agent that differs from the manifest is flagged"
run --commands
check '! contains "$out" "--name '"'"'Scout'"'"'"' "no card for an unrelated bot with a team name"
check 'contains "$out" "# skipped Scout: Existing-mismatch"' "settings skip the unrelated bot"
check '! contains "$out" "--bot '"'"'Muse'"'"'"' "settings skip the mismatched bot"
before_scout="$(shasum "$BOTS/scout/SOUL.md")"
run_answering y
check '[ "$(shasum "$BOTS/scout/SOUL.md")" = "$before_scout" ]' "y does not replace an unrelated bot's SOUL (needs its name)"

new_case first-and-second-run
make_team
before="$(tree_sum)"
run --check
check '[ "$rc" -eq 1 ]' "--check exits 1 before the first run"
check '[ "$(tree_sum)" = "$before" ]' "--check wrote nothing"
run_answering n
check '[ "$(tree_sum)" = "$before" ]' "answering n writes nothing"
run_answering y
check '[ "$(count_of "$out" "Deployed. Previous version")" -eq 10 ]' "first run deploys ten SOUL files"
check 'contains "$out" "Copied the Nexus initial memory."' "first run copies the initial memory"
check 'contains "$out" "   Filled."' "first run fills the team directory"
check '! grep -q "<[a-z]*-bot-id>\|<YYYY-MM-DD>\|<version>" "$BOTS/nexus/memory/team-directory.md"' "no placeholders left"
check 'grep -q "$(id_of Watchdog)" "$BOTS/nexus/memory/team-directory.md"' "directory holds the bot IDs"
check 'grep -q "on Orca 1.4.312" "$BOTS/nexus/memory/team-directory.md"' "directory holds the Orca version"
check '! grep -q "<YYYY-MM-DD>" "$BOTS/nexus/MEMORY.md"' "MEMORY.md date filled"
check '[ "$rc" -eq 0 ]' "status is complete after the first run (got $rc)"
after_first="$(tree_sum)"
run_answering y
check '[ "$(tree_sum)" = "$after_first" ]' "second run writes nothing"
check '[ "$(count_of "$out" "Already up to date.")" -eq 10 ]' "second run: every SOUL up to date"
check '! contains "$out" "[y/N]"' "second run asks nothing"
run --check
check '[ "$rc" -eq 0 ]' "--check exits 0 when complete"
run --commands
check '! contains "$out" "orca bot create"' "complete team: no cards"
check '[ "$(count_of "$out" "^orca bot look-around set --bot .* --off --json$")" -eq 10 ]' "Look around off for all ten"
check 'only_read_commands' "only orca bot list and orca --version were called"

new_case placeholders
make_team
sed -i.x '/Watchdog/d' "$FAKE_BOTS"; rm -f "$FAKE_BOTS.x"; rm -rf "$BOTS/watchdog"
run_answering y
check 'contains "$out" "waiting for every bot"' "directory waits for missing bots"
check 'grep -q "<nova-bot-id>" "$BOTS/nexus/memory/team-directory.md"' "placeholders stay while a bot is missing"
make_bot Watchdog watchdog
printf '\nOwner note kept by Nexus.\n' >> "$BOTS/nexus/memory/team-directory.md"
run_answering y
check 'grep -q "Owner note kept by Nexus." "$BOTS/nexus/memory/team-directory.md"' "fill changes only the placeholders"
check '! grep -q "<nova-bot-id>" "$BOTS/nexus/memory/team-directory.md"' "fill runs once every bot exists"
sed -i.x "s/$(id_of Nova)/edited-by-hand/" "$BOTS/nexus/memory/team-directory.md"; rm -f "$BOTS/nexus/memory/team-directory.md.x"
filled="$(shasum "$BOTS/nexus/memory/team-directory.md")"
run_answering y
check '[ "$(shasum "$BOTS/nexus/memory/team-directory.md")" = "$filled" ]' "a filled directory is never rewritten"
check 'contains "$out" "Nexus team directory: filled"' "filled directory reported"

new_case custom-memory
make_team
printf '# Memory\n\n- 2026-12-01 [decision] Something Nexus learned.\n' > "$BOTS/nexus/MEMORY.md"
mem="$(shasum "$BOTS/nexus/MEMORY.md")"
run_answering y
check '[ "$(shasum "$BOTS/nexus/MEMORY.md")" = "$mem" ]' "non-default Nexus memory is never overwritten"
check '[ ! -e "$BOTS/nexus/memory/team-directory.md" ]' "memory/ not filled when MEMORY.md is not the default"
check 'contains "$out" "left alone"' "says it left the memory alone"
new_case nonempty-memory-dir
make_team
printf 'note\n' > "$BOTS/nexus/memory/notes.md"
run_answering y
check '[ ! -e "$BOTS/nexus/memory/team-directory.md" ]' "memory not copied when memory/ is not empty"

new_case symlinks
make_team
mv "$BOTS/nexus" "$CASE/real-nexus"
ln -s "$CASE/real-nexus" "$BOTS/nexus"
mv "$BOTS/critic" "$CASE/real-critic"
ln -s "$CASE/real-critic" "$BOTS/critic"
nexus_before="$(cd "$CASE/real-nexus" && find . -type f -exec shasum {} + | sort)"
critic_before="$(shasum "$CASE/real-critic/SOUL.md")"
run_answering y
check '[ "$(cd "$CASE/real-nexus" && find . -type f -exec shasum {} + | sort)" = "$nexus_before" ]' "symlinked Nexus folder untouched"
check '[ "$(shasum "$CASE/real-critic/SOUL.md")" = "$critic_before" ]' "symlinked specialist folder untouched"
check 'contains "$out" "install-team skill: symlink (skipped)"' "skill install skipped for a symlink"
check 'contains "$out" "initial memory: symlink (skipped)"' "memory skipped for a symlink"

new_case skill-update
make_bot Nexus nexus
run_answering y
printf 'old line\n' >> "$BOTS/nexus/skills/install-team/SKILL.md"
run --check
check 'contains "$out" "install-team skill: to update"' "changed skill detected"
run_answering y
check 'ls "$BOTS/nexus/skills/install-team/" | grep -q "^SKILL.md.bak-"' "skill update keeps a backup"
check '! grep -q "^old line" "$BOTS/nexus/skills/install-team/SKILL.md"' "skill updated"

new_case local-manifest
make_bot Nexus nexus
sed -e 's/^Muse	muse	claude	-	-	off$/Muse	muse	codex	gpt-5	high	off/' \
  -e 's/^Nexus	nexus	claude	-	-	off$/Nexus	nexus	claude	opus	-	off/' \
  "$REPO/bots/team-manifest.tsv" > "$REPO/bots/team-manifest.local.tsv"
run --commands
check 'contains "$out" "--name '"'"'Muse'"'"' --purpose '"'"'$(purpose muse)'"'"' --agent '"'"'codex'"'"' --model '"'"'gpt-5'"'"' --effort '"'"'high'"'"' --json"' "local manifest drives the card"
check 'contains "$out" "orca bot set --bot '"'"'Nexus'"'"' --model '"'"'opus'"'"' --json"' "bot set only for rows with a model or effort"
run --check
check 'contains "$out" "Manifest: bots/team-manifest.local.tsv"' "status names the local manifest"
out="$("$TEST_BASH" "$REPO/scripts/deploy.sh" --help)"
check 'contains "$out" "team-manifest.local.tsv"' "deploy.sh reads the local manifest"
printf 'Broken\trow\n' >> "$REPO/bots/team-manifest.local.tsv"
run --check
check '[ "$rc" -eq 2 ] && contains "$out" "expected 6 tab-separated fields"' "malformed manifest is rejected"

new_case deploy-manifest
make_team
out="$("$TEST_BASH" "$REPO/scripts/deploy.sh" --dry-run --all 2>&1)"
check '[ "$(count_of "$out" "^== ")" -eq 10 ]' "deploy.sh --all covers the ten manifest bots"
out="$("$TEST_BASH" "$REPO/scripts/deploy.sh" --dry-run unknownbot 2>&1)"
check 'contains "$out" "Unknown bot: unknownbot"' "deploy.sh rejects a bot outside the manifest"

# Permission check (Slice 0, U8): Orca 1.4.312 schema, simulated.
new_case permission
make_team
run_answering y
run --check
check 'contains "$out" "Permission check (read-only, undocumented schema, extra evidence only): UNKNOWN (profile database not found"' "no database: UNKNOWN"
check '[ "$rc" -eq 0 ]' "UNKNOWN does not fail --check by itself"

all_auto="[$(while read -r name folder; do printf '{"id":"%s","name":"%s","permissionMode":"auto","lookAround":{"on":false},"tidyUp":{"on":true,"every":"weekly"}},' "$(id_of "$name")" "$name"; done <<EOF
$TEAM
EOF
)"
all_auto="${all_auto%,}]"
bots_record "$all_auto"
before="$(tree_sum)"
run --check
check 'contains "$out" ": PASS (10 bot(s) are auto or ask)"' "all auto: PASS"
check '[ "$rc" -eq 0 ]' "PASS and complete: exit 0"
check '[ "$(tree_sum)" = "$before" ]' "the permission check writes nothing"

bots_record "$(printf '%s' "$all_auto" | jq -c 'map(if .name == "Nova" then .permissionMode = "ask" else . end)')"
run --check
check 'contains "$out" ": PASS"' "ask counts as not Full access"

bots_record "$(printf '%s' "$all_auto" | jq -c --arg c chat-1 'map(if .name == "Builder" then (del(.permissionMode, .lookAround, .tidyUp) | .homePermissionFollowed = {($c): "full-access"}) else . end)')"
run --check
check '[ "$rc" -eq 3 ]' "freshly created bot (no permissionMode): exit 3 (got $rc)"
check 'contains "$out" ": FAIL (not Approve for me or Ask for approval: Builder=no-permissionMode)"' "missing permissionMode is FAIL"
check 'contains "$out" "Do not give any team bot work."' "FAIL tells the owner to stop"

bots_record "$(printf '%s' "$all_auto" | jq -c 'map(if .name == "Critic" then .permissionMode = "full-access" else . end)')"
run --check
check '[ "$rc" -eq 3 ] && contains "$out" "Critic=full-access"' "any other value is FAIL"

bots_record "$(printf '%s' "$all_auto" | jq -c --arg c chat-1 'map(if .name == "Atlas" then .homePermissionFollowed = {($c): "full-access"} else . end)')"
run --check
check 'contains "$out" ": UNKNOWN (a Home Chat may still be in Full access: Atlas)"' "auto bot whose first Home Chat followed Full access: UNKNOWN, never PASS"
check 'contains "$out" "start a new Home Chat for each"' "tells the owner to replace the Home Chat"
check '[ "$rc" -eq 0 ]' "UNKNOWN does not fail --check by itself (got $rc)"
bots_record "$(printf '%s' "$all_auto" | jq -c --arg c chat-2 'map(if .name == "Atlas" then .homePermissionFollowed = {($c): "auto"} else . end)')"
run --check
check 'contains "$out" ": PASS"' "a Home Chat that followed auto is fine"

bots_record "$(printf '%s' "$all_auto" | jq -c 'map(select(.name != "Scout"))')"
run --check
check 'contains "$out" ": UNKNOWN (no record for: Scout)"' "a bot without a record is UNKNOWN"

profile_db "CREATE TABLE bots (id TEXT, name TEXT, permissionMode TEXT); INSERT INTO bots VALUES ('x', 'Nova', 'auto');"
run --check
check 'contains "$out" ": UNKNOWN (query failed; the undocumented schema may have changed)"' "old schema: UNKNOWN, never PASS"

profile_db "CREATE TABLE profile_state_documents (domain TEXT PRIMARY KEY, payload TEXT);"
run --check
check 'contains "$out" ": UNKNOWN (no single bots record found"' "missing bots row: UNKNOWN"

export ORCA_PROFILE_DB="$CASE/elsewhere.db"
bots_record "$all_auto"
mv "$HOME/Library/Application Support/orca/profiles/local-default/profile-state.db" "$ORCA_PROFILE_DB"
run --check
check 'contains "$out" ": PASS"' "ORCA_PROFILE_DB points at another database"
check 'only_read_commands' "only orca bot list and orca --version were called"

echo
echo "Passed: $passed  Failed: $failed"
[ "$failed" -eq 0 ]
