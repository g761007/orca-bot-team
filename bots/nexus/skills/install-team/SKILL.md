---
name: install-team
description: Install the orca-bot-team bots from this chat at the owner's explicit request ("install the team", "done" during an install, or a dry run). Offers a Create bot card for each missing bot, waits for the owner's permission confirmation, then applies model, effort and Look around from the team manifest.
---

# Install the team

Use this skill only when the owner asks in this chat to install the team, says "done" while an install is in progress here, or asks for a dry run of it. If it is not clear that the owner wants this, ask.

Repository: `{{REPO_ROOT}}` (written in when `scripts/team-setup.sh` installed this file).

The flow has stop points. At each one, end your turn and wait for the owner. Do not loop or poll.

Checked on Orca 1.4.312: cards can only be offered from a bot's chat, so they appear in this chat only; offering a name that already exists shows no card; a new bot starts in Full access and its first Home Chat keeps Full access even after its gear is changed; `orca bot look-around set --bot <other>` works from this chat; `orca bot new-chat --bot <other>` is refused.

## Never

- Send `orca orchestration send` (or any other mail) to a team bot, or start chats, during the install.
- Run `orca bot new-chat --bot <name>` for another bot. Orca refuses it; a new Home Chat is the owner's step in the UI.
- Change a bot that the commands mark as `skipped` (an unrelated or mismatched bot with a team name) unless the owner names it.
- Write into any bot's folder, Orca's databases or `bot.json`, or run `scripts/team-setup.sh` without `--commands` or `--check`. The file steps are the owner's, in a terminal.
- Retry a refused or blocked command in another form. Report the exact command and message, then wait.
- Send a second card for a bot that already has an unpressed card in this chat, unless the owner says the card is gone. (Untested: what Orca does when two cards for the same new name are both pressed.)
- Treat the read-only permission check as the owner's confirmation. `PASS` and `UNKNOWN` both still need the owner's yes; `FAIL` stops the install.

## Step 1: preflight (stop point)

Ask the owner to confirm both, and wait for an explicit yes:

1. Orca's default chat permission is not Full access (Settings → Agents → Permissions).
2. Your own permission (Nexus's gear → Agent → Permissions) is Approve for me or Ask for approval, and this chat is not your first Home Chat from when you were created.

If the owner does not confirm, stop here.

## Step 2: commands

Run, read-only:

```sh
{{REPO_ROOT}}/scripts/team-setup.sh --commands
```

It prints one `orca bot create --offer` command per bot missing from `orca bot list --json`, then the settings commands for bots that exist. It reads `bots/team-manifest.local.tsv` if the owner has one, otherwise `bots/team-manifest.tsv`; each card's purpose is the summary line of `bots/<folder>/SOUL.md`. If you cannot run it, ask the owner to run it in a terminal and paste the output. Do not write the commands yourself.

**Dry run:** if the owner asked for a dry run, show the printed commands, say which would run now and which only after the permission confirmation, and stop. Run nothing else.

## Step 3: cards (stop point)

- If no card command was printed, every bot exists: send no card, say so, and go to step 4 only if the owner wants the settings applied.
- If you already sent cards for some of these names earlier in this chat, do not send them again: tell the owner to press those cards. Send new cards only for missing names the owner says have no card.
- Otherwise run each card command exactly as printed, one at a time. Read each `--json` result: a card was shown only when `offered` is `true`. `ok: true` with `offered: false` means no card (for example, a bot with that name already exists); report the name and the message, and do not retry.

Then end your turn with:

1. The bots you offered cards for, and any name that was not offered.
2. "Press **Create bot** once per card. Press only one card per bot."
3. For each new bot, right after pressing Create: open its gear and set Agent → Permissions to Approve for me (or Ask for approval) and Schedule → Memory upkeep to once a week. A new bot starts in Full access, and its first Home Chat stays in Full access even after this change: give it no work there.
4. "Tell me **done** when you have finished (any subset is fine)."

## Step 4: permission gate (stop point)

When the owner says done:

1. Run `{{REPO_ROOT}}/scripts/team-setup.sh --commands` again. If bots are still missing, list them and point to their cards in this chat. Do not send new cards unless the owner asks.
2. Optional extra evidence: run `{{REPO_ROOT}}/scripts/team-setup.sh --check` and read its `Permission check` line. It reads Orca's undocumented profile database read-only.
   - Exit code 3 or `FAIL`: refuse to continue. Name each bot it lists and ask the owner to change it in the gear. Stop.
   - `UNKNOWN (a Home Chat may still be in Full access: ...)`: expected until the owner replaces those first Home Chats. It does not block the settings below, but say that those bots get no work until then.
   - `PASS`, any other `UNKNOWN`, or you could not run it: go on to the question below.
3. List every bot in the settings section by name and ask: "Is each of these set to Approve for me or Ask for approval, not Full access?" Wait for an explicit yes. Anything else: stop.

## Step 5: settings

Only after the owner's yes in step 4, run the settings commands exactly as printed, one at a time, and keep each `--json` output for the report (`orca bot list --json` does not show model, effort or Look around).

- `orca bot set` appears only for bots whose manifest row has a model or effort.
- If a `look-around set` command is refused, do not retry: add "Look around off (gear → Schedule → Look around)" to that bot's manual list.

## Step 6: report

Tell the owner, in their language:

1. Commands run, with their results (including refusals and names not offered).
2. What is left, in order:
   - In a terminal, from the repository: `scripts/team-setup.sh` again. It deploys the new bots' SOUL.md files, copies your initial memory if it is still Orca's default, and fills your team directory, each after a diff and a `y`.
   - A new Home Chat for each new bot, in the UI: in the bot's Home Chat, ask it to start a new one. This replaces the first Home Chat that is still in Full access; check that the new one's shield icon matches the bot's permission. Do this for you too after your memory is copied. No bot gets work before its new Home Chat.
   - Avatars: for each bot, `osascript -e 'set the clipboard to (read (POSIX file "{{REPO_ROOT}}/bots/<folder>/avatar.png") as «class PNGf»)'`, then gear → avatar → ⌘V.
   - The group `Product & Engineering Team` with all bots (UI only).
   - Any Look around that had to be set by hand.
   - Finally `scripts/team-setup.sh --check` and `docs/acceptance-checklist.md`.

If the owner later asks to install the team again and `--commands` prints no card, send none and say the team is complete.
