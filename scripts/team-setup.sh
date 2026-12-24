#!/usr/bin/env bash
# One-command team setup: the file steps and read-only checks.
#
# Run from a terminal, before and after the bots exist (docs/setup-runbook.en.md,
# "Quick setup with Nexus"). Without options it:
#   1. deploys bots/<folder>/SOUL.md through scripts/deploy.sh (same diff and prompt),
#   2. installs Nexus's install-team and create-bot skills (diff, prompt, backup each),
#   3. copies Nexus's initial memory while Nexus's memory is still Orca's default,
#   4. fills the <...> placeholders of Nexus's team directory once every bot exists,
# and then prints the same status as --check.
#
# It never writes Orca's databases, bot.json or settings. The only orca commands
# it runs are `orca bot list --json` and `orca --version`. The optional permission
# check reads Orca's profile database with `sqlite3 -readonly`; its schema is not
# documented, so any failure is reported as UNKNOWN, never as a pass.
#
# Usage: scripts/team-setup.sh [--check | --commands]

set -euo pipefail

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)"
BOTS_DIR="$HOME/.orca/bots"
SKILLS="install-team create-bot"
MEMORY_SRC="$REPO_ROOT/bots/nexus/initial-memory"
. "$REPO_ROOT/scripts/soul-lib.sh"

usage() {
  cat <<EOF
Usage: scripts/team-setup.sh [--check | --commands]

  (no option)  Deploy SOUL files (scripts/deploy.sh), install Nexus's skills
               ($SKILLS), copy Nexus's initial memory and fill its team directory.
               Every write shows a diff and waits for y. Then print the status.
  --check      Print the status of every bot and of Nexus's files; write nothing.
               Exit 0: complete. 1: something is missing or out of date.
               3: the optional permission check found a bot in Full access.
  --commands   Print the orca commands Nexus's install-team skill runs: a card for
               each missing bot, then the settings for bots that exist. Write nothing.
  -h, --help   Show this help

The bot list comes from bots/team-manifest.local.tsv if it exists, otherwise
bots/team-manifest.tsv. Set ORCA_PROFILE_DB to the path of Orca's
profile-state.db if the permission check cannot find it.
EOF
}

die() { echo "Error: $*" >&2; exit 2; }
# A temporary file being written, removed on exit if it was not moved into place.
tmp=""
trap 'if [ -n "$tmp" ]; then rm -f "$tmp"; fi' EXIT
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

mode="setup"
for arg in "$@"; do
  case "$arg" in
    --check) mode="check" ;;
    --commands) mode="commands" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

# The repo path is written into Nexus's skills inside double-quoted shell and
# AppleScript strings, so refuse characters that would break out of them.
case "$REPO_ROOT" in
  *[\"\'\`\$\\]*|*"
"*) die "the repository path contains a quote, backtick, \$, backslash or newline: $REPO_ROOT. Move the clone to a plain path." ;;
esac

command -v jq >/dev/null 2>&1 || die "jq is required (macOS 15 and later include it; otherwise: brew install jq)."
command -v orca >/dev/null 2>&1 || die "orca CLI not found on PATH."

# ---------------------------------------------------------------- manifest

if [ -f "$REPO_ROOT/bots/team-manifest.local.tsv" ]; then
  MANIFEST="$REPO_ROOT/bots/team-manifest.local.tsv"
else
  MANIFEST="$REPO_ROOT/bots/team-manifest.tsv"
fi
[ -f "$MANIFEST" ] || die "$MANIFEST not found. Run this script from a complete copy of the repo."
[ -s "$REPO_ROOT/bots/shared-operating-rules.md" ] || die "bots/shared-operating-rules.md not found. Run this script from a complete copy of the repo."

# Validate the manifest and print its rows as
# name<TAB>folder<TAB>agent<TAB>model<TAB>effort<TAB>look_around, with empty
# model/effort turned into "-" so `read` does not merge empty fields.
rows="$(awk -F'\t' -v file="$MANIFEST" '
  function fail(msg) { printf "Error: %s line %d: %s\n", file, NR, msg > "/dev/stderr"; bad = 1; exit 2 }
  /^#/ || !NF { next }
  {
    if (NF != 6) fail("expected 6 tab-separated fields, found " NF ".")
    if ($1 == "") fail("name is empty.")
    if ($2 !~ /^[a-z0-9-]+$/) fail("folder \"" $2 "\" must use only a-z, 0-9 and -.")
    if ($3 == "") fail("agent for " $1 " is empty.")
    if ($6 != "on" && $6 != "off") fail("look_around for " $1 " must be on or off.")
    if (tolower($1) in seen_name) fail($1 " is listed twice.")
    if ($2 in seen_folder) fail("folder " $2 " is listed twice.")
    seen_name[tolower($1)] = 1; seen_folder[$2] = 1
    for (i = 4; i <= 5; i++) if ($i == "") $i = "-"
    print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6
    count++
  }
  END { if (!bad && !count) { printf "Error: %s has no bots.\n", file > "/dev/stderr"; exit 2 } }
' "$MANIFEST")" || exit 2

names=() folders=() agents=() models=() efforts=() looks=()
while IFS=$'\t' read -r name folder agent model effort look; do
  rel="$(soul_dir "$folder")" || exit 2
  [ -f "$REPO_ROOT/$rel/SOUL.md" ] || die "$MANIFEST: $rel/SOUL.md not found."
  if [ "$rel" != "bots/$folder" ] && is_core "$(lower "$name")"; then
    die "$MANIFEST: $name is a core bot, so its text cannot come from $rel."
  fi
  names+=("$name") folders+=("$folder") agents+=("$agent")
  models+=("$model") efforts+=("$effort") looks+=("$look")
done <<EOF
$rows
EOF

# ---------------------------------------------------------------- Orca state

bot_json="$(orca bot list --json)" || die "orca bot list --json failed. Is Orca running with bots enabled?"
# lower-case name<TAB>id<TAB>agent per bot that exists in Orca.
orca_bots="$(printf '%s' "$bot_json" | jq -r '.result.bots[] | [(.name | ascii_downcase), .id, .agent] | @tsv')" \
  || die "Could not read the output of orca bot list --json."

# Sets found_count, found_id and found_agent for a display name (case-insensitive).
lookup() {
  local want line_name line_id line_agent
  want="$(lower "$1")"
  found_count=0 found_id="" found_agent=""
  while IFS=$'\t' read -r line_name line_id line_agent; do
    [ -n "$line_name" ] || continue
    if [ "$line_name" = "$want" ]; then
      found_count=$((found_count + 1))
      found_id="$line_id" found_agent="$line_agent"
    fi
  done <<EOF
$orca_bots
EOF
}

# Print the first "# " heading and the first non-empty, non-heading line after it
# (the same rule as scripts/deploy.sh).
title_and_summary() {
  awk '
    !title && /^# / { title = $0; next }
    title && !summary && NF && !/^#/ { summary = $0 }
    END { print title; print summary }
  ' "$1"
}

purpose_of() { title_and_summary "$REPO_ROOT/$(soul_dir "$1")/SOUL.md" | sed -n 2p | visible; }

# For a bot whose text comes from custom-bots/, print where from; otherwise nothing.
custom_source() {
  local rel
  rel="$(soul_dir "$1")" || return 1
  [ "$rel" != "bots/$1" ] || return 0
  if [ -e "$REPO_ROOT/bots/$1" ]; then echo "$rel, not bots/$1"; else echo "$rel"; fi
}

# SOUL state of a bot folder, matching what scripts/deploy.sh would do.
soul_state() {
  local src dir="$BOTS_DIR/$1"
  src="$REPO_ROOT/$(soul_dir "$1")/SOUL.md"
  if [ -L "$dir" ]; then echo "symlink (skipped)"
  elif [ ! -d "$dir" ]; then echo "no folder"
  elif [ -L "$dir/SOUL.md" ]; then echo "symlink (skipped)"
  elif [ ! -f "$dir/SOUL.md" ]; then echo "not written yet"
  elif ! grep -q '^## Never' "$dir/SOUL.md"; then echo "unfinished (no ## Never)"
  elif cmp -s "$src" "$dir/SOUL.md"; then echo "up to date"
  else echo "to deploy"
  fi
}

# Bot status: Missing, Created, Duplicate or Existing-mismatch (agent differs from
# the manifest, or its SOUL.md title or purpose differs from the repo's: it may be
# an unrelated bot that happens to use a team name).
compute_status() {
  local i="$1" dest
  lookup "${names[$i]}"
  if [ "$found_count" -eq 0 ]; then echo "Missing"; return; fi
  if [ "$found_count" -gt 1 ]; then echo "Duplicate"; return; fi
  if [ "$found_agent" != "${agents[$i]}" ]; then echo "Existing-mismatch"; return; fi
  dest="$BOTS_DIR/${folders[$i]}/SOUL.md"
  if [ -f "$dest" ] && [ ! -L "$dest" ] && grep -q '^## Never' "$dest" &&
    [ "$(title_and_summary "$dest")" != "$(title_and_summary "$REPO_ROOT/$(soul_dir "${folders[$i]}")/SOUL.md")" ]; then
    echo "Existing-mismatch"; return
  fi
  echo "Created"
}

# Statuses are computed once, and again after the SOUL deploy.
statuses=()
refresh_statuses() {
  local i
  for i in "${!names[@]}"; do statuses[$i]="$(compute_status "$i")"; done
}
bot_status() { echo "${statuses[$1]}"; }

all_created() {
  local i
  for i in "${!names[@]}"; do
    [ "${statuses[$i]}" = "Created" ] || return 1
  done
}

# ---------------------------------------------------------------- Nexus files

NEXUS_DIR="$BOTS_DIR/nexus"
DIRECTORY="$NEXUS_DIR/memory/team-directory.md"

# Skill $1 with {{REPO_ROOT}} replaced by this repo's path (no regex, so any path works)
# and the line {{SHARED_OPERATING_RULES}} by the shared rules.
render_skill() {
  REPO="$REPO_ROOT" awk '
  $0 == "{{SHARED_OPERATING_RULES}}" {
    while ((getline line < (ENVIRON["REPO"] "/bots/shared-operating-rules.md")) > 0) print line
    next
  }
  {
    out = ""; line = $0
    while ((i = index(line, "{{REPO_ROOT}}")) > 0) {
      out = out substr(line, 1, i - 1) ENVIRON["REPO"]; line = substr(line, i + 13)
    }
    print out line
  }' "$REPO_ROOT/bots/nexus/skills/$1/SKILL.md"
}

skill_state() {
  local p dest="$NEXUS_DIR/skills/$1/SKILL.md"
  for p in "$NEXUS_DIR" "$NEXUS_DIR/skills" "$NEXUS_DIR/skills/$1" "$dest"; do
    if [ -L "$p" ]; then echo "symlink (skipped)"; return; fi
  done
  if [ ! -d "$NEXUS_DIR" ]; then echo "waiting for Nexus"
  elif [ ! -f "$dest" ]; then echo "not installed"
  elif render_skill "$1" | cmp -s - "$dest"; then echo "up to date"
  else echo "to update"
  fi
}

# A team bot folder (other than nexus) whose MEMORY.md equals Nexus's: Orca's
# default for a new bot, the same guard as the manual runbook snippet.
memory_reference() {
  local f
  for f in "${folders[@]}"; do
    [ "$f" != "nexus" ] || continue
    [ ! -L "$BOTS_DIR/$f" ] && [ -f "$BOTS_DIR/$f/MEMORY.md" ] || continue
    if cmp -s "$NEXUS_DIR/MEMORY.md" "$BOTS_DIR/$f/MEMORY.md"; then echo "$f"; return; fi
  done
}

has_other_team_bot() {
  local f
  for f in "${folders[@]}"; do
    [ "$f" != "nexus" ] || continue
    if [ -f "$BOTS_DIR/$f/MEMORY.md" ]; then return 0; fi
  done
  return 1
}

memory_state() {
  if [ -L "$NEXUS_DIR" ] || [ -L "$NEXUS_DIR/memory" ] || [ -L "$NEXUS_DIR/MEMORY.md" ]; then
    echo "symlink (skipped)"
  elif [ ! -f "$NEXUS_DIR/MEMORY.md" ]; then echo "waiting for Nexus"
  elif [ -f "$NEXUS_DIR/memory/team-directory.md" ] && [ -f "$NEXUS_DIR/memory/coordination.md" ]; then
    echo "deployed"
  elif [ -d "$NEXUS_DIR/memory" ] && [ -n "$(ls -A "$NEXUS_DIR/memory")" ]; then
    echo "not Orca's default (left alone)"
  elif [ -n "$(memory_reference)" ]; then echo "ready to copy"
  elif has_other_team_bot; then echo "differs from every other team bot's MEMORY.md (left alone)"
  else echo "waiting for another team bot to compare with"
  fi
}

placeholders_left() {
  local f n=0
  grep -q '<YYYY-MM-DD>' "$DIRECTORY" && n=$((n + 1))
  grep -q '<version>' "$DIRECTORY" && n=$((n + 1))
  for f in "${folders[@]}"; do
    grep -q "<$f-bot-id>" "$DIRECTORY" && n=$((n + 1))
  done
  echo "$n"
}

directory_state() {
  if [ "$(memory_state)" != "deployed" ]; then echo "waiting for Nexus's memory"
  elif [ -L "$DIRECTORY" ]; then echo "symlink (skipped)"
  elif [ "$(placeholders_left)" -eq 0 ]; then echo "filled"
  elif all_created; then echo "ready to fill ($(placeholders_left) placeholders)"
  else echo "waiting for every bot ($(placeholders_left) placeholders)"
  fi
}

# ---------------------------------------------------------------- permission check

# Optional, read-only, extra evidence only. Orca's profile database schema is
# undocumented. On Orca 1.4.312 the bots are one JSON array in table
# profile_state_documents, row domain='bots', column payload. A bot whose
# permission was set in its gear has permissionMode "auto" (Approve for me) or
# "ask" (Ask for approval); a freshly created bot has no permissionMode and is in
# Full access. homePermissionFollowed maps Home Chat ids to the permission that
# chat started with; the first Home Chat keeps "full-access" after the gear is
# changed, until a new Home Chat replaces it. The script cannot tell which chat
# is the current one, so any "full-access" there makes the bot UNKNOWN, never a
# pass. Sets perm_result (PASS, FAIL or UNKNOWN), perm_detail and perm_home.
permission_check() {
  local db payload i results mode home bot_ok ok=0 checked=0 bad="" unknown=""
  perm_result="UNKNOWN" perm_detail="" perm_home=""
  if ! command -v sqlite3 >/dev/null 2>&1; then perm_detail="sqlite3 not found"; return; fi
  db="${ORCA_PROFILE_DB:-}"
  if [ -z "$db" ]; then
    local base="$HOME/Library/Application Support/orca/profiles" candidate count=0
    if [ -f "$base/local-default/profile-state.db" ]; then
      db="$base/local-default/profile-state.db"
    else
      for candidate in "$base"/*/profile-state.db; do
        if [ -f "$candidate" ]; then db="$candidate"; count=$((count + 1)); fi
      done
      if [ "$count" -ne 1 ]; then db=""; fi
    fi
  fi
  if [ -z "$db" ] || [ ! -f "$db" ]; then perm_detail="profile database not found; set ORCA_PROFILE_DB"; return; fi
  if ! payload="$(sqlite3 -readonly "$db" "SELECT payload FROM profile_state_documents WHERE domain = 'bots';" 2>/dev/null)"; then
    perm_detail="query failed; the undocumented schema may have changed"; return
  fi
  if ! printf '%s' "$payload" | jq -e -s 'length == 1 and (.[0] | type) == "array"' >/dev/null 2>&1; then
    perm_detail="no single bots record found; the undocumented schema may have changed"; return
  fi
  for i in "${!names[@]}"; do
    lookup "${names[$i]}"
    [ "$found_count" -gt 0 ] || continue
    checked=$((checked + 1))
    # One line per matching record: permissionMode (or "-") and whether a Home
    # Chat followed Full access. A duplicate name is matched by name, so every
    # record with that name is checked; it can make the result FAIL or UNKNOWN,
    # never PASS.
    results="$(printf '%s' "$payload" | jq -r --arg id "$found_id" --arg name "$(lower "${names[$i]}")" --arg dup "$([ "$found_count" -gt 1 ] && echo 1)" '
      [ .[] | select(type == "object" and ((.name // "") | ascii_downcase) == $name) ] as $by_name
      | [ .[] | select(type == "object" and (.id // "") == $id) ] as $by_id
      | (if $dup == "1" or ($by_id | length) == 0 then $by_name else $by_id end)
      | .[]
      | (if has("permissionMode") then (.permissionMode | tostring) else "-" end) + "\t"
        + (if ([ (.homePermissionFollowed // {}) | .[]? | tostring | test("full"; "i") ] | any)
           then "home-full" else "-" end)
    ' 2>/dev/null)" || results=""
    if [ -z "$results" ]; then
      unknown="$unknown ${names[$i]}"
      continue
    fi
    if [ "$found_count" -gt 1 ] || [ "$(printf '%s\n' "$results" | wc -l)" -gt 1 ]; then
      unknown="$unknown ${names[$i]}(duplicate)"
    fi
    bot_ok=1
    while IFS=$'\t' read -r mode home; do
      case "$mode" in
        auto|ask) [ "$home" != "home-full" ] || { perm_home="$perm_home ${names[$i]}"; bot_ok=0; } ;;
        -) bad="$bad ${names[$i]}=no-permissionMode"; bot_ok=0 ;;
        *) bad="$bad ${names[$i]}=$mode"; bot_ok=0 ;;
      esac
    done <<EOF
$results
EOF
    [ "$bot_ok" -eq 0 ] || ok=$((ok + 1))
  done
  if [ -n "$bad" ]; then perm_result="FAIL"; perm_detail="not Approve for me or Ask for approval:$bad"
  elif [ "$checked" -eq 0 ]; then perm_detail="no team bot exists yet"
  elif [ -n "$unknown" ]; then perm_detail="no single record for:$unknown"
  elif [ -n "$perm_home" ]; then perm_detail="a Home Chat may still be in Full access:$perm_home"
  else perm_result="PASS"; perm_detail="$ok bot(s) are auto or ask"
  fi
}

# ---------------------------------------------------------------- status

print_status() {
  local i status soul from incomplete=0
  echo "Manifest: ${MANIFEST#"$REPO_ROOT"/}"
  printf '%-10s %-18s %-22s %s\n' "Bot" "Status" "Agent (Orca/manifest)" "SOUL.md"
  for i in "${!names[@]}"; do
    status="$(bot_status "$i")"
    lookup "${names[$i]}"
    if [ "$found_count" -eq 0 ]; then soul="-"; else soul="$(soul_state "${folders[$i]}")"; fi
    from="$(custom_source "${folders[$i]}")"
    printf '%-10s %-18s %-22s %s\n' "${names[$i]}" "$status" "${found_agent:--}/${agents[$i]}" "$soul${from:+ ($from)}"
    [ "$status" = "Created" ] && [ "$soul" = "up to date" ] || incomplete=1
  done
  echo
  local k s m d
  for k in $SKILLS; do
    s="$(skill_state "$k")"
    printf '%-25s %s\n' "Nexus $k skill:" "$s"
    [ "$s" = "up to date" ] || incomplete=1
  done
  m="$(memory_state)" d="$(directory_state)"
  echo "Nexus initial memory:     $m"
  echo "Nexus team directory:     $d"
  [ "$m" = "deployed" ] && [ "$d" = "filled" ] || incomplete=1
  permission_check
  echo "Permission check (read-only, undocumented schema, extra evidence only): $perm_result${perm_detail:+ ($perm_detail)}"
  if [ -n "$perm_home" ]; then
    echo "First Home Chat may still be in Full access:$perm_home. It keeps the permission it started with until replaced. Give these bots no work there; start a new Home Chat for each (UI), then check its shield icon. Orca may keep old entries, so this can stay UNKNOWN after that; the shield icon decides."
  fi
  if [ "$perm_result" = "FAIL" ]; then
    echo "Do not give any team bot work. Set the bots above to Approve for me or Ask for approval in their gear."
    return 3
  fi
  if [ "$perm_result" = "UNKNOWN" ]; then
    echo "UNKNOWN is not a pass: check each bot's permission in its gear (Agent → Permissions)."
  fi
  return "$incomplete"
}

# ---------------------------------------------------------------- --commands

squote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

print_commands() {
  local i status cmd from
  echo "# Cards: one per bot missing from orca bot list (run from Nexus's chat)."
  for i in "${!names[@]}"; do
    [ "$(bot_status "$i")" = "Missing" ] || continue
    from="$(custom_source "${folders[$i]}")"
    [ -z "$from" ] || echo "# ${names[$i]}: from $from"
    cmd="orca bot create --offer --name $(squote "${names[$i]}") --purpose $(squote "$(purpose_of "${folders[$i]}")") --agent $(squote "${agents[$i]}")"
    [ "${models[$i]}" = "-" ] || cmd="$cmd --model $(squote "${models[$i]}")"
    [ "${efforts[$i]}" = "-" ] || cmd="$cmd --effort $(squote "${efforts[$i]}")"
    echo "$cmd --json"
  done
  echo "# Look around off: as soon as each bot is in orca bot list, no confirmation needed (it only lowers risk)."
  for i in "${!names[@]}"; do
    status="$(bot_status "$i")"
    if [ "$status" != "Created" ]; then
      [ "$status" = "Missing" ] || echo "# skipped ${names[$i]}: $status (change it only if the owner names it)"
      continue
    fi
    echo "orca bot look-around set --bot $(squote "${names[$i]}") --off --json"
  done
  echo "# Model and effort: only after the owner confirms every listed bot is not in Full access."
  for i in "${!names[@]}"; do
    [ "$(bot_status "$i")" = "Created" ] || continue
    [ "${models[$i]}" != "-" ] || [ "${efforts[$i]}" != "-" ] || continue
    cmd="orca bot set --bot $(squote "${names[$i]}")"
    [ "${models[$i]}" = "-" ] || cmd="$cmd --model $(squote "${models[$i]}")"
    [ "${efforts[$i]}" = "-" ] || cmd="$cmd --effort $(squote "${efforts[$i]}")"
    echo "$cmd --json"
  done
  echo "# Look around on: only after the owner's confirmation AND after the owner started a new Home Chat for that bot."
  for i in "${!names[@]}"; do
    [ "$(bot_status "$i")" = "Created" ] && [ "${looks[$i]}" = "on" ] || continue
    echo "orca bot look-around set --bot $(squote "${names[$i]}") --on --json"
  done
}

# ---------------------------------------------------------------- writes

confirm() {
  local answer=""
  printf '   %s [y/N] ' "$1"
  read -r answer || true
  case "$answer" in y|Y|yes|YES) return 0 ;; *) echo "   Not changed."; return 1 ;; esac
}

# Back up $1 (if it exists) and replace it with stdin through a temporary file
# in the same folder, so Orca never reads a half-written file. Refuses symlinks,
# checked again right before writing. Call it with < <(...), not in a pipeline,
# so $tmp stays in this shell for the EXIT trap.
replace_file() {
  local dest="$1" backup n stamp
  if [ -L "$dest" ] || [ -L "$(dirname "$dest")" ]; then
    echo "   Skipped: $dest or its folder is a symlink." >&2
    cat > /dev/null
    return 1
  fi
  tmp="$(mktemp "$(dirname "$dest")/.$(basename "$dest").XXXXXX")"
  if [ -f "$dest" ]; then
    stamp="$(date +%Y%m%d-%H%M%S)"
    backup="$dest.bak-$stamp"
    n=1
    while [ -e "$backup" ] || [ -L "$backup" ]; do
      backup="$dest.bak-$stamp-$n"
      n=$((n + 1))
    done
    cp -p "$dest" "$backup"
    cp -p "$dest" "$tmp"
    echo "   Previous version: $backup"
  else
    chmod 644 "$tmp"
  fi
  cat > "$tmp"
  mv -f "$tmp" "$dest"
  tmp=""
}

install_skill() {
  local state text dest="$NEXUS_DIR/skills/$1/SKILL.md" from=/dev/null
  state="$(skill_state "$1")"
  echo "== Nexus $1 skill: $state"
  case "$state" in "not installed"|"to update") ;; *) return 0 ;; esac
  if [ -f "$dest" ]; then from="$dest"; fi
  text="$(render_skill "$1" && printf x)" || die "could not read bots/nexus/skills/$1/SKILL.md."
  text="${text%x}"
  show_diff "$from" "$dest" "$from" <(printf '%s' "$text") || die "diff failed, so the $1 skill cannot be shown. It was not changed."
  confirm "Write $dest with the content above?" || return 0
  mkdir -p "$(dirname "$dest")"
  replace_file "$dest" < <(printf '%s' "$text") || return 0
  echo "   Installed."
}

copy_memory() {
  local state ref today
  state="$(memory_state)"
  echo "== Nexus initial memory: $state"
  [ "$state" = "ready to copy" ] || return 0
  ref="$(memory_reference)"
  today="$(date +%F)"
  echo "   Nexus's MEMORY.md is still Orca's default (same as bots/$ref)."
  sed "s/<YYYY-MM-DD>/$today/" "$MEMORY_SRC/MEMORY.md" | diff -u "$NEXUS_DIR/MEMORY.md" - || true
  echo "   Also copies into $NEXUS_DIR/memory/: $(cd "$MEMORY_SRC/memory" && echo *.md)"
  confirm "Replace Nexus's MEMORY.md and copy its memory/ files?" || return 0
  # Check again right before writing: nothing on the way may be a symlink.
  if [ -L "$NEXUS_DIR" ] || [ -L "$NEXUS_DIR/memory" ] || [ -L "$NEXUS_DIR/MEMORY.md" ]; then
    echo "   Skipped: a symlink appeared in $NEXUS_DIR; nothing was written." >&2
    return 0
  fi
  mkdir -p "$NEXUS_DIR/memory"
  tmp="$(mktemp "$NEXUS_DIR/.MEMORY.md.XXXXXX")"
  cp -p "$NEXUS_DIR/MEMORY.md" "$tmp"
  if sed "s/<YYYY-MM-DD>/$today/" "$MEMORY_SRC/MEMORY.md" > "$tmp" &&
    cp "$MEMORY_SRC"/memory/*.md "$NEXUS_DIR/memory/" &&
    mv -f "$tmp" "$NEXUS_DIR/MEMORY.md"; then
    tmp=""
    echo "   Copied the Nexus initial memory."
  else
    echo "   Copy failed; MEMORY.md was not changed. Compare $NEXUS_DIR with bots/nexus/initial-memory before retrying." >&2
  fi
}

filled_directory() {
  local i version script
  version="$(orca --version 2>/dev/null | head -n 1 | tr -cd '0-9A-Za-z.+-')"
  script="s/<YYYY-MM-DD>/$(date +%F)/g; s/<version>/${version:-unknown}/g"
  for i in "${!names[@]}"; do
    lookup "${names[$i]}"
    # Bot IDs are UUIDs; anything else is left as a placeholder.
    case "$found_id" in *[!0-9A-Za-z-]*|"") continue ;; esac
    script="$script; s/<${folders[$i]}-bot-id>/$found_id/g"
  done
  sed "$script" "$DIRECTORY"
}

fill_directory() {
  local state
  state="$(directory_state)"
  echo "== Nexus team directory: $state"
  case "$state" in "ready to fill"*) ;; *) return 0 ;; esac
  filled_directory | diff -u "$DIRECTORY" - || true
  confirm "Fill the placeholders in $DIRECTORY as shown?" || return 0
  replace_file "$DIRECTORY" < <(filled_directory) || return 0
  echo "   Filled."
}

# ---------------------------------------------------------------- main

refresh_statuses

case "$mode" in
  check)
    rc=0; print_status || rc=$?
    exit "$rc"
    ;;
  commands)
    print_commands
    exit 0
    ;;
esac

echo "# SOUL files (scripts/deploy.sh)"
"$REPO_ROOT/scripts/deploy.sh" --all
refresh_statuses
echo
echo "# Nexus files"
for skill in $SKILLS; do install_skill "$skill"; done
copy_memory
fill_directory
echo
echo "# Status"
rc=0; print_status || rc=$?
echo
if [ "$rc" -eq 0 ]; then
  echo "Next: the acceptance checklist (docs/acceptance-checklist.md)."
else
  echo "Next: see 'Quick setup with Nexus' in docs/setup-runbook.en.md (or docs/setup-runbook.md)."
fi
exit "$rc"
