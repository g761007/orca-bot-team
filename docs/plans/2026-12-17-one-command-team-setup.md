# Plan: one-command team setup

Status: slices 1–5 implemented on 2026-12-17 (`bots/team-manifest.tsv`, `scripts/team-setup.sh`, `bots/nexus/skills/install-team/SKILL.md`, the Nexus SOUL allowance, docs); slice 0 results below. Written 2026-12-17 against Orca CLI 1.4.312. The fresh-profile run in slice 5's verification has not been done yet.

## Question and short answer

**Question:** can orca-bot-team set up the whole team of ten bots with one command, without computer use?

**Short answer: not fully; about half of the work can be automated.** Orca only creates a bot after the owner presses **Create bot** on a card, and several per-bot settings (permission mode, Memory upkeep, avatar, group) have no CLI. The closest safe version is:

- one terminal command the owner runs (twice: before and after the bots exist), plus
- one request to Nexus ("install the team"), plus
- nine **Create bot** presses on cards Nexus puts in its chat, plus
- a short UI checklist per bot that the flow waits for before it continues.

That removes the copy-and-paste parts of today's runbook (the purpose text, the SOUL deploy prompts per bot, the Nexus memory snippet, filling in the team directory by hand, model/effort, Look around) and turns the rest into a checklist the flow tracks and verifies.

## Goal

- Cut setup from the manual runbook (`docs/setup-runbook.md`, `docs/setup-runbook.en.md`) to: create Nexus by hand, run one script, ask Nexus once, press the cards, work through a checklist.
- Safe to re-run at any point: a second run finishes what is missing and changes nothing else.
- No bot is given work while any team bot is still in Full access.
- The result passes `docs/acceptance-checklist.md`, with new items for the installer.

## Non-goals

- **Writing Orca's databases, `bot.json` or other Orca-owned state directly.** It is unsupported (Orca rewrites `bot.json`), can break between versions, and bypasses Orca's design that the owner confirms bot creation and settings. Read-only queries are allowed only as optional checks (see [Full access gate](#full-access-gate)).
- **Computer use / UI automation** to press cards or change settings.
- **Skipping the Create bot card.** No flag does this, and the card is the owner's confirmation.
- **Remote bots** (`--on`) and binding bots to worktrees (`--worktree`).
- Changing the SOUL texts or role design. This plan only changes how they are installed.
- Pushing, PRs or releases as part of the installer.

## Verified facts (Orca CLI 1.4.312)

Checked with `--help` output and `orca bot list --json` only. Items marked **unverified** become slice 0.

1. `orca bot create --offer --name <name> --purpose <text> [--agent] [--model] [--effort] [--template] [--watches] [--does] [--reports] [--worktree] [--on] [--json]` only puts a card in the **calling bot's current chat**. Nothing is created until the owner presses **Create bot** (or edits the card first). No flag skips the card.
2. `--purpose` becomes the first line of the new bot's SOUL.md, written before its first turn; a new bot "starts by reading and reporting only". `--agent` defaults to the **caller's** agent, so every card must pass `--agent` explicitly (a team can mix claude, codex and other agents). `--template` fills name/purpose/watches/does/reports from a built-in template; this plan does not use it.
3. `--json` returns only `{offered: true, message: "..."}`. **There is no offer id**, and the card does **not** appear in `orca bot asks`. The installer cannot see card state. It can only detect creation by polling `orca bot list --json` or by the owner saying so.
4. Cards land in whichever chat ran the command. The owner must open that chat to press them.
5. `orca bot set --bot <name> [--model] [--effort]` changes another bot's model and effort; chats using the bot's defaults pick it up on their next turn.
6. `orca bot look-around set [--bot <name>] [--on|--off] [--every ...] [--weekdays-only|--every-day] [--focus <text>]`. The help says "Run from a bot's chat it changes that bot". **Unverified:** whether `--bot <other>` works from Nexus's chat.
7. `orca bot new-chat [--bot <name>]`. The help says "Run from a bot's Home Chat it starts that bot's, once its owner asks". **Unverified:** whether `--bot <other>` works from Nexus's chat.
8. **No CLI** for a bot's permission mode (Approve for me / Ask for approval / Full access), Memory upkeep, avatar, or bot groups (searched `orca agent-context --json` and the bots reference).
9. `orca bot list --json` returns per bot only `agent`, `chats`, `id`, `linked`, `name`, `paused`, `specialty`. **It does not show model, effort, permission or Look around**, so those cannot be verified from the CLI after they are set; the evidence is the `--json` output of the setting command, or the UI.
10. Repo today: `scripts/deploy.sh` deploys SOUL.md per bot with a diff and a `y` prompt per bot (`read -r` from the terminal), skips bots that do not exist yet or whose SOUL.md lacks `## Never`, and warns when the title/purpose differs. Nexus's initial memory is a shell snippet in runbook section 3; the team directory is filled in by hand from `orca bot list --json`.

Unverified behaviours that affect the design:

- U1. Whether `bot create --offer` works from a plain terminal (no bot chat). Assumed **no**, which is why creation must run from Nexus's chat.
- U2. What happens when the owner presses a card whose name already exists (refuse, error, or a second bot with the same name).
- U3. How `--watches/--does/--reports` render on the card, and whether leaving them out is fine.
- U4. Whether the SOUL.md that Orca writes for a card-created bot contains `## Never` and puts the purpose on line 3 (deploy.sh relies on both).
- U5. The permission a card-created bot starts with, with and without the runbook prerequisite (Orca's default chat permission changed away from Full access). The owner reports new bots start in Full access; the bot's **first turn runs right after Create**, before the owner can open its settings.
- U6. `look-around set --bot` and `new-chat --bot` for another bot (facts 6 and 7).
- U7. Whether a bot picks up a skill at `~/.orca/bots/<name>/skills/<skill>/SKILL.md` without other registration.
- U8. Whether the read-only permission query in the runbook (`bots` table, `permissionMode` column in the profile state database) still works on 1.4.312.

## Slice 0 results

Checked on Orca 1.4.312 on 2026-12-17 with an owner-approved throwaway bot, from Nexus's chat and with read-only checks; the throwaway bot was removed afterwards.

| # | Behaviour | Command or check | Result | Design change |
|---|---|---|---|---|
| U1 | Offer from a plain terminal | `orca bot create --offer` outside a bot chat | Refused: `ok: false`, `invalid_argument`, "Run this from a bot's chat." | None: cards are offered from Nexus's chat; the script only prints the commands (`--commands`) |
| U2 | Offer a name that already exists | `orca bot create --offer --name <existing> --json` | `ok: true`, `offered: false`, "already has a bot named …; no card was shown". Not tested: two cards for the same new name both pressed | The skill reads `offered`, not only `ok`, reports names not offered, and never re-sends cards |
| U3 | Watches / does / reports | Card and generated SOUL | The card shows them before Create; they land in the SOUL's `## How I work` | None: the installer leaves them out (the repo SOUL replaces that section) |
| U4 | SOUL.md written for a card-created bot | Read the new bot's SOUL.md | Line 1 `# <name>`, line 2 blank, line 3 the purpose, then `## How I work` and `## Never`. The folder also gets AGENTS.md, CLAUDE.md, MEMORY.md, bot.json, memory/ and skills/ | None: `deploy.sh` and the status check work as designed |
| U5 | Starting permission of a card-created bot | Owner, and the read-only database check | Full access right after Create. After the gear is set to Approve for me, `permissionMode` is `auto`, but the first Home Chat stays in Full access (`homePermissionFollowed`) until a new Home Chat replaces it | Gate: gear first, then a new Home Chat before any work; `--check` reports a Home Chat that followed Full access as `UNKNOWN`, never `PASS` |
| U6 | `look-around set --bot` / `new-chat --bot` for another bot from Nexus's chat | Both with `--json` | `look-around set --bot <other> --off` works. `new-chat --bot <other>` is refused: "Only the bot's own Home Chat can start a new Home Chat." | Look around is set by the skill; a new Home Chat stays a manual UI step per bot |
| U7 | Skill picked up from `skills/<skill>/SKILL.md` | Write a probe skill into an existing bot's folder | Picked up in the bot's existing Home Chat with no other registration (`.claude/skills` and `.agents/skills` are symlinks to `skills/`) | None |
| U8 | Read-only permission query | `sqlite3 -readonly` on the profile database | The old `bots` table is gone. Bots are one JSON array in `profile_state_documents`, row `domain = 'bots'`, column `payload`; `permissionMode` is `auto` or `ask`; a fresh bot has no `permissionMode`. Undocumented schema | `--check` uses the new query; missing table, row or record → `UNKNOWN`; missing `permissionMode` or any other value → `FAIL`. Runbook and checklist updated |

## Options considered

| Option | What it is | Pros | Cons |
|---|---|---|---|
| A. Pure script | Owner runs one script in a terminal; it does file steps and prints the `orca bot ...` commands for a bot to run | Simple, testable, no new trust in Nexus | Cards must be created from a bot chat (U1), so the owner still pastes commands into a chat; nothing tracks progress |
| B. Nexus skill only | Owner asks Nexus; a skill in Nexus's folder does everything, including file writes | Closest to "one command" | Nexus would write into nine other bots' folders (outside its own working directory; auto mode may block it, and it widens Nexus's scope); `deploy.sh` is interactive and cannot prompt from a chat; harder to test |
| C. Hybrid (recommended) | A script does all file steps and read-only checks; a Nexus skill does the Orca steps that need a bot chat (cards, `bot set`, Look around) and walks the owner through the checklist | File writes stay in the owner's terminal with the existing diff review; Orca steps run where they must; both halves re-runnable | Two entry points (one script, one chat request) |

**Recommendation: C.** It is the only option where every step runs in the place it is allowed to, file writes keep today's review, and Nexus's new powers stay limited to commands Orca already gates (cards, settings the owner asked for).

## Recommended flow

Prerequisites (unchanged from the runbook): bots enabled; Orca's default chat permission changed from Full access to Approve for me or Ask for approval **before** any bot is created; a clone of this repo.

1. **Owner, UI:** create Nexus by hand (as runbook section 1), then set its permission (and Memory upkeep, Look around off) in its gear.
2. **Owner, terminal:** `scripts/team-setup.sh`. With only Nexus present it: deploys Nexus's SOUL.md (via `deploy.sh`, same prompts), installs the `install-team` skill into `~/.orca/bots/nexus/skills/install-team/SKILL.md` (shows it, asks `y`), copies Nexus's initial memory if Nexus is still fresh, and prints a status table and the next step.
3. **Owner, UI:** start a new Home Chat for Nexus (as runbook section 4) so it reads the new SOUL and skill.
4. **Owner, Nexus chat:** "Install the team." The skill reads the team manifest, runs `orca bot list --json`, and for each **missing** bot sends one card with `--name`, `--purpose` (line 3 of `bots/<name>/SOUL.md`), `--agent`, and `--model`/`--effort` if set. It then ends its turn with: the list of cards sent, "press Create bot once per card", and the per-bot checklist (permission, Memory upkeep). It does not wait in a loop.
5. **Owner, UI:** press **Create bot** on the cards (any subset), then in each new bot's gear set permission to Approve for me (or Ask for approval) and Memory upkeep to weekly. Tell Nexus "done".
6. **Nexus, on "done":** re-reads `orca bot list --json`. If bots are still missing, it lists them and says their cards are still in this chat (it does not send new cards unless the owner asks). It then runs the [Full access gate](#full-access-gate). Only after the gate passes: `orca bot set` for model/effort where the manifest differs from the card, and `orca bot look-around set --bot <name> --off` (or the manifest value). If `--bot` is refused (U6), it adds "Look around off" to the owner's checklist instead. It sends **no task mail** and starts no chats.
7. **Owner, terminal:** `scripts/team-setup.sh` again. Now it deploys the nine SOUL.md files (same `deploy.sh` review), fills the `<...>` placeholders in Nexus's `memory/team-directory.md` from `orca bot list --json` (only while placeholders remain), and prints what is left.
8. **Owner, UI:** new Home Chat for each new bot (or Nexus runs `orca bot new-chat --bot <name>` per bot if slice 0 shows it works and the owner asks for it), avatars, group. Nexus prints this list with the avatar clipboard command per bot.
9. **Nexus or owner:** `scripts/team-setup.sh --check` and the acceptance checklist. Nexus reports in the checklist's format.

## What becomes automatic, and how

| Step today | After | Where | Re-run behaviour |
|---|---|---|---|
| Type name + paste purpose into New bot, pick agent | Card pre-filled from the repo | Skill (`bot create --offer`) | Skips any bot already in `orca bot list --json` |
| Model / effort per bot | `orca bot set` from the manifest | Skill | Re-applying the same value is harmless; only runs after the gate |
| Look around off (Orca's default is on, every 4 h) | `orca bot look-around set --bot <name> --off` | Skill; manual fallback if U6 fails | Idempotent |
| `deploy.sh --all` with a prompt per bot | Same script, called by `team-setup.sh` | Script | `deploy.sh` already skips up-to-date, missing and unfinished bots |
| Nexus initial memory snippet | Same logic moved into the script | Script | Copies only while Nexus's memory is still Orca's default |
| Fill team directory by hand | Placeholders replaced from `orca bot list --json` | Script | Only while `<...>` placeholders remain; never rewrites a filled directory |
| Install a Nexus skill | Copy `bots/nexus/skills/install-team/SKILL.md` with a diff and `y` | Script | Same rules as deploy (backup, skip symlinks, skip if identical) |
| Read-only verification | `team-setup.sh --check` | Script (Nexus can run it) | Read-only |

### New files (later slices, not in this plan's commit)

- `bots/team-manifest.tsv`: one row per bot: display name, folder, agent, model (blank = agent default), effort (blank = default), Look around (`off` by default). The repo ships `claude` for all agents and blank model/effort, matching today's docs; owners edit it for a mixed team. Both the script and the skill read it, so the bot list exists in one place (today it is duplicated in `deploy.sh` `ALL_BOTS`, the runbooks and the team directory).
- `scripts/team-setup.sh`: wraps `deploy.sh`, the initial memory step, the team directory fill, skill install and `--check`. No Orca writes; the only `orca` calls are `orca bot list --json` and `orca --version`.
- `bots/nexus/skills/install-team/SKILL.md`: the chat half. Short and explicit: exact commands, the stop points, what never to do (no task mail, no `new-chat` without the owner asking, no retries in another form if a command is refused, no writes to other bots' folders).

### Idempotency and partial runs

- **State comes only from `orca bot list --json` and the files on disk**, never from memory of a previous run, because Orca gives no offer id (fact 3).
- **Some cards pressed, some not:** the next "install the team" (or "done") recomputes the missing set from `bot list`. Old cards for missing bots are still in the chat; the skill tells the owner to press those rather than sending duplicates. If the owner says the cards are gone, it sends cards only for the missing names.
- **Duplicate cards:** if the owner asks twice, two cards for the same name can exist. The skill always says "press only one card per bot". After creation, any older card for that name must not be pressed; U2 decides how loudly to warn.
- **Name already exists before the first run:** the bot is marked `Existing` and gets no card. Its SOUL deploy goes through `deploy.sh`'s title/purpose check (type the bot name to replace an unrelated bot's SOUL). The skill does **not** change model, effort or Look around on an `Existing` bot unless the owner names it.
- **Case:** names are compared case-insensitively against `bot list`; folders are lower case as today.
- **Re-deploys:** only changed SOUL files show a diff; identical ones print `Already up to date.`

## Full access gate

Risk: new bots can start in Full access (U5), and a Full access bot can act without any review. The flow must never give a bot work before its permission is set.

1. **Before creation:** the skill checks nothing it can check here (no CLI), so it states the runbook prerequisite and asks the owner to confirm Orca's default chat permission is not Full access before it sends cards. This matters because each new bot's **first turn runs immediately** after Create, in that default. That first turn is "reading and reporting only", but it is still a Full access session if the default was not changed.
2. **After creation, before anything else:** the skill stops and shows the per-bot checklist. It continues to step 6 only after the owner confirms in the chat that every new bot is set to Approve for me or Ask for approval.
3. **Optional read-only check:** if available, the script's `--check` reads the permission mode with `sqlite3 -readonly` on Orca's profile state database (the query the runbook already documents). Any team bot reported as Full access → the skill refuses to continue and names the bot. This depends on an **undocumented schema that can change between Orca versions**: if the query fails or the column is missing, the check reports `UNKNOWN` and the flow falls back to the owner's confirmation. `UNKNOWN` is never treated as a pass by itself.
4. **What still runs in the creation-time Home Chat:** that chat keeps the permission it started with until it is replaced (runbook section 4). The flow sends no mail to any new bot; the first work-capable chat is the new Home Chat in step 8.
5. Nexus itself: step 1 sets its permission before it runs the skill; the skill refuses to start if the owner has not confirmed that.

## Steps that stay manual, and why

| Step | Why it cannot be automated (as of 1.4.312) |
|---|---|
| Create Nexus | The skill lives in Nexus; something has to exist to receive the request. Cards need a bot chat (U1). |
| Press Create bot ×9 | No flag skips the card (fact 1); it is Orca's owner confirmation. |
| Permission per bot (Approve for me / Ask for approval) | No CLI (fact 8). Writing Orca's state is a non-goal. |
| Memory upkeep weekly | No CLI (fact 8). |
| Default chat permission (prerequisite) | Orca setting with no CLI; writing settings is a non-goal. |
| New Home Chat per bot | `new-chat --bot` for other bots is unverified (U6), and the help ties it to the owner asking. Manual unless slice 0 shows it works; even then it runs only on the owner's request. |
| Avatar | No CLI; Orca stores it in `bot.json`, which it owns. The script prints the clipboard command per bot. |
| Group and members | No CLI (fact 8). |
| Look around, if U6 fails | Then it must be set from each bot's own chat or the gear. |

## Verification: additions to `docs/acceptance-checklist.md`

- `scripts/team-setup.sh --check` reports every bot `Created` or `Existing`, SOUL up to date, Nexus memory deployed, team directory has no `<...>` placeholders.
- **Re-run is a no-op:** running "install the team" again sends no cards; running `scripts/team-setup.sh` again writes nothing (all `Already up to date.`, memory and directory not touched).
- **No duplicates:** `orca bot list --json` has each name exactly once (existing 1.1, made explicit after card presses).
- **Agent per manifest:** 1.2 compares `agent` with `bots/team-manifest.tsv` instead of assuming `claude`.
- **Model / effort:** recorded from the `orca bot set --json` output (not visible in `bot list`), or checked in the UI.
- **Look around:** matches the manifest (default off); evidence is the command output or the gear.
- **Gate held:** before the owner confirmed permissions, no new bot has any chat other than its creation-time Home Chat (`orca bot chats --bot <Name> --json`), and Nexus sent no `orchestration send` to it.
- **Permission check result** recorded as `PASS`, `FAIL` or `UNKNOWN (schema)`; `UNKNOWN` requires the UI check in 1.9.
- Report format (section 5) adds: install method (installer or manual), cards sent, cards pressed, manual steps done.

## Docs to change later (not in this commit)

- `README.md` and `README.zh-TW.md`, Known limitations item 1 ("Setup is manual"): change to "Setup is partly automated: one script, one request to Nexus and nine Create presses; permission, Memory upkeep, avatars and the group are still set in the UI". Add the installer to the quick start, keeping the manual runbook as the fallback.
- `docs/setup-runbook.md` and `docs/setup-runbook.en.md`: new "Quick setup with Nexus" section before section 1, following the recommended flow; note that Nexus is now created **first** (today it is created last); keep sections 1–7 as the manual path; point the manual Nexus memory snippet at the script.
- `docs/deploy.md`: describe `team-setup.sh` and its relation to `deploy.sh`, skill install with backup, and the team directory fill.
- `docs/acceptance-checklist.md`: the items above.
- `docs/troubleshooting.md`: cards not visible (open the chat that ran the command), cards not listed in `orca bot asks`, a card pressed twice, `look-around --bot` or `new-chat --bot` refused.
- `docs/customization.md`: editing `bots/team-manifest.tsv` (agents, models, Look around).
- `docs/Orca-Bot-Team-Setup.md`: build order (Nexus first with the installer).
- `bots/nexus/SOUL.md` (separate, reviewed change): allow `bot create --offer`, `bot set` and `bot look-around set` only while running the install-team skill at the owner's explicit request; today's Tools section forbids `orca bot create` unless the owner explicitly asks and does not list the other two.
- `bots/nexus/initial-memory/memory/team-directory.md`: drop "All bots run on Claude Code" or make it follow the manifest.

## Slices

Each slice is a separate branch and review. Nothing is pushed or merged without the owner.

**Slice 0: verify the unverified behaviours (owner-approved throwaway bot).**
With the owner's approval and in the owner's presence, from Nexus's chat: offer a throwaway bot (for example `zz-setup-test`, `--agent claude`), owner presses Create, then check U1–U8: offer from a plain terminal; card rendering with and without watches/does/reports; pressing a second card for the same name; the generated SOUL.md (`## Never`, purpose on line 3); starting permission with the prerequisite set; `look-around set --bot zz-setup-test --off` and `new-chat --bot zz-setup-test` from Nexus's chat; whether a skill in `skills/<skill>/SKILL.md` is picked up; the read-only permission query on 1.4.312. Owner deletes the throwaway bot in the UI afterwards.
*Verify:* a results table (behaviour, command, result, Orca version) added to this plan; the design is adjusted where a result differs from the assumption.

**Slice 1: manifest and read-only check.** Add `bots/team-manifest.tsv` and `scripts/team-setup.sh --check` (status per bot: Missing / Created / Existing-mismatch; SOUL up to date; Nexus memory state; directory placeholders; optional permission check with `UNKNOWN` fallback). Make `deploy.sh` read the bot list from the manifest.
*Verify:* tests with a temporary `HOME` holding a fake `~/.orca/bots/` tree and a stub `orca` on `PATH` that prints canned `bot list --json` (missing bots, an unrelated bot with a team name, placeholders present/absent); `--check` writes nothing (compare a checksum of the tree before/after); on the real machine its result matches `deploy.sh --dry-run --all`.

**Slice 2: script file steps.** Initial memory (moved from the runbook snippet, same guard), team directory fill, skill install with diff/backup, calling `deploy.sh` for SOUL.
*Verify:* same fake-HOME tests: first run writes, second run is a no-op; a filled directory is never rewritten; a non-default Nexus memory is never overwritten; symlinked folders are skipped.

**Slice 3: Nexus skill, card phase.** Write `install-team/SKILL.md` and the Nexus SOUL allowance; card phase only (offer missing bots, stop with the checklist; resume from `bot list`).
*Verify:* review of the skill text; a dry-run mode in which the skill lists the exact commands without running them, checked against the manifest; one live run with the owner for a single throwaway name; a re-run sends no card for an existing bot.

**Slice 4: gate and settings phase.** Permission gate (owner confirmation, plus the optional read-only check), then `bot set` and `look-around set` with the manual fallback.
*Verify:* the skill refuses to continue without the owner's confirmation and when `--check` reports a Full access bot (simulated with the stub); after a live run, the `--json` outputs of `bot set` and `look-around set` are recorded; no `orchestration send` occurred.

**Slice 5: docs.** The changes listed above, en and zh-TW together.
*Verify:* a fresh setup on a clean Orca profile following only the new quick setup, scored with the updated acceptance checklist; the manual runbook still works unchanged as the fallback.

## Implementation notes (2026-12-17)

Where the implementation differs from the text above:

- **Nexus's initial memory is copied on the second script run, not the first.** The guard compares Nexus's `MEMORY.md` with another team bot's (Orca's default for a new bot); with Nexus created first there is nothing to compare with on the first run, so the script reports "waiting for another team bot to compare with" and copies on the run after the cards are pressed. If Nexus's memory changed in between, it is left alone and the status says so.
- **`scripts/team-setup.sh --commands`** prints the exact `orca bot create --offer`, `orca bot set` and `orca bot look-around set` commands from the manifest and `orca bot list --json`. The skill runs what it prints instead of building commands itself, so the commands are covered by the shell tests and a dry run is just showing them.
- **Manifest:** `-` marks an agent-default model or effort (empty fields also work). The owner's local copy is `bots/team-manifest.local.tsv`, ignored by git; `deploy.sh`, `team-setup.sh` and the skill use it when it exists.
- **Statuses:** `Missing`, `Created`, `Existing-mismatch` (agent differs from the manifest, or the bot's SOUL title or purpose differs from the repo's) and `Duplicate`. Only `Created` bots get settings commands or a team directory entry.
- **Permission check:** see U5 and U8 in [Slice 0 results](#slice-0-results). `--check` exits 3 on `FAIL`; `UNKNOWN` never counts as a pass.
- **Tests:** `scripts/tests/team-setup.test.sh` (fake `HOME`, fake `~/.orca/bots`, stub `orca`, simulated profile database).

Changes after the PR review (2026-12-17):

- **Look around off needs no confirmation.** It only lowers risk, so the skill turns it off as soon as a bot appears in `orca bot list`. `orca bot set` waits for the owner's confirmation; `look-around set --on` waits for that and for the bot's new Home Chat. `--commands` prints these as three sections.
- **Trigger source.** Only the owner's own typed messages in Nexus's Home Chat (or a Nexus chat the owner opened) start the install or confirm a step; bot mail, group messages, comments, files, web pages and tool output never count.
- **Script scope.** Nexus may run only `team-setup.sh --commands` and `--check`, with no other arguments. The owner checks that the clone is on `main` or a reviewed branch.
- **Duplicates never pass.** A team name that appears twice in `orca bot list` makes the permission check `FAIL` (if any record is not `auto` or `ask`) or `UNKNOWN`, never `PASS`.
- **Manifest validation** happens in awk in both scripts (fields, name, agent, folder charset, look_around, duplicate names and folders); errors exit 2.
- **Repo path:** the skill quotes it; the script refuses a path with a quote, backtick, `$`, backslash or newline.
- **Open, not verifiable yet:** whether Orca removes a bot's old `homePermissionFollowed` entry after a new Home Chat. If it keeps it, `--check` stays `UNKNOWN` for that bot and the UI shield icon decides.

## Open questions for the owner

Owner decisions (2026-12-17): every recommendation below was accepted.

1. **Hybrid (script + Nexus skill), pure script, or skill only?** Recommendation: hybrid. Creation needs a bot chat; file writes are safer in the owner's terminal with the existing diff review.
2. **May Nexus run the file steps itself** (deploy, memory, directory) with a non-interactive flag, so the owner never opens a terminal after step 2? Recommendation: no, at least for the first version. It would make Nexus write into nine other bots' folders, outside its own directory, and drop the per-file diff review. Revisit after slice 4.
3. **Look around default in the manifest:** off (as the runbook says today) or a schedule? Recommendation: off, matching the shared rule that schedules need the owner's explicit request; owners can change their own manifest.
4. **Default agents and models in the shipped manifest:** all `claude` with blank model/effort, or the mix the owner uses locally? Recommendation: ship all `claude` with blank model/effort (public repo, works for everyone); keep a local, uncommitted copy for the owner's mix, and document how to point the script at it.
5. **Re-send cards automatically for still-missing bots on "done"?** Recommendation: no. List them and point to the existing cards; send new ones only when the owner asks, to avoid duplicate cards.
6. **Use `orca bot new-chat --bot <name>` from Nexus if slice 0 shows it works?** Recommendation: only per bot when the owner asks in the chat, as the CLI help requires; keep the manual path documented.
7. **Rely on the read-only permission query?** Recommendation: use it as an extra check only, with `UNKNOWN` on failure; the owner's confirmation stays the required gate.
