#!/usr/bin/env bash
# Add or update a bot of your own from a SOUL.md that Nexus drafted with you
# (docs/add-on-bots.md, "Custom bots").
#
# The draft is ~/.orca/bots/nexus/drafts/<folder>/SOUL.md. A bot wrote it, so this
# script treats it as untrusted input: it checks the folder name, refuses symlinks,
# refuses characters that can hide text on a terminal, and never runs or evaluates
# the content. It reads the draft once. The checks, the text you see and the text it
# writes all use that one copy, so changing the file afterwards has no effect.
#
# Without options it shows the draft and the new manifest row, waits for y, writes
#   custom-bots/.gitignore         (one line, *; so no branch can commit your bots)
#   custom-bots/<folder>/SOUL.md   (ignored by git)
#   bots/team-manifest.local.tsv   (ignored by git; one new row)
# and then runs scripts/deploy.sh <folder>, which shows its own diff and asks again.
#
# The only orca command it runs is `orca bot list --json`. It never creates a bot.
#
# Usage: scripts/custom-bot.sh <folder>
#        scripts/custom-bot.sh --commands <folder> [<agent>]

set -euo pipefail

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)"
BOTS_DIR="$HOME/.orca/bots"
. "$REPO_ROOT/scripts/soul-lib.sh"

usage() {
  cat <<EOF
Usage: scripts/custom-bot.sh <folder>
       scripts/custom-bot.sh --commands <folder> [<agent>]

Add or update your own bot from the draft in
$BOTS_DIR/nexus/drafts/<folder>/SOUL.md.

  <folder>     The bot's name in lower case: a-z, 0-9 and -, starting with a letter.
               Shows the draft and waits for y before writing to custom-bots/ and
               bots/team-manifest.local.tsv; then deploys it with scripts/deploy.sh.
               The bot must already exist in Orca.
  --commands   Check the draft and print the orca command Nexus's create-bot skill
               runs next: the card while the bot is missing (for <agent>, default
               claude), or Look around off once it exists. Writes nothing.
  -h, --help   Show this help
EOF
}

die() { echo "Error: $*" >&2; exit 2; }
squote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

# The letters are listed because ranges such as [a-z] depend on the locale.
LOWER="abcdefghijklmnopqrstuvwxyz"
UPPER="ABCDEFGHIJKLMNOPQRSTUVWXYZ"
DIGITS="0123456789"

mode="install"
case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  --commands) mode="commands"; shift ;;
esac
if [ "$mode" = "commands" ]; then max=2; else max=1; fi
if [ $# -lt 1 ] || [ $# -gt "$max" ]; then usage >&2; exit 2; fi
folder="$1" agent="${2:-claude}"
case "$folder" in
  [!$LOWER]*|*[!$LOWER$DIGITS-]*|"") die "the folder name must use only a-z, 0-9 and -, and start with a letter." ;;
esac
[ "${#folder}" -le 32 ] || die "the folder name is longer than 32 characters."
valid_agent() { case "$1" in ""|-*|*[!$LOWER$DIGITS-]*) return 1 ;; esac; }
valid_agent "$agent" || die "the agent must be an id such as claude or codex."
# A bot you already have in custom-bots/ stays yours if a bundled add-on bot appears
# later, but soul_dir stops here if custom-bots/ holds the name of a core bot.
soul_dir "$folder" > /dev/null || exit 2
if is_core "$folder" || { [ -e "$REPO_ROOT/bots/$folder" ] && [ ! -f "$REPO_ROOT/custom-bots/$folder/SOUL.md" ]; }; then
  die "bots/$folder is a bundled bot. Choose another name, or install that one (docs/add-on-bots.md)."
fi

command -v jq >/dev/null 2>&1 || die "jq is required (macOS 15 and later include it; otherwise: brew install jq)."
command -v orca >/dev/null 2>&1 || die "orca CLI not found on PATH."

# ---------------------------------------------------------------- the draft

draft="$BOTS_DIR/nexus/drafts/$folder/SOUL.md"
text="$(read_pinned "$HOME" ".orca/bots/nexus/drafts/$folder" SOUL.md)" ||
  die "cannot read $draft. It does not exist, is not a regular file, or it or a folder above it is a symlink."
text="${text%x}"
bytes="$(($(printf '%s' "$text" | wc -c)))"
lines="$(($(printf '%s' "$text" | wc -l)))"
[ "$bytes" -le 65536 ] || die "the draft is larger than 64 KB."
bad="$(printf '%s' "$text" | unsafe_text)" || die "could not check the draft for unsafe characters."
if [ -n "$bad" ]; then
  die "the draft contains characters that can hide or disguise text: $(echo $bad). Ask Nexus to write it again as plain text."
fi

line() { printf '%s' "$text" | sed -n "${1}p"; }
count_line() { printf '%s\n' "$text" | grep -cxF -- "$1" || true; }
title="$(line 1)" purpose="$(line 3)"
name="${title#\# }"
[ "$title" = "# $name" ] || die "the draft must start with \"# <Name>\"."
case "$name" in
  [!$UPPER$LOWER]*|*[!$UPPER$LOWER$DIGITS-]*|"") die "the name on line 1 must use only letters, digits and -, and start with a letter." ;;
esac
[ "$(printf '%s' "$name" | tr "$UPPER" "$LOWER")" = "$folder" ] || die "the draft is for \"$name\", but the folder is $folder."
case "$purpose" in
  ""|[-\#\ ]*) die "line 3 of the draft must be the purpose summary, in one line." ;;
esac
length="$(printf '%s' "$purpose" | jq -Rrs length)" || die "could not measure the purpose summary."
[ "$length" -le 400 ] ||
  die "the purpose summary on line 3 has $length characters; the limit is 400. It takes effect as soon as the card is pressed, before this text is reviewed in the terminal."
[ -z "$(line 2)$(line 4)" ] || die "lines 2 and 4 of the draft must be empty."
case "$text" in *"{{"*) die "the draft still has a {{...}} placeholder from the template." ;; esac
[ "$(count_line "# Collaboration with Nexus")" -eq 1 ] || die "the draft needs one \"# Collaboration with Nexus\" section."
# Text every bot shares: the rules, and two lines of the skill's template.
rules="$(cat "$REPO_ROOT/bots/shared-operating-rules.md")"
template="$REPO_ROOT/bots/nexus/skills/create-bot/SKILL.md"
collaboration="$(awk 'last == "# Collaboration with Nexus" { print; exit } { last = $0 }' "$template")"
never="$(awk '$0 == "{{SHARED_OPERATING_RULES}}" { on = 1 } on && /^- / { print; exit }' "$template")"
[ -n "$rules" ] && [ -n "$collaboration" ] && [ -n "$never" ] || die "cannot read the shared text in bots/. Run this script from a complete copy of the repo."
nl=$'\n'
case "$text" in
  *"$nl# Collaboration with Nexus$nl$collaboration$nl"*) ;;
  *) die "the first paragraph under \"# Collaboration with Nexus\" must match the skill's template word for word." ;;
esac
case "$text$nl" in
  *"$nl$nl$rules$nl$nl## Never$nl$nl$never$nl"*) ;;
  *) die "the shared operating rules in the draft must match bots/shared-operating-rules.md word for word, followed by \"## Never\" and its first line from the skill's template." ;;
esac
if [ "$(count_line "# Shared Operating Rules")" -ne 1 ] || [ "$(count_line "## Never")" -ne 1 ]; then
  die "the draft has a second \"# Shared Operating Rules\" or \"## Never\" section."
fi
# Only list lines may follow: this also refuses indented and underlined headings.
if printf '%s' "$text" | awk 'never && NF && !/^- [^ #]/ { found = 1 } $0 == "## Never" { never = 1 } END { exit !found }'; then
  die "\"## Never\" must be the last section of the draft, and every line in it must start with \"- \"."
fi

# ---------------------------------------------------------------- Orca and the manifest

bot_json="$(orca bot list --json)" || die "orca bot list --json failed. Is Orca running with bots enabled?"
found="$(printf '%s' "$bot_json" | jq -r --arg f "$folder" \
  '.result.bots[] | select((.name | ascii_downcase) == $f) | .agent')" || die "could not read the output of orca bot list --json."
count="$(($(printf '%s' "$bot_json" | jq --arg f "$folder" '[.result.bots[] | select((.name | ascii_downcase) == $f)] | length')))"
[ "$count" -le 1 ] || die "orca bot list shows $count bots named $name. Remove the extra one in Orca first."

local_manifest="team-manifest.local.tsv"
if [ -e "$REPO_ROOT/bots/$local_manifest" ] || [ -L "$REPO_ROOT/bots/$local_manifest" ]; then
  manifest="$local_manifest"
else
  manifest="team-manifest.tsv"
fi
old_manifest="$(read_pinned "$REPO_ROOT" bots "$manifest")" || die "cannot read bots/$manifest, or it is a symlink."
old_manifest="${old_manifest%x}"
row="$(printf '%s' "$old_manifest" | awk -F'\t' -v f="$folder" '
  /^#/ || !NF { next }
  tolower($1) == f && $2 == f { print "same"; next }
  tolower($1) == f || $2 == f { print "conflict" }')"
case "$row" in
  ""|same) ;;
  *) die "bots/$manifest already uses the name or folder $folder for another bot." ;;
esac

# ---------------------------------------------------------------- --commands

if [ "$mode" = "commands" ]; then
  if [ "$count" -eq 0 ]; then
    if [ -e "$BOTS_DIR/$folder" ] || [ -L "$BOTS_DIR/$folder" ]; then
      die "$BOTS_DIR/$folder already exists, but orca bot list shows no bot named $name. Choose another name."
    fi
    echo "# Card: only after the owner approved this draft (run from Nexus's chat)."
    echo "orca bot create --offer --name $(squote "$name") --purpose $(squote "$purpose") --agent $(squote "$agent") --json"
    exit 0
  fi
  installed="$(read_pinned "$HOME" ".orca/bots/$folder" SOUL.md)" ||
    die "a bot named $name exists, but its SOUL.md is not there yet. If the owner has just created it, run this again in a moment."
  installed="${installed%x}"
  if [ "$(printf '%s' "$installed" | sed -n 1p | tr "$UPPER" "$LOWER")" != "# $folder" ] ||
    [ "$(printf '%s' "$installed" | sed -n 3p)" != "$purpose" ]; then
    die "a bot named $name already exists, and its purpose differs from this draft. If it is another bot, choose another name. If the owner changed the card or wants to update this bot, skip this command."
  fi
  echo "# Look around off: no confirmation needed (it only lowers risk)."
  echo "orca bot look-around set --bot $(squote "$name") --off --json"
  exit 0
fi

# ---------------------------------------------------------------- write

if [ "$count" -eq 0 ]; then
  echo "Orca has no bot named $name yet. Press its Create bot card in Nexus's chat, set its permission, then run this again. Nothing was written."
  exit 1
fi
agent="$found"
valid_agent "$agent" || die "orca bot list shows an unexpected agent id for $name."

# Your bot must not end up in a commit by accident. Without a .git here or in a folder
# above, this is a plain copy and there is nothing to check.
git_root="$REPO_ROOT"
while [ -n "$git_root" ] && [ ! -e "$git_root/.git" ]; do git_root="${git_root%/*}"; done
if [ -n "$git_root" ]; then
  for f in "custom-bots/$folder/SOUL.md" "bots/$local_manifest"; do
    status=0
    git -C "$REPO_ROOT" check-ignore -q -- "$f" || status=$?
    case "$status" in
      0) ;;
      1) die "git does not ignore $f, so your bot could be committed by accident. Restore the repo's .gitignore." ;;
      *) die "git failed, so it is not clear whether it ignores $f. Run git status in the clone and fix what it reports." ;;
    esac
  done
fi
# The repo's .gitignore has no rule for custom-bots/ on older branches, so the folder
# gets its own. Prints "new" if it is missing; fails unless an existing one ignores
# everything (a line with only *, and no line that takes files back with !).
own_ignore() {
  local file="$REPO_ROOT/custom-bots/.gitignore" patterns
  if [ ! -e "$file" ] && [ ! -L "$file" ]; then echo new; return; fi
  patterns="$(read_pinned "$REPO_ROOT" custom-bots .gitignore)" || return 1
  printf '%s' "${patterns%x}" | awk '$0 == "*" { all = 1 } /^!/ { back = 1 } END { exit !(all && !back) }'
}
ignore="$(own_ignore)" || die "custom-bots/.gitignore must be a regular file that ignores everything (one line: *), so that no branch can commit your bots. Fix it, or delete it and run this again."

dir="custom-bots/$folder"
read_installed() { # the current custom-bots/<folder>/SOUL.md plus "x", or just "x"
  if [ -L "$REPO_ROOT/custom-bots" ] || [ -L "$REPO_ROOT/$dir" ]; then return 1; fi
  if [ ! -e "$REPO_ROOT/$dir/SOUL.md" ] && [ ! -L "$REPO_ROOT/$dir/SOUL.md" ]; then printf x; return 0; fi
  read_pinned "$REPO_ROOT" "$dir" SOUL.md
}
old="$(read_installed)" || die "$dir or its SOUL.md is a symlink."
old="${old%x}"
new_manifest="$old_manifest"
if [ -z "$row" ]; then
  case "$new_manifest" in *"$nl") ;; *) new_manifest="$new_manifest$nl" ;; esac
  new_manifest="$new_manifest$name	$folder	$agent	-	-	off$nl"
fi

if [ "$old" = "$text" ] && [ "$new_manifest" = "$old_manifest" ] && [ -z "$ignore" ]; then
  echo "== $dir/SOUL.md and bots/$local_manifest: already up to date."
else
  if [ "$old" != "$text" ]; then
    echo "== $dir/SOUL.md, from Nexus's draft: $lines lines, $bytes bytes"
    if [ -n "$old" ]; then label="$dir/SOUL.md"; else label="(new file)"; fi
    show_diff "$label" "$draft" <(printf '%s' "$old") <(printf '%s' "$text") || die "diff failed, so the draft cannot be shown. Nothing was written."
    echo "== end of $dir/SOUL.md"
  fi
  if [ "$new_manifest" != "$old_manifest" ]; then
    echo "== bots/$local_manifest"
    show_diff "bots/$manifest" "bots/$local_manifest" <(printf '%s' "$old_manifest") <(printf '%s' "$new_manifest") || die "diff failed, so the new row cannot be shown. Nothing was written."
    if [ "$manifest" != "$local_manifest" ]; then
      echo "   This is a new copy of bots/$manifest plus one row. The scripts read only the copy from now on."
    fi
  fi
  if [ -n "$ignore" ]; then
    echo "== custom-bots/.gitignore (new file, one line: *): no branch can commit your bots."
  fi
  echo
  echo "   Read the whole text above. Nexus wrote the draft; it becomes $name's instructions."
  printf '   Write it as shown? [y/N] '
  answer=""
  read -r answer || true
  case "$answer" in
    y|Y|yes|YES) ;;
    *) echo "   Not changed."; exit 1 ;;
  esac
  # The new text is still the copy shown above. Stop if a file it replaces changed.
  now="$(read_installed)" && [ "${now%x}" = "$old" ] || die "$dir changed while you were reading. Nothing was written; run this again."
  now="$(read_pinned "$REPO_ROOT" bots "$manifest")" && [ "${now%x}" = "$old_manifest" ] ||
    die "bots/$manifest changed while you were reading. Nothing was written; run this again."
  if [ "$manifest" != "$local_manifest" ] && { [ -e "$REPO_ROOT/bots/$local_manifest" ] || [ -L "$REPO_ROOT/bots/$local_manifest" ]; }; then
    die "bots/$local_manifest appeared while you were reading. Nothing was written; run this again."
  fi
  now="$(own_ignore)" && [ "$now" = "$ignore" ] || die "custom-bots/.gitignore changed while you were reading. Nothing was written; run this again."
  mkdir -p "$REPO_ROOT/$dir"
  if [ -n "$ignore" ]; then
    printf '*\n' | write_pinned "$REPO_ROOT" custom-bots .gitignore || die "could not write custom-bots/.gitignore."
  fi
  if [ "$old" != "$text" ]; then
    if [ -n "$old" ]; then
      stamp="$(date +%Y%m%d-%H%M%S)"
      backup="SOUL.md.bak-$stamp"
      n=1
      while [ -e "$REPO_ROOT/$dir/$backup" ] || [ -L "$REPO_ROOT/$dir/$backup" ]; do
        backup="SOUL.md.bak-$stamp-$n"
        n=$((n + 1))
      done
      printf '%s' "$old" | write_pinned "$REPO_ROOT" "$dir" "$backup" || die "could not write $dir/$backup."
      echo "   Previous version: $dir/$backup"
    fi
    printf '%s' "$text" | write_pinned "$REPO_ROOT" "$dir" SOUL.md || die "could not write $dir/SOUL.md (is something in its path a symlink?)."
    printf '%s' "$text" | cmp -s - "$REPO_ROOT/$dir/SOUL.md" || die "$dir/SOUL.md does not match the text shown above."
    echo "   Wrote $dir/SOUL.md."
  fi
  if [ "$new_manifest" != "$old_manifest" ]; then
    printf '%s' "$new_manifest" | write_pinned "$REPO_ROOT" bots "$local_manifest" || die "could not write bots/$local_manifest (is it a symlink?)."
    echo "   Wrote bots/$local_manifest."
  fi
fi

echo
echo "# Deploy (scripts/deploy.sh $folder)"
"$REPO_ROOT/scripts/deploy.sh" "$folder"
echo
if printf '%s' "$text" | cmp -s - "$BOTS_DIR/$folder/SOUL.md"; then
  echo "Next: start a new Home Chat for $name in Orca, then tell Nexus you are done."
else
  echo "Not deployed: $name still has its previous SOUL.md in Orca. Run this again when you are ready."
  exit 1
fi
