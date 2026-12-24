#!/usr/bin/env bash
# Deploy bots/<name>/SOUL.md from this repo to ~/.orca/bots/<name>/SOUL.md. For your
# own bots the source is custom-bots/<name>/SOUL.md (scripts/custom-bot.sh).
#
# For each bot: skip it if Orca has not created it yet or if its folder or
# SOUL.md is a symlink, show the diff, ask for confirmation, back up the
# current SOUL.md with a timestamp, then replace it through a temporary file
# in the same folder. If the existing SOUL.md has a different title or
# purpose summary (it may belong to an unrelated bot with the same name), or your
# own bot replaces a bundled add-on bot, warn and require the bot name instead of y.
# A core bot is never deployed from custom-bots/ (soul_dir in scripts/soul-lib.sh).
# Only SOUL.md is written. MEMORY.md, memory/, AGENTS.md, CLAUDE.md and
# bot.json are never touched.
#
# Usage: scripts/deploy.sh [--dry-run] (--all | <bot>...)

set -euo pipefail

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)"
BOTS_DIR="$HOME/.orca/bots"
. "$REPO_ROOT/scripts/soul-lib.sh"

# The bot folders come from the team manifest (column 2), the local copy first.
if [ -f "$REPO_ROOT/bots/team-manifest.local.tsv" ]; then
  MANIFEST="$REPO_ROOT/bots/team-manifest.local.tsv"
else
  MANIFEST="$REPO_ROOT/bots/team-manifest.tsv"
fi
if [ ! -f "$MANIFEST" ]; then
  echo "Error: $MANIFEST not found. Run this script from a complete copy of the repo." >&2
  exit 1
fi
# Every row needs 6 tab-separated fields and a folder of a-z, 0-9 and -
# (the same rules as scripts/team-setup.sh); otherwise stop with exit 2.
ALL_BOTS="$(awk -F'\t' -v file="$MANIFEST" '
  /^#/ || !NF { next }
  NF != 6 { printf "Error: %s line %d: expected 6 tab-separated fields, found %d.\n", file, NR, NF > "/dev/stderr"; exit 2 }
  $2 !~ /^[a-z0-9-]+$/ { printf "Error: %s line %d: folder \"%s\" must use only a-z, 0-9 and -.\n", file, NR, $2 > "/dev/stderr"; exit 2 }
  { printf "%s%s", sep, $2; sep = " " }
' "$MANIFEST")" || exit 2

usage() {
  cat <<EOF
Usage: scripts/deploy.sh [--dry-run] (--all | <bot>...)

Deploy bots/<bot>/SOUL.md, or custom-bots/<bot>/SOUL.md for your own bots, to
$BOTS_DIR/<bot>/SOUL.md.

  --all       Deploy every bot in ${MANIFEST#"$REPO_ROOT"/}: $ALL_BOTS
  --dry-run   Show what would change; write nothing
  -h, --help  Show this help

Each bot is shown as a diff and written only after you answer y. If the
existing SOUL.md has a different title or purpose summary, or your own bot
replaces a bundled one, you must type the bot name instead. The previous
SOUL.md is kept as SOUL.md.bak-<timestamp> in the same folder. Bots whose
folder or SOUL.md is a symlink are skipped.
EOF
}

# Add a bot to the list once, however many times it is named.
add_bot() {
  case " $bots " in
    *" $1 "*) ;;
    *) bots="$bots $1" ;;
  esac
}

# Print the first "# " heading and the first non-empty, non-heading line after it
# ($1 is a file, or - for stdin).
title_and_summary() {
  awk '
    !title && /^# / { title = $0; next }
    title && !summary && NF && !/^#/ { summary = $0 }
    END { print title; print summary }
  ' "$1"
}

dry_run=0
bots=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=1 ;;
    --all) for b in $ALL_BOTS; do add_bot "$b"; done ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
    *)
      case " $ALL_BOTS " in
        *" $arg "*) add_bot "$arg" ;;
        *) echo "Unknown bot: $arg (expected one of: $ALL_BOTS)" >&2; exit 2 ;;
      esac
      ;;
  esac
done

if [ -z "$bots" ]; then
  usage >&2
  exit 2
fi

# Stop before the first question if custom-bots/ holds the name of a core bot.
for bot in $bots; do soul_dir "$bot" > /dev/null || exit 2; done

tmp=""
trap 'if [ -n "$tmp" ]; then rm -f "$tmp"; fi' EXIT

timestamp="$(date +%Y%m%d-%H%M%S)"
deployed=0 unchanged=0 skipped=0 declined=0

for bot in $bots; do
  rel="$(soul_dir "$bot")" || exit 2
  src="$REPO_ROOT/$rel/SOUL.md"
  dir="$BOTS_DIR/$bot"
  dest="$dir/SOUL.md"
  echo "== $bot"

  if [ ! -f "$src" ]; then
    echo "Error: $src not found. Run this script from a complete copy of the repo." >&2
    exit 1
  fi
  if [ -L "$dir" ]; then
    echo "   Skipped: $dir is a symlink. Deploy to it by hand if that is intended."
    skipped=$((skipped + 1))
    continue
  fi
  if [ ! -d "$dir" ]; then
    echo "   Skipped: $dir does not exist. Create the bot in Orca first (docs/setup-runbook.md)."
    skipped=$((skipped + 1))
    continue
  fi
  if [ -L "$dest" ]; then
    echo "   Skipped: $dest is a symlink. Deploy to it by hand if that is intended."
    skipped=$((skipped + 1))
    continue
  fi
  if [ ! -f "$dest" ]; then
    echo "   Skipped: $dest does not exist yet. Wait for Orca to write it, then run again."
    skipped=$((skipped + 1))
    continue
  fi
  if ! grep -q '^## Never' "$dest"; then
    echo "   Skipped: $dest has no '## Never' section. Either Orca has not finished writing it, or it was removed by hand."
    echo "   Check the file. If you removed the section on purpose, back up the file and copy $rel/SOUL.md by hand."
    skipped=$((skipped + 1))
    continue
  fi
  # Read the source once. The checks, the diff and the write below all use this copy,
  # so what is written is what was shown even if the file changes in between.
  text="$(read_pinned "$REPO_ROOT" "$rel" SOUL.md)" || { echo "Error: cannot read $src, or it or its folder is a symlink." >&2; exit 1; }
  text="${text%x}"
  if [ "$rel" != "bots/$bot" ]; then
    bad="$(printf '%s' "$text" | unsafe_text)" || bad="unknown (jq is required for this check)"
    if [ -n "$bad" ]; then
      echo "   Skipped: $rel/SOUL.md contains characters that can hide or disguise text:" $bad
      skipped=$((skipped + 1))
      continue
    fi
  fi
  if printf '%s' "$text" | cmp -s - "$dest"; then
    echo "   Already up to date."
    unchanged=$((unchanged + 1))
    continue
  fi

  show_diff "$dest" "$src" "$dest" <(printf '%s' "$text") ||
    { echo "Error: diff failed, so the change cannot be shown. $dest was not changed." >&2; exit 1; }

  mismatch=0
  if [ "$(title_and_summary "$dest")" != "$(printf '%s' "$text" | title_and_summary -)" ]; then
    mismatch=1
    echo
    echo "   !!! WARNING: the title or purpose summary of $dest differs from $rel/SOUL.md."
    echo "   !!! It may belong to a different bot that happens to use the folder name '$bot'."
    echo "   !!! Read the diff above before replacing it."
  fi
  if [ "$rel" != "bots/$bot" ] && [ -e "$REPO_ROOT/bots/$bot" ]; then
    mismatch=1
    echo
    echo "   !!! WARNING: this text comes from custom-bots/$bot, not from the bundled bots/$bot."
    echo "   !!! If you did not make custom-bots/$bot, do not deploy it."
  fi

  if [ "$dry_run" -eq 1 ]; then
    echo "   Dry run: would back up and replace $dest."
    continue
  fi

  answer=""
  confirmed=0
  if [ "$mismatch" -eq 1 ]; then
    printf '   To replace it anyway, type the bot name (%s); anything else skips it: ' "$bot"
    read -r answer || true
    if [ "$answer" = "$bot" ]; then confirmed=1; fi
  else
    printf '   Replace %s with the diff above? [y/N] ' "$dest"
    read -r answer || true
    case "$answer" in
      y|Y|yes|YES) confirmed=1 ;;
    esac
  fi
  if [ "$confirmed" -ne 1 ]; then
    echo "   Not changed."
    declined=$((declined + 1))
    continue
  fi

  backup="$dest.bak-$timestamp"
  n=1
  while [ -e "$backup" ] || [ -L "$backup" ]; do
    backup="$dest.bak-$timestamp-$n"
    n=$((n + 1))
  done
  cp -p "$dest" "$backup"

  # Write a temporary file next to SOUL.md (keeping its permissions), then
  # rename it over SOUL.md so Orca never reads a half-written file.
  tmp="$(mktemp "$dir/.SOUL.md.XXXXXX")"
  cp -p "$dest" "$tmp"
  printf '%s' "$text" > "$tmp"
  mv -f "$tmp" "$dest"
  tmp=""
  if printf '%s' "$text" | cmp -s - "$dest"; then
    echo "   Deployed. Previous version: $backup"
    deployed=$((deployed + 1))
  else
    echo "   Error: $dest does not match the text shown above after writing. Previous version: $backup" >&2
    exit 1
  fi
done

echo
if [ "$dry_run" -eq 1 ]; then
  echo "Dry run finished; nothing was written."
else
  echo "Deployed: $deployed  Up to date: $unchanged  Declined: $declined  Skipped: $skipped"
  if [ "$deployed" -gt 0 ]; then
    echo "Start a new Home Chat with each deployed bot so it reads the new SOUL.md."
  fi
fi
