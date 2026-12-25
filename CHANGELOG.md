# Changelog

Notable changes to this template. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and version numbers follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html), adapted to a template:

- **Major:** you have to set up the team again.
- **Minor:** new bots or features.
- **Patch:** wording and small fixes.

Pulling a new version does not change the bots you already installed. The **Upgrading** part of each version says what to do. Versions 1.0.0 and 1.1.0 were numbered afterwards, so their files do not include this changelog.

## [Unreleased]

## [1.4.0] - 2026-12-25

A third add-on bot for game projects: Echo, for sound and music.

### Added

- **Echo**, an add-on bot for game projects: a sound and music designer that plans, sources, makes and edits sound effects and music, and checks every file for loudness, looping and license. It cannot hear. It only measures, and you decide what sounds good. Like Pixel and Balance, it is not installed by default ([docs/add-on-bots.md](docs/add-on-bots.md), Traditional Chinese).

### Changed

- If you install Echo, give it all sound work, including the sound list. Pixel's SOUL file has not changed, so without Echo, Pixel can still prepare a sound list.

### Upgrading

From 1.3.0: the bots you installed do not need a new deploy. No other SOUL file changed. No script or Nexus skill changed. From 1.2.0 or earlier, do the 1.3.0 upgrade steps first.

To install Echo when you have no custom bot with that name, follow the [steps for add-on bots](docs/setup-runbook.en.md#add-on-bots). If you have your own `bots/team-manifest.local.tsv`, add the Echo row from `bots/team-manifest.tsv` to it without the leading `#`. Keep the tabs between the fields.

**If you already have a custom bot named Echo** in `custom-bots/echo/`, updating does not change it. The scripts keep using your text, and `scripts/team-setup.sh --check` shows `(custom-bots/echo, not bots/echo)`. When your text differs from the installed one, `scripts/deploy.sh` asks for the bot's name instead of `y`. To keep your bot, do nothing. To use the bundled one instead:

1. Move the whole `custom-bots/echo/` folder out of the clone. Keep the Echo row in `bots/team-manifest.local.tsv`, and do not add a second one.
2. Run `scripts/deploy.sh echo`. If it says `Already up to date.`, the texts are the same and there is nothing to reinstall. Otherwise it shows the difference and asks for `y`, or for the bot's name (`echo`) if the title or purpose line differs. Any other answer changes nothing. **Deploying replaces the whole `SOUL.md`**; the old file stays next to it as `SOUL.md.bak-<timestamp>`. After a deploy, start a new Home Chat with Echo.
3. Run `scripts/team-setup.sh --check`. Echo's line no longer mentions `custom-bots/echo`.

### Known limitations

- A real Create bot card and the terminal file steps of the custom bot flow were used once, to make Echo. The whole flow, following every step of the skill, has not been run end to end.
- Installing Echo through the manifest, and switching from a custom Echo to the bundled one, are covered by shell tests only. Echo's behavior check in the acceptance checklist has not been run.
- The limits of the core team setup listed under 1.3.0 still apply.

## [1.3.0] - 2026-12-24

The core team is ten bots again. Bots for one kind of project are now optional add-on bots. Nexus can now also help you create a bot of your own.

### Added

- **Add-on bots:** optional bots, each made for one kind of project. They follow the same shared rules and Nexus coordinates them, but they are not counted in the team and not installed by default. [docs/add-on-bots.md](docs/add-on-bots.md) (Traditional Chinese) lists them and explains how to install one or add a new one; the English runbook has [condensed steps](docs/setup-runbook.en.md#add-on-bots).
- **Custom bots with Nexus's help:** tell Nexus "I want a bot that does X". A new `create-bot` skill checks for an existing bot first, asks a few questions, drafts the SOUL file and offers one Create bot card after you approve the text ([steps](docs/setup-runbook.en.md#custom-bots)).
- `scripts/custom-bot.sh` installs that draft. It treats the draft as untrusted input, shows all of it and writes only after `y`. Your bots are kept in `custom-bots/`, which git ignores, and `scripts/deploy.sh --all` and `scripts/team-setup.sh --check` cover them. `--check` marks each bot whose text comes from there.
- A custom bot can never replace a core bot, one that `bots/team-manifest.tsv` enables. If `custom-bots/` has a folder with that name, the scripts stop when they reach that bot, use neither text and say what to do. This also applies when a later version adds a core bot with your bot's name. If a bundled add-on bot has the same name, yours is used after a warning, and you type the bot's name instead of `y`.
- The script creates `custom-bots/.gitignore` (one line, `*`), so your bots also stay out of commits on branches without the new ignore rule.

### Changed

- Pixel and Balance are now add-on bots. Their folders have not moved. Their rows in `bots/team-manifest.tsv` are commented out, so `scripts/deploy.sh --all`, `scripts/team-setup.sh` and the quick setup cover the ten core bots unless you enable the rows in your local copy.
- The team list in the shared rules names only the ten core bots and has one new line about add-on bots, so all twelve SOUL files in the repository changed. In the same way, Nexus's SOUL and the team directory template no longer name single add-on bots. Adding an add-on bot does not change any other bot's SOUL.
- `scripts/team-setup.sh` installs and updates both Nexus skills, each after its own diff and `y`. `--check` reports both, and exits 1 while one is missing.
- Nexus's SOUL allows the few commands the `create-bot` skill needs, and only when you type the request yourself in Nexus's chat.
- `scripts/deploy.sh` reads each source file once, so it writes exactly what it showed. Control characters in its diffs are shown as `?`, and it stops without asking if the diff cannot be shown.
- `scripts/team-setup.sh` stops if `bots/shared-operating-rules.md` is missing.
- The setup docs, the acceptance checklist and the usage guide describe ten bots, with separate sections for add-on bots.
- The spec (`docs/Orca-Bot-Team-Setup.md`) links to the SOUL files of Pixel and Balance instead of repeating them.
- The banner and the team picture are the ten-bot versions from 1.1.0 again.

### Upgrading

From 1.2.0, if you installed all twelve bots: do not reinstall anything. Pixel and Balance keep working.

1. To keep Pixel and Balance covered by `scripts/deploy.sh --all` and `scripts/team-setup.sh --check`, you need a local manifest. Copy `bots/team-manifest.tsv` to `bots/team-manifest.local.tsv` and remove the leading `#` from both rows in the copy. If you already have a local copy with both rows, change nothing.
2. Keep the Pixel and Balance rows in `~/.orca/bots/nexus/memory/team-directory.md`. That is where Nexus now looks for add-on bots.
3. Preview the SOUL changes with `scripts/deploy.sh --dry-run --all`. **Deploying replaces the whole `SOUL.md`, including anything you added to the installed file.** If the preview removes lines you want to keep, copy them into `bots/<name>/SOUL.md` first, or answer `N` for that bot and edit its team list by hand.
4. Run `scripts/team-setup.sh`. It deploys the SOUL files and offers the new `create-bot` skill for Nexus, each with a diff and a question. Then start a new Home Chat with every bot you deployed so it reads its new SOUL file.

From 1.2.0 with only the ten core bots, or from 1.1.0: skip the steps for Pixel and Balance here and in 1.2.0. Do steps 3 and 4.

### Known limitations

- The tested setup steps are still those of the ten-bot team, built in two passes. The merged single-pass setup has not been re-run from scratch.
- Pixel and Balance were created by hand. Installing them through the manifest is covered by shell tests only, and their two behavior checks in the acceptance checklist have not been run.
- A custom bot's purpose, line 3 of its SOUL file, takes effect as soon as you press the card, before the check in the terminal. The script limits it to 400 characters but does not judge what it says. Read it before you press.
- The custom bot flow has not been run end to end with a real Create bot card. The scripts are covered by shell tests with a fake home folder and a stub `orca`.
- These upgrade steps were written from the scripts and docs. They have not been run from start to finish on an installed team.

## [1.2.0] - 2026-12-23

The team grows from ten bots to twelve.

### Added

- **Pixel**, a game artist: models, rigs, animates and exports in-game assets with Blender. User flows, screens and UI components stay with Muse.
- **Balance**, a game balance and systems designer: works on combat numbers, difficulty, economy and random rewards, and backs every proposal with calculations or simulation.
- This changelog.

### Changed

- The team list in the shared rules names both new bots, so all twelve SOUL files changed. Nexus's SOUL also describes what they do.
- The setup docs, the acceptance checklist and the usage guide cover twelve bots.
- New banner and team picture with twelve bots.

### Upgrading

From 1.1.0:

1. If you use your own `bots/team-manifest.local.tsv`, add the Pixel and Balance rows from `bots/team-manifest.tsv` to it. The scripts read only your copy when it exists.
2. Create Pixel and Balance in Orca and change each one's permission right away, because a new bot starts in Full access ([runbook step 1](docs/setup-runbook.en.md#1-create-and-configure-the-twelve-bots)).
3. Preview the SOUL changes with `scripts/deploy.sh --dry-run --all`. **Deploying replaces the whole `SOUL.md`, including anything you added to the installed file.** If the preview removes lines you want to keep, copy them into `bots/<name>/SOUL.md` first, or answer `N` for that bot and edit its team list by hand.
4. Deploy with `scripts/deploy.sh --all`. It asks before each bot and keeps the old file as `SOUL.md.bak-<timestamp>`.
5. If Nexus's team directory is already filled in, add two rows to `~/.orca/bots/nexus/memory/team-directory.md` by hand: copy the Pixel and Balance rows from `bots/nexus/initial-memory/memory/team-directory.md` and put in the bot IDs from `orca bot list --json`. `scripts/team-setup.sh` never rewrites a filled directory, and its `--check` reports `filled` even when these rows are missing.
6. Start a new Home Chat with every bot so it reads its new SOUL file. Then add the avatars of the two new bots and add both to your team group.

### Known limitations

- Setting up all twelve bots from scratch has not been tested, by hand or with the quick setup. The tested steps are those of the original ten bots; Pixel and Balance were added later and created by hand.
- The two new behavior checks for Pixel and Balance in the acceptance checklist have not been run.

## [1.1.0] - 2026-12-17

A shorter setup: one script, run twice, and Nexus helps with the rest.

### Added

- **Quick setup with Nexus.** Create Nexus by hand, run `scripts/team-setup.sh`, ask Nexus to install the team, press the Create bot cards it offers, then run the script again ([steps](docs/setup-runbook.en.md#quick-setup-with-nexus)). The manual path stays as the fallback.
- `scripts/team-setup.sh` deploys the SOUL files, installs Nexus's `install-team` skill, copies Nexus's initial memory and fills in its team directory. Each write shows a diff and waits for `y`. `--check` shows what is missing and writes nothing.
- `bots/team-manifest.tsv` lists every bot with its agent, model, effort and Look around setting. For your own mix, copy it to `bots/team-manifest.local.tsv`, which git ignores.

### Changed

- `scripts/deploy.sh` reads its bot list from the manifest and stops if a row is malformed.
- Nexus's SOUL allows the few commands the install needs, and only when you type the request yourself in Nexus's chat.

### Upgrading

From 1.0.0:

1. Only Nexus's SOUL file changed. Preview it with `scripts/deploy.sh --dry-run nexus`, deploy it with `scripts/deploy.sh nexus`, and start a new Home Chat with Nexus. Deploying replaces the whole file, including anything you added to it.
2. Optional: run `scripts/team-setup.sh` to install the `install-team` skill for Nexus. It needs `jq`, which macOS 15 and later include. It leaves a Nexus memory you have already changed as it is.

### Known limitations

- The quick setup was tested with shell tests and a throwaway bot on Orca 1.4.312. A full run on a fresh Orca profile has not been done.
- Permissions, Memory upkeep, new Home Chats, avatars and the group are still set in Orca's UI.

## [1.0.0] - 2026-12-10

First public release: a team of ten bots for Orca.

### Added

- **Nexus**, the team leader, and nine specialists: Nova, Atlas, Muse, Scout, Builder, Critic, Sentinel, Watchdog and Librarian. Each has a SOUL file and an avatar.
- Shared rules, embedded in every SOUL file, that keep approvals, merges and deployments with you.
- Initial memory for Nexus, with a team directory template.
- `scripts/deploy.sh`, which deploys the SOUL files: it shows a diff, asks before writing and keeps a backup.
- A setup runbook, acceptance checklist, usage guide, customization guide and troubleshooting page, and two condensed examples from real sessions. The README and a condensed runbook are in English; most other docs are in Traditional Chinese.

### Upgrading

Nothing to upgrade from. To set up the team, follow the [runbook](docs/setup-runbook.en.md).

### Known limitations

- You create the ten bots one by one in Orca's UI.
- Tested only on macOS with Orca's Traditional Chinese UI. The bots were created in two passes, the nine specialists on Orca 1.4.292 and Nexus on 1.4.301; the merged single-pass setup had not been re-run from scratch.
- The approval rules are instructions, not isolation. See [Permissions & risks](README.md#permissions--risks).

[Unreleased]: https://github.com/g761007/orca-bot-team/compare/v1.4.0...HEAD
[1.4.0]: https://github.com/g761007/orca-bot-team/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/g761007/orca-bot-team/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/g761007/orca-bot-team/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/g761007/orca-bot-team/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/g761007/orca-bot-team/releases/tag/v1.0.0
