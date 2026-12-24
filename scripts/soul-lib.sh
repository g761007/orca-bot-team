# Shared by scripts/deploy.sh, scripts/team-setup.sh and scripts/custom-bot.sh.
# Sourced, not run. It only defines functions and needs REPO_ROOT to be set.

# Succeeds for a core bot: a name or folder that the git-tracked manifest enables. The
# local manifest does not count. If the tracked one cannot be read, every bot is core.
is_core() {
  ! awk -F'\t' -v f="$1" '/^#/ || !NF { next } tolower($1) == f || $2 == f { core = 1 }
    END { exit core }' "$REPO_ROOT/bots/team-manifest.tsv"
}

# Print the folder, relative to the repo root, that holds a bot's SOUL.md. Your own
# bots live in custom-bots/ (ignored by git) and win over a bundled add-on bot with the
# same folder name. They never replace a core bot: that fails, without falling back to
# the bundled copy, because git status does not show what is in custom-bots/.
soul_dir() {
  if [ -e "$REPO_ROOT/custom-bots/$1" ] || [ -L "$REPO_ROOT/custom-bots/$1" ]; then
    if is_core "$1"; then
      cat >&2 <<EOF
Error: $1 is a core bot (enabled in bots/team-manifest.tsv), but custom-bots/$1 exists.
Neither text is used, and this bot was not changed.
- If you did not make custom-bots/$1, do not trust it: read it, then delete it.
- If it is your own bot and an update added a core bot with its name: move
  custom-bots/$1 out of the clone, remove its row from bots/team-manifest.local.tsv,
  and ask Nexus to create your bot again under another name.
EOF
      return 1
    fi
    echo "custom-bots/$1"
  else
    echo "bots/$1"
  fi
}

# Print the file <root>/<dir>/<file>, then an "x" so that $(...) keeps trailing
# newlines (the caller removes the x). Fails if the file or any folder below <root>
# is a symlink, or if the file is not a regular file. The cd pins the real folder, so
# a folder swapped for a symlink after the check cannot redirect the read. Bash would
# drop NUL bytes; they become \001 here, which unsafe_text rejects. Files over 1 MB fail.
read_pinned() (
  root="$(CDPATH= cd -P -- "$1" 2>/dev/null && /bin/pwd -P)" || exit 1
  CDPATH= cd -P -- "$root/$2" 2>/dev/null || exit 1
  [ "$(/bin/pwd -P)" = "$root/$2" ] || exit 1
  [ ! -L "$3" ] && [ -f "$3" ] && [ "$(($(wc -c < "$3")))" -le 1048576 ] || exit 1
  LC_ALL=C tr '\000' '\001' < "$3" || exit 1
  printf x
)

# Write stdin to <root>/<dir>/<file> through a temporary file in the same folder.
# Fails on symlinks, with the same pinning as read_pinned.
write_pinned() (
  root="$(CDPATH= cd -P -- "$1" 2>/dev/null && /bin/pwd -P)" || exit 1
  CDPATH= cd -P -- "$root/$2" 2>/dev/null || exit 1
  [ "$(/bin/pwd -P)" = "$root/$2" ] && [ ! -L "$3" ] || exit 1
  tmp="$(mktemp "./.$3.XXXXXX")" || exit 1
  trap 'rm -f "$tmp"' EXIT
  cat > "$tmp" && chmod 644 "$tmp" && mv -f "$tmp" "$3"
)

# Show how text $3 (a file, labelled $1) becomes $4 (labelled $2). Call it only for texts
# that differ. Fails if diff fails, so that no question follows without the text above it.
show_diff() {
  diff -a -u -L "$1" -L "$2" "$3" "$4" | visible
  local status=("${PIPESTATUS[@]}")
  [ "${status[0]}" -eq 1 ] && [ "${status[1]}" -eq 0 ]
}

# Read text on stdin and print the code points that can hide, reorder or disguise text
# on a terminal; print nothing if there are none. Rejected: control characters except
# newline (so also tab, carriage return and escape sequences), invalid UTF-8, invisible
# and bidirectional formatting characters, spaces other than U+0020 and U+3000, private
# use, and long runs of combining marks. Fails if jq fails: treat that as unsafe too.
unsafe_text() {
  jq -Rrs '
    def hex: [recurse(if . >= 16 then (. / 16 | floor) else empty end) | . % 16]
      | reverse | map("0123456789ABCDEF"[.:. + 1]) | join("")
      | if length < 4 then ("0000" + .)[-4:] else . end;
    def between($a; $b): . >= $a and . <= $b;
    ([explode[] | select(
        (. < 32 and . != 10) or between(127; 160) or . == 173 or . == 847
        or . == 1564 or . == 1807 or between(4447; 4448) or . == 5760 or between(6068; 6069)
        or between(6155; 6159) or between(8192; 8207) or between(8232; 8239)
        or between(8287; 8303) or . == 10240 or . == 12644
        or between(57344; 63743) or between(65024; 65039) or . == 65279
        or . == 65440 or between(65520; 65535) or between(78896; 78911)
        or . == 94180 or between(113824; 113827) or . == 119129
        or between(119155; 119162) or . >= 917504)]
      | unique | map("U+" + hex)),
    (if test("\\p{M}{4}") then ["a run of combining marks"] else [] end)
    | .[]'
}

# Copy stdin to stdout with control characters (except tab and newline) shown as "?",
# so that text a bot wrote cannot move the cursor or hide other lines of a diff.
visible() {
  LC_ALL=C tr '\000-\010\013-\037\177' '?' | LC_ALL=C sed $'s/\xc2[\x80-\x9f]/?/g'
}
