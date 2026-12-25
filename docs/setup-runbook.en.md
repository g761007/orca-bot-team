# Setup runbook (condensed)

A condensed English version of [`setup-runbook.md`](setup-runbook.md) (Traditional Chinese), which has more detail. Both were last tested on Orca 1.4.301 on macOS with Orca's Traditional Chinese UI, with the ten bots of the core team. Optional bots are in [Add-on bots](#add-on-bots) at the end. The English UI labels below were checked against the Orca 1.4.302 source code, not in the running English UI. Use what your Orca shows.

You create the bots, change their settings and make the group in the Orca UI; the CLI deploys files and checks the result. On 1.4.301 the sidebar collapses Bots into a row of avatars, so click **Bots** to expand it first.

There are two ways to set up the team:

- [Quick setup with Nexus](#quick-setup-with-nexus): create Nexus by hand, run one script, ask Nexus to install the team, press nine Create bot cards and work through a short checklist. Tested with shell tests and a throwaway bot on Orca 1.4.312; a full run on a fresh Orca profile has not been done yet.
- The manual path, sections 1–7 below: create and configure the ten bots → deploy SOUL.md → Nexus's initial memory → new Home Chat → avatars → group → verify. It is also the fallback when a quick-setup step does not work.

## Prerequisites

- **Settings → Bots → Enable bots** is on.
- None of `~/.orca/bots/<name>/` exists for the ten names below. If one does, a bot with that name already exists: stop and check it; do not overwrite it.
- A clone of this repository. Run every command below from its root.
- **Required:** before you create any bot, change Orca's default chat permission from Full access to Approve for me or Ask for approval. Each bot's first Home Chat uses the chat default, and step 4 runs `orca bot new-chat` in that chat; without this change, both run in Full access. The default also applies to other new chats you open in Orca. In Orca 1.4.302 it is under **Settings → Agents → Permissions** (1.4.302 from the source code, not yet checked in the UI); in other versions, use what your Orca shows.

## Permission default and risks

**Permission default: all ten bots use Approve for me (Claude Code's auto mode).**

- **Risks:** auto mode is a classifier, not a sandbox. Reads (by default even of files outside the working directory), and file edits inside the chat's own folder, are approved without review; for a bot's chat that folder is `~/.orca/bots/<name>`, including its SOUL.md and memory. Other actions go to the classifier, which blocks what it judges risky, but it is not told which bots are meant to be read-only. So the read-only roles are read-only only because of their SOUL rules. When Orca wakes a bot, it also adds extra working directories with --add-dir: the agent-session-attachments folder shared by all bots, the chat's chat-scratch folder and the bot's bot-linked-skills folder. The official docs say files in additional directories follow the same permission rules as the original working directory, so in auto mode any bot may rewrite other chats' attachments in the shared folder without review. Builder and the other writing roles will not show a tool prompt before changing files; only their SOUL rule makes them confirm the plan in the chat first. Bots inherit your global Claude Code MCP servers and plugins, and whatever `gh`, cloud CLIs, `ssh` and other tools in your shell are signed in to.
- **Use it only if:** this environment has no production credentials; `gh` is signed out or has read-only access; your global Claude Code MCP servers and plugins can't write to accounts or systems you care about (messaging, email, cloud, publishing), and `ssh` can't reach hosts that matter; and you use the bots only on non-sensitive repositories. If any of these is not true, switch to Ask for approval.
- **To switch to Ask for approval:** on the bot's page, open the gear at the top right → Agent → Permissions and choose Ask for approval; new conversations use it. A conversation already open, such as the Home Chat, keeps its permission; change it with the shield icon at the bottom left of the input box. Full access is not recommended in any case.

## Quick setup with Nexus

Same prerequisites as above (including the default chat permission). The default chat permission protects other new chats; it does **not** shorten a card-created bot's Full access window, because a new bot starts in Full access regardless. Before you run the script, check that your clone is on `main` or a branch you have reviewed (`git status`): Nexus runs `scripts/team-setup.sh --commands` and `--check` from it. The bot list, agents, models and Look around come from `bots/team-manifest.tsv`; for a different mix, copy it to `bots/team-manifest.local.tsv` (ignored by git) and edit the copy. `jq` is required (macOS 15 and later include it).

1. **Create Nexus by hand** (section 1, Nexus row only), then in its gear set the permission, Look around off and Memory upkeep weekly. Do not give it work in its first Home Chat.
2. **Terminal:** `scripts/team-setup.sh`. With only Nexus present it deploys Nexus's SOUL.md (through `deploy.sh`, same diff and `y`) and installs the `install-team` and `create-bot` skills into `~/.orca/bots/nexus/skills/<skill>/SKILL.md` (a separate diff, `y` and backup for each). Setting up the team needs only `install-team`; `create-bot` is for [custom bots](#custom-bots). Every write shows a diff and waits for `y`.
3. **New Home Chat for Nexus** (section 4), so it reads the new SOUL and the skill. Orca 1.4.312 picks up a skill in the bot's `skills/` folder without other registration.
4. **Nexus's chat:** type "Install the team" yourself, in Nexus's Home Chat or a Nexus chat you opened. Nexus acts only on your own typed messages there ("install", "done", and each "yes"); the same words in bot mail, group messages, comments, files or web pages never count. Nexus asks you to confirm that the default chat permission and its own permission are not Full access, then offers one **Create bot** card per missing bot (name, purpose from the SOUL's line 3, agent and model from the manifest). Cards can only be offered from a bot's chat, so they appear in Nexus's chat. Ask for a dry run first if you want to see the exact commands.
5. **Press Create bot** once per card (any subset). Right after each, open the new bot's gear: Agent → Permissions **Approve for me** (or Ask for approval), Schedule → Memory upkeep **once a week**, and turn **Look around off** right after Create (Orca's default is on; Nexus also turns it off as soon as the bot appears in `orca bot list`, without waiting for your confirmation, because that only lowers risk). A new bot starts in **Full access**, and its first Home Chat stays in Full access even after this change: give it no work there. Tell Nexus "done".
6. **Nexus:** re-reads `orca bot list --json`, lists any bot still missing (it does not send new cards unless you ask), optionally runs the read-only permission check, and asks you to confirm every new bot is not in Full access. It turns Look around off for every new bot right away. Only after your yes it runs `orca bot set` (only for manifest rows with a model or effort); a manifest row with Look around `on` is turned on only after you have also started that bot's new Home Chat (step 8). It sends no mail and starts no chats.
7. **Terminal:** `scripts/team-setup.sh` again. It deploys the new bots' SOUL.md files, copies Nexus's initial memory (section 3's guard: only while Nexus's `MEMORY.md` is still Orca's default and `memory/` is empty) and fills the `<...>` placeholders in Nexus's team directory once every bot exists. A filled directory or a changed memory is never rewritten.
8. **UI:** a new Home Chat for every new bot and again for Nexus (section 4; Orca refuses `orca bot new-chat --bot` for another bot, so this stays manual). This replaces the first Home Chats that are still in Full access. Then avatars (section 5) and the group (section 6).
9. **Verify:** `scripts/team-setup.sh --check` and the [acceptance checklist](acceptance-checklist.md) (Traditional Chinese).

`scripts/team-setup.sh --check` writes nothing. It prints each bot's status (`Missing`, `Created`, `Existing-mismatch` for an unrelated bot with a team name or a different agent, `Duplicate`), whether its SOUL.md is up to date, the state of Nexus's two skills, memory and team directory, and an optional read-only permission check (`PASS`, `FAIL` or `UNKNOWN`; see section 7). Exit code 0: complete; 1: something is missing; 3: a bot is not in Approve for me or Ask for approval. More: [`deploy.md`](deploy.md) (Traditional Chinese).

<a id="1-create-and-configure-the-twelve-bots"></a><!-- Old anchor, linked from the 1.2.0 changelog. -->

## 1. Create and configure the ten bots

Create the nine specialists first and Nexus last:

| Order | Bot | Folder | Agent | SOUL source |
|---|---|---|---|---|
| 1 | Nova | `nova` | Claude Code | `bots/nova/SOUL.md` |
| 2 | Atlas | `atlas` | Claude Code | `bots/atlas/SOUL.md` |
| 3 | Muse | `muse` | Claude Code | `bots/muse/SOUL.md` |
| 4 | Scout | `scout` | Claude Code | `bots/scout/SOUL.md` |
| 5 | Builder | `builder` | Claude Code | `bots/builder/SOUL.md` |
| 6 | Critic | `critic` | Claude Code | `bots/critic/SOUL.md` |
| 7 | Sentinel | `sentinel` | Claude Code | `bots/sentinel/SOUL.md` |
| 8 | Librarian | `librarian` | Claude Code | `bots/librarian/SOUL.md` |
| 9 | Watchdog | `watchdog` | Claude Code | `bots/watchdog/SOUL.md` |
| 10 | Nexus | `nexus` | Claude Code | `bots/nexus/SOUL.md` |

For each bot:

1. In the sidebar, click **+** (New bot or group) on the **Bots** header → **New bot**.
2. **Name**: the bot's name, for example `Nova`.
3. **Identity** (the placeholder reads "Who it is and what it does"): paste line 3 of `bots/<name>/SOUL.md`, the purpose summary. Orca writes this text into the bot's SOUL.md.
4. **Host**: this Mac. **Agent**: **Chat default**, which is Claude Code.
5. Click **Create**. The bot greets you in its Home Chat, which uses the chat default permission. Do not give it work in this chat; step 4 replaces it.
6. Right away, open the gear at the top right of the bot's page and set:

| Setting | Value |
|---|---|
| Agent → Permissions | **Approve for me**. Up to 1.4.301 the default shows as "Same as chats". From 1.4.302 that option is gone: the option marked **Default** is the setting in **Settings → Agents → Permissions** (1.4.302 from the source code, not yet checked in the UI). Either way, the default is Full access if you skipped the prerequisite. See [Permission default and risks](#permission-default-and-risks) |
| Schedule → Look around | **Off** (on by default, every 4 hours) |
| Schedule → **Memory upkeep** → **How often** | **Once a week, after 3 AM**; the row then shows "Weekly" (nightly by default) |
| Access → Who can ask | Only you (default) |
| Access → Connectors | None (default) |
| Project → Bound project | None (standalone) (default) |

The bot's permission applies to new chats only. The Home Chat from item 5 keeps its permission until step 4 replaces it.

## 2. Deploy SOUL.md

Wait until Orca has written the bot's own SOUL.md (it contains `## Never`), then replace it with this repository's version:

```sh
scripts/deploy.sh --all
```

The script skips bots that don't exist yet, bots whose SOUL.md Orca hasn't finished, and bots whose folder or SOUL.md is a symlink. For each bot it shows a diff, writes only after you type `y`, and keeps the previous file as `SOUL.md.bak-<timestamp>`. If the existing SOUL.md has a different title or purpose summary, it warns and asks you to type the bot name instead. Details: [`deploy.md`](deploy.md) (Traditional Chinese).

## 3. Nexus's initial memory

`scripts/team-setup.sh` does this step and the team directory below with the same guard, after a diff and a `y`. The commands here are the manual version.

Do this once, when you create Nexus; after that, Nexus keeps its own memory and the repository never overwrites it. Run the commands below from the repository root. They copy only if Nexus's `MEMORY.md` is still Orca's default (the same as a freshly created Atlas) and its `memory/` is empty. `<YYYY-MM-DD>` in `MEMORY.md` becomes today's date; the new `MEMORY.md` is written to a temporary file and replaces the old one only after `memory/` is copied too. If nothing is copied, the commands say why and leave `MEMORY.md` as it was:

```sh
N="$HOME/.orca/bots/nexus"
if [ ! -f bots/nexus/initial-memory/MEMORY.md ]; then
  echo 'Not copied: bots/nexus/initial-memory/MEMORY.md not found. Run this from the repo root.'
elif cmp -s "$N/MEMORY.md" "$HOME/.orca/bots/atlas/MEMORY.md" && [ -z "$(ls -A "$N/memory")" ]; then
  if sed "s/<YYYY-MM-DD>/$(date +%F)/" bots/nexus/initial-memory/MEMORY.md > "$N/MEMORY.md.tmp" &&
    cp bots/nexus/initial-memory/memory/*.md "$N/memory/" &&
    mv "$N/MEMORY.md.tmp" "$N/MEMORY.md"; then
    echo 'Copied the Nexus initial memory.'
  else
    rm -f "$N/MEMORY.md.tmp"
    echo 'Copy failed; MEMORY.md was not changed. Compare ~/.orca/bots/nexus with bots/nexus/initial-memory before retrying.'
  fi
else
  echo 'Not copied: Nexus MEMORY.md differs from a new bot default (Atlas), or memory/ is not empty.'
fi
```

If it prints `Not copied: Nexus MEMORY.md differs ...`, look at `$N/MEMORY.md` and `$N/memory/` first. If Atlas's `MEMORY.md` has changed, compare with another bot that is newly created and unused.

Then fill in the team directory. List the ten bots' names and IDs (this needs `jq`; without it, read the output of `orca bot list --json`):

```sh
orca bot list --json | jq -r '.result.bots[] | "\(.name)\t\(.id)"'
```

Replace the `<...>` placeholders in `$N/memory/team-directory.md` (date, Orca version and each bot ID) with the real values. Bot IDs change when a bot is recreated.

Line 5 of `MEMORY.md` is a `[to-do]` until the team directory is filled in. When you start Nexus's new Home Chat in step 4, you can ask it to check the directory against `orca bot list --json` and turn that line into a confirmed fact. Lines 7–10 are the author's working preferences; replace them with yours (see [`customization.md`](customization.md), Traditional Chinese).

## 4. Start a new Home Chat

The Home Chat from step 1 runs with Orca's short SOUL and the permission it started with, and an open chat may not reload SOUL.md. After deploying, do this for each bot:

1. In the bot's Home Chat, ask it to start a new one, for example "Please start a new Home Chat". The bot runs `orca bot new-chat`: the current chat ends (it stays in history) and a new Home Chat reads SOUL.md and MEMORY.md again.
2. In the new Home Chat, check that the shield icon at the bottom left of the input box matches the bot's permission: a checked shield for Approve for me, a hand for Ask for approval. If it doesn't, switch it with the icon; the change applies from the next message.

Start Nexus's new Home Chat only after step 3 is complete.

## 5. Avatars

1. Copy `bots/<name>/avatar.png` to the clipboard:

   ```sh
   osascript -e 'set the clipboard to (read (POSIX file "'"$PWD"'/bots/nexus/avatar.png") as «class PNGf»)'
   ```

2. On the bot's page, open the gear → click the avatar at the top of the settings page → once the panel is open, press ⌘V. You can also drag the file onto the panel.
3. Check that `avatar` in `~/.orca/bots/<name>/bot.json` is now `upload:…` and that `avatar.png` appears in the folder (Orca saves it at 512×512).

Make sure the avatar panel is really open before you paste: if focus is elsewhere, ⌘V may paste the image into an editor or file browser.

## 6. Group

**+** → **New group** → name it `Product & Engineering Team`, select all ten bots → **Create**. The group's only setting is its members: open the group → gear (**Group settings…**) at the top right → **Manage members** → select or clear → **Save**.

There is no CLI for groups. To check from the command line, query Orca's database read-only; never open the live database in write mode:

```sh
sqlite3 -readonly "$HOME/Library/Application Support/orca/orchestration.db" 'SELECT * FROM bot_groups;'
```

## 7. Verify

```sh
orca bot list --json          # names, agent=claude, purpose summaries
orca automations list --json  # 0 automations
```

In the UI, check each bot's gear: the permission is Approve for me (or Ask for approval, if you switched), Look around is off and Memory upkeep shows Weekly. The Home Chat's shield icon is a checked shield (Approve for me) or a hand (Ask for approval).

To check from the command line, `scripts/team-setup.sh --check` reads Orca's profile database read-only. This is an undocumented schema, checked on Orca 1.4.312, and may change in any version; when it does, the check reports `UNKNOWN`, and `UNKNOWN` is never a pass: check the gear instead. The query it uses:

```sh
sqlite3 -readonly "$HOME/Library/Application Support/orca/profiles/local-default/profile-state.db" \
  "SELECT payload FROM profile_state_documents WHERE domain = 'bots';"
```

The result is one JSON array with a record per bot. A bot name that appears twice in `orca bot list` never gives `PASS`. `permissionMode` is `auto` (Approve for me) or `ask` (Ask for approval); a bot whose permission was never set in its gear has no `permissionMode` and is in Full access. `homePermissionFollowed` maps Home Chat IDs to the permission each started with: `full-access` there means that Home Chat is still in Full access until a new Home Chat replaces it. Open, not yet verified: whether Orca removes the old entry after a new Home Chat. If it keeps it, `--check` stays `UNKNOWN` for that bot; then the shield icon in the UI decides. Use another profile folder if yours is not `local-default`, and never open the database in write mode.

For the full checks, behavior tests and report format, see [`acceptance-checklist.md`](acceptance-checklist.md) (Traditional Chinese).

## Add-on bots

Add-on bots are optional bots for one kind of project, such as Pixel (game art), Balance (game balance and systems) and Echo (game sound and music). They are not part of the ten and are not installed by default. The full list, what each one covers and how to add your own to the repository are in [`add-on-bots.md`](add-on-bots.md) (Traditional Chinese). The author created Pixel and Balance by hand and Echo with the [custom bot](#custom-bots) steps; you install all three the same way, through the manifest. None of their behavior checks has been run. The install steps below are covered by shell tests with a fake home folder only and have not been run from start to finish in Orca.

1. Copy `bots/team-manifest.tsv` to `bots/team-manifest.local.tsv` (ignored by git) and remove the leading `#` from the bot's row in the copy. If you already have a local copy, add the row there. The scripts read only the local copy when it exists.
2. Create the bot: ask Nexus to install the team again, which offers a card only for bots that are missing, or create it by hand as in [section 1](#1-create-and-configure-the-ten-bots). A new bot starts in Full access, so set its permission, Look around off and weekly Memory upkeep right away.
3. Run `scripts/team-setup.sh`, or `scripts/deploy.sh <folder>` for the SOUL file only.
4. Add the bot's row to the table in `~/.orca/bots/nexus/memory/team-directory.md`; [`add-on-bots.md`](add-on-bots.md) has the rows to copy. Replace its `<...-bot-id>` placeholder with the ID from `orca bot list --json`, or run `scripts/team-setup.sh` again to fill it in after a diff and a `y`. The script never adds a row by itself, and `--check` says `filled` even when a row is missing.
5. Start a new Home Chat for the bot (section 4), then add its avatar (section 5) and add it to the group (section 6).
6. Run its behavior check from the [acceptance checklist](acceptance-checklist.md) (Traditional Chinese).

### Custom bots

Nexus can help you make an add-on bot of your own, which stays on your computer. The script is covered by shell tests with a fake home folder. A real card and the terminal file steps were used once, to make Echo. The whole flow, with Nexus following every step of the skill, has not been run end to end.

1. Install the `create-bot` skill: run `scripts/team-setup.sh`, answer `y` after its diff, and start a new Home Chat for Nexus.
2. In Nexus's Home Chat, or a Nexus chat you opened, type for example "I want a bot that writes our release notes". Nexus acts only on messages you type there yourself. It says so if an existing bot already covers the job; otherwise it asks a few questions and shows you a draft SOUL.md. The default is a bot that only reads and reports.
3. Check the purpose line, which Nexus shows on its own. **It takes effect as soon as you press Create bot**, before the terminal step, and the bot's first turn runs in Full access. It should only say what the bot is and does (at most 400 characters); do not approve instructions, commands, URLs or paths there. Approve the draft, compare the purpose on the card with that line, then press **Create bot** once and leave the name and purpose on the card as they are. Set the new bot's permission, Look around off and weekly Memory upkeep right away, because it starts in Full access. Tell Nexus "done" and answer its permission question.
4. In a terminal, run `scripts/custom-bot.sh <folder>`. It shows the whole draft and one new manifest row, and writes only after `y`. The first run also creates `custom-bots/.gitignore`. Then `scripts/deploy.sh` shows the change to the installed SOUL.md and asks again. A bot wrote the draft, so read all of it.
5. Start a new Home Chat for the bot and tell Nexus "done". Nexus adds the bot to its team directory and gives you behavior checks to try.

Your bot is saved in `custom-bots/<folder>/` and in `bots/team-manifest.local.tsv`. Git ignores both, so `git pull` keeps working and they are not backed up for you; `git clean -fdx` deletes them. `custom-bots/.gitignore` (one line, `*`) keeps your bots out of commits on branches without that ignore rule. Do not put passwords, keys, tokens, personal data or private project names in a SOUL.md. `scripts/deploy.sh --all` and `scripts/team-setup.sh --check` cover the bot, and `--check` marks every bot whose text comes from `custom-bots/`.

A custom bot can never replace a core bot, one that `bots/team-manifest.tsv` enables: if `custom-bots/` has a folder with that name, the scripts stop when they reach that bot and use neither text. If a later version adds a core bot with your bot's name, move `custom-bots/<folder>/` out of the clone, remove its row from `bots/team-manifest.local.tsv`, and ask Nexus to create your bot again under another name. Your bot in Orca is not changed. If a bundled add-on bot has the same name, yours is used, but `scripts/deploy.sh` warns and asks for the bot's name instead of `y`.

The script treats the draft as untrusted input. It refuses symlinks, folder names other than `a-z`, `0-9` and `-`, characters that can hide text on a terminal, and any change to the shared rules, the first `## Never` line or the paragraph about working with Nexus. It writes exactly the text it showed, and it asks nothing if it cannot show the text. It does not judge what the draft says. More detail, and how to change or remove a custom bot: [`add-on-bots.md`](add-on-bots.md#自訂-bot) (Traditional Chinese).
