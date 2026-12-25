# Orca Bot Team

**Ten AI teammates. One decision-maker: you.**

English · [繁體中文](README.zh-TW.md)

![Orca Bot Team: team leader Nexus and nine specialist bots](docs/banner.png)

A ready-to-deploy product & engineering bot team for [Orca](https://github.com/stablyai/orca): Nexus coordinates nine specialists that explore, plan, build, review and document — key decisions stay with you.

*Unofficial community template; not affiliated with or endorsed by the Orca project.*

> **You:** How should one of my products charge in the future? Look at how similar products do it.\
> **Nexus:** Asking two specialists in parallel. Scout: current official pricing for similar products, each with a source and the date checked. Nova: 2–3 pricing models.\
> **Nova:** Proposes the models and recommends one. *(The prices it cites come from its own knowledge, flagged as possibly out of date.)*\
> **Scout:** Official pricing for 8 products, each with a source.\
> **Nexus:** I corrected Nova's outdated prices with Scout's sourced ones and flagged one of the gaps: Scout's evidence only weakly supports a fallback option Nova lists. The final recommendation is labeled as my own judgment.\
> **Nexus:** My recommendation is a working hypothesis, not an approved direction; no pricing work is being done now.\
> **You:** *(decide whether and when to act on it)*
>
> <sub>Condensed from a real session; product details removed. Full version: [docs/examples/pricing-research.md](docs/examples/pricing-research.md).</sub>

## How it works

```mermaid
flowchart TD
    You(["👤 You"])
    Nexus["Nexus<br/>coordinator"]
    Consult["Specialists answer questions<br/>Nova · Scout · Atlas · Muse · Builder · Critic · Sentinel · Watchdog · Librarian"]
    Gate{{"✋ Approval point<br/>you approve the plan and scope in Nexus's chat"}}
    Work["A specialist does the approved work<br/>for example Builder on a branch, Librarian on docs"]
    Yours(["👤 You merge, deploy and release"])
    Never["❌ Forbidden by the rules<br/>deploy · merge · delete data · expand its own access"]

    You -->|ask| Nexus
    Nexus -->|"consult: read-only question"| Consult
    Consult -->|"findings, sources, disagreements"| Nexus
    Nexus -->|"combined answer, specialist findings labeled"| You
    Nexus -->|"proposes a handoff"| Gate
    Gate -->|handoff| Work
    Work -->|"results for you to review"| Yours
    Work ~~~ Never
```

![Orca chat: Nexus delegates a check to Sentinel, Sentinel's reply comes back, Nexus hands the fix to Builder and flags a decision for the owner](docs/screenshots/dispatch-and-reply.png)

*Screenshots show Orca's Traditional Chinese UI.*

- **Asking needs no approval; doing does.** Nexus can consult specialists with read-only questions without asking you each time. Before it hands off any actual work (`--type handoff`), it asks you in its chat and waits for your explicit approval.
- **Plans before changes.** Before any change, every bot explains its understanding and plan and waits for your confirmation.
- **Labeled synthesis.** Nexus keeps the specialists' actual findings apart from its own analysis, keeps the sources, and reports disagreements instead of forcing a consensus.
- **No middleman required.** You can talk to any specialist directly.

## The team

![The ten bots](docs/avatars.png)

- **Nexus** — team leader: answers directly, routes requests, consults specialists and combines their actual findings. It coordinates; it does not approve changes.
- **Nova** — product strategist: explores ideas, users, positioning, business models and MVP scope, and never treats brainstorming as approved requirements.
- **Atlas** — project manager: turns approved concepts into PRDs, acceptance criteria and tasks, and tracks milestones.
- **Muse** — product designer: user flows, UI, design systems, and design QA against approved designs.
- **Scout** — researcher: compares technologies, libraries, competitors and trends with cited primary sources. Read-only.
- **Builder** — software engineer: implements approved features and fixes with tests, in an isolated Git worktree where supported, only after you approve the plan.
- **Critic** — architect and code reviewer: reviews diffs and pull requests for correctness, regressions and missing tests. Read-only.
- **Sentinel** — security engineer: reviews code, dependencies and configuration for confirmed, reachable risks, with evidence. Read-only.
- **Watchdog** — DevOps/SRE: analyzes CI/CD failures and authorized logs, and recommends mitigations. Read-only; never fixes anything without your approval.
- **Librarian** — technical writer: keeps READMEs, guides, ADRs and release notes accurate against the code and approved decisions.

![Orca sidebar showing the bot team and its shared group chat](docs/screenshots/bot-team.png)

### Add-on bots

Optional bots, each made for one kind of project. They are not part of the ten and are not installed by default. They follow the same shared rules, and Nexus coordinates them too.

- <img src="bots/pixel/avatar.png" width="40" align="middle" alt="Pixel's avatar"> **Pixel** — game artist: models, rigs, animates and exports in-game assets with Blender.
- <img src="bots/balance/avatar.png" width="40" align="middle" alt="Balance's avatar"> **Balance** — game balance and systems designer: combat numbers, difficulty, economy and random rewards, backed by calculations or simulation.
- <img src="bots/echo/avatar.png" width="40" align="middle" alt="Echo's avatar"> **Echo** — game sound and music designer: plans, makes and edits sound effects and music, and checks loudness, loops and licenses. It cannot hear, only measure, so you decide what sounds good.

To install one or add your own: [docs/add-on-bots.md](docs/add-on-bots.md) (Traditional Chinese) or the [condensed English steps](docs/setup-runbook.en.md#add-on-bots). The author created Pixel and Balance by hand and Echo with the custom bot steps; you install all three the same way, through the manifest. That is covered by shell tests only, and their three behavior checks have not been run.

**A bot of your own:** tell Nexus "I want a bot that does X". It checks whether an existing bot already covers that, asks a few questions, drafts the bot's SOUL file and, after you approve the text, offers one Create bot card. You then run `scripts/custom-bot.sh` in a terminal; it shows the whole draft and writes only after you type `y`. The bot's one-line purpose takes effect as soon as you press the card, so check that line first. Your bots stay in `custom-bots/`, which git ignores, and can never replace a core bot. Details: [Custom bots](docs/setup-runbook.en.md#custom-bots). The file steps are covered by shell tests. A real card and the terminal file steps were used once, to make Echo; the whole flow, following every step of the skill, has not been run end to end.

## Real example: getting an app ready for Alpha

The author uses this team on their own projects. In one session, Nexus ran three read-only checks in parallel, the owner made four decisions, Builder fixed and packaged the app, Critic and Sentinel cross-reviewed it and caught two more kinds of issues, Watchdog rehearsed upgrade and rollback, and Librarian wrote the tester docs. The owner approved every handoff. The final clean-account test, the merge and the release are left to the owner.

<details>
<summary>Timeline (condensed from a real session; product names removed)</summary>

| Step | Bot | Output | Your call |
|---|---|---|---|
| 1 | Nexus | Request: assess a local macOS app and get it to an Alpha others can test | You set the goal |
| 2 | Atlas, Critic, Sentinel, in parallel | A plan; a health check that ran the project's existing unit and E2E test suites (several hundred tests; all passed; no bot wrote them); a security and privacy review with two kinds of findings | — |
| 3 | — | — | Four decisions: paid code signing, the feedback channel, how to close M1, a permission trade-off |
| 4 | Builder, then Critic and Sentinel | Fixes and a package; the cross-review found two more kinds of issues; Builder fixed them and rebuilt | You approve the handoff |
| 5 | Watchdog | Upgrade and rollback rehearsed in an isolated environment; data confirmed to migrate safely; tester steps | You approve the handoff |
| 6 | Librarian | Tester docs from Sentinel's review and Watchdog's results | You approve the handoff |
| 7 | — | The final clean-account test, the merge and the release | Left to you |

Full table: [docs/examples/alpha-readiness.md](docs/examples/alpha-readiness.md).

</details>

## Requirements

- Orca on macOS, with **Settings → Bots → Enable bots** turned on.
- Last tested on Orca 1.4.301 with Orca's Traditional Chinese UI. The steps were tested when the ten-bot team was built in two passes (the nine specialists on 1.4.292, Nexus on 1.4.301); the merged single-pass flow has not been re-run from scratch yet. Orca's UI may change between versions.
- Claude Code as each bot's agent (the default). The author picks Opus 5.5 in each chat.
- A clone of this repository. `jq` is needed for `scripts/team-setup.sh` (macOS 15 and later include it); the manual path only uses it to read bot IDs.

## Quick start

1. **Required first:** in **Settings → Agents → Permissions** (Orca 1.4.302), change Orca's default chat permission from Full access to Approve for me or Ask for approval ([why](#permissions--risks)).
2. Create the ten bots in Orca and set each one's permission right after creating it ([runbook step 1](docs/setup-runbook.en.md#1-create-and-configure-the-ten-bots)).
3. From the repository root, deploy the SOUL files with `scripts/deploy.sh --all` ([step 2](docs/setup-runbook.en.md#2-deploy-soulmd)).
4. Deploy Nexus's initial memory and fill in its team directory ([step 3](docs/setup-runbook.en.md#3-nexuss-initial-memory)).
5. Start a new Home Chat with each bot, then add the avatars and the team group ([steps 4–6](docs/setup-runbook.en.md#4-start-a-new-home-chat)).
6. Check the result with the [acceptance checklist](docs/acceptance-checklist.md) (Traditional Chinese).

**Shorter path:** create Nexus by hand, run `scripts/team-setup.sh`, ask Nexus "Install the team", press the nine Create bot cards it offers and work through its checklist, then run `scripts/team-setup.sh` again ([Quick setup with Nexus](docs/setup-runbook.en.md#quick-setup-with-nexus)). The steps above stay as the manual path and the fallback.

Full steps: [English runbook](docs/setup-runbook.en.md) (condensed) or [繁體中文 runbook](docs/setup-runbook.md).

## Permissions & risks

> **Warning: a new bot starts in Full access.** Orca's default chat permission is Full access, and a new bot uses it unless you change it (see [Orca's bot security page](https://orca.dev/docs/bots/security)). Before you create the bots, you must change Orca's default chat permission to Approve for me or Ask for approval (in Orca 1.4.302: **Settings → Agents → Permissions**): each bot's first Home Chat uses it, and step 4 of the runbook runs a command there. Then set each bot's permission right after creating it, as step 1 of the runbook says. Do not leave any bot in Full access.

### What the rules keep with you

- **Every handoff.** Before Nexus sends any handoff (`--type handoff`), it asks you in its chat and waits for your explicit approval.
- **Every change.** Before any change, a bot explains its understanding and plan and waits for your confirmation. This happens in the chat; under Approve for me there is no separate tool prompt before files change.
- **Deploying, merging, deleting data and expanding access.** The shared rules forbid every bot to deploy, merge pull requests, delete data, or expand its own permissions, tools, connectors, skills or access.
- **Automations and schedules.** The shared rules forbid every bot to create, enable or change automations, schedules, webhooks or event triggers unless you explicitly ask.
- **Installs and credentials.** The shared rules forbid every bot to install skills, dependencies or MCP servers, or to add credentials, without your explicit approval.
- **Requirements.** A draft is never treated as an approved requirement.

![Orca item panel: the owner answers Nexus's question in one line and Nexus starts the approved work](docs/screenshots/owner-decision.png)

### What keeps it that way

Two things: the instructions in each SOUL file and the shared rules embedded in it, plus the Orca permission mode you choose. The default, Approve for me, is Claude Code's auto mode: a classifier that blocks what it judges risky but lets two things through without review: reads, by default even outside the working directory, and edits in the bot's folder and the extra directories Orca adds (see the risks under [Permission default](#permission-default)). These are instructions and a classifier, not permission isolation: a SOUL file is not a security sandbox, and the shared rules say so too.

### Permission default

**Permission default: all ten bots use Approve for me (Claude Code's auto mode).**

- **Risks:** auto mode is a classifier, not a sandbox. Reads (by default even of files outside the working directory), and file edits inside the chat's own folder, are approved without review; for a bot's chat that folder is `~/.orca/bots/<name>`, including its SOUL.md and memory. Other actions go to the classifier, which blocks what it judges risky, but it is not told which bots are meant to be read-only. So the read-only roles are read-only only because of their SOUL rules. When Orca wakes a bot, it also adds extra working directories with --add-dir: the agent-session-attachments folder shared by all bots, the chat's chat-scratch folder and the bot's bot-linked-skills folder. The official docs say files in additional directories follow the same permission rules as the original working directory, so in auto mode any bot may rewrite other chats' attachments in the shared folder without review. Builder and the other writing roles will not show a tool prompt before changing files; only their SOUL rule makes them confirm the plan in the chat first. Bots inherit your global Claude Code MCP servers and plugins, and whatever `gh`, cloud CLIs, `ssh` and other tools in your shell are signed in to.
- **Use it only if:** this environment has no production credentials; `gh` is signed out or has read-only access; your global Claude Code MCP servers and plugins can't write to accounts or systems you care about (messaging, email, cloud, publishing), and `ssh` can't reach hosts that matter; and you use the bots only on non-sensitive repositories. If any of these is not true, switch to Ask for approval.
- **To switch to Ask for approval:** on the bot's page, open the gear at the top right → Agent → Permissions and choose Ask for approval; new conversations use it. A conversation already open, such as the Home Chat, keeps its permission; change it with the shield icon at the bottom left of the input box. Full access is not recommended in any case.

### Cost

There are ten bots, and Nexus opens a new chat for every consultation, so usage is higher than with a single chat.

## Customize

The template keeps the author's own settings as defaults:

- **Language:** Traditional Chinese (Taiwan), in `bots/shared-operating-rules.md` (embedded in every SOUL) and in each role's "Respond in …" line.
- **Time zone:** Asia/Taipei, in the same shared rules.
- **Model:** Opus 5.5, picked in each chat in Orca.
- **Permission mode:** all ten bots use Approve for me (see [Permissions & risks](#permissions--risks)). Nexus's SOUL and team directory do not assume a mode, so changing it needs no SOUL edit.
- **Tools and skills:** each SOUL's `# Tools and Skills` describes capabilities and conditions ("if installed", "if available in this session") rather than a specific install list. Edit it to name your own tools.
- **Nexus's starting preferences:** lines 7–10 of `bots/nexus/initial-memory/MEMORY.md` (`[decision]`) are the author's working preferences. Change or delete them before you deploy.

Every default and where it lives: [docs/customization.md](docs/customization.md). After editing a SOUL file, preview with `scripts/deploy.sh --dry-run --all`, deploy, and start a new Home Chat: [docs/deploy.md](docs/deploy.md). Both are in Traditional Chinese.

## Docs

| Path | What it is | Language |
|---|---|---|
| [`CHANGELOG.md`](CHANGELOG.md) | What changed in each version and how to upgrade | English |
| [`docs/setup-runbook.en.md`](docs/setup-runbook.en.md) | Setup, step by step (condensed) | English |
| [`docs/setup-runbook.md`](docs/setup-runbook.md) | Setup, step by step (full) | Traditional Chinese |
| [`docs/acceptance-checklist.md`](docs/acceptance-checklist.md) | Checks after setup, with commands, expected results and a report format | Traditional Chinese |
| [`docs/usage-guide.md`](docs/usage-guide.md) | Day-to-day use, approvals and a typical feature workflow | Traditional Chinese |
| [`docs/add-on-bots.md`](docs/add-on-bots.md) | Add-on bots: the list, how to install one, how to add a new one | Traditional Chinese |
| [`docs/customization.md`](docs/customization.md) | Every default and where it lives; SOUL file structure | Traditional Chinese |
| [`docs/deploy.md`](docs/deploy.md) | Deploying SOUL edits with `scripts/deploy.sh` | Traditional Chinese |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | Known problems and what to do | Traditional Chinese |
| [`docs/examples/`](docs/examples/) | Real sessions, condensed | English and Traditional Chinese |
| [`docs/Orca-Bot-Team-Setup.md`](docs/Orca-Bot-Team-Setup.md) | Spec: roles, SOUL text, delegation protocol, build order, permissions | Traditional Chinese, SOUL text in English |
| `bots/<name>/SOUL.md` | Each bot's SOUL file, with its `avatar.png` next to it | English |
| `bots/shared-operating-rules.md` | The rules embedded in every SOUL | English |
| `bots/nexus/initial-memory/` | Nexus's starting memory, including a team directory template | English |
| `bots/team-manifest.tsv` | The team: name, folder, agent, model, effort and Look around per bot; copy to `bots/team-manifest.local.tsv` for your own mix | — |
| `bots/nexus/skills/install-team/SKILL.md` | Nexus's skill for the quick setup: Create bot cards, permission gate, settings | English |
| `bots/nexus/skills/create-bot/SKILL.md` | Nexus's skill for a bot of your own: questions, draft, one Create bot card | English |
| `scripts/team-setup.sh` | Quick setup file steps (SOUL deploy, Nexus skills, memory, team directory) and `--check` | — |
| `scripts/custom-bot.sh` | Checks and installs a bot that Nexus drafted; your bots are kept in `custom-bots/` (ignored by git) | — |
| `scripts/deploy.sh` | Deploys SOUL files: backs up, shows a diff and asks before writing | — |
| `scripts/tests/team-setup.test.sh` | Tests for the three scripts with a fake `HOME` and a stub `orca` | — |

## Known limitations

1. **Setup is partly automated.** One script (run twice), one request to Nexus and nine Create bot presses. Each bot's permission, Memory upkeep, new Home Chat, avatar and the group are still set in Orca's UI, because Orca has no command for them. New bots start in Full access until you change their gear and replace their first Home Chat.
2. **Rules, not isolation.** The approval rules are instructions. Auto mode is a classifier, not a sandbox: without review it lets through reads, by default even outside the working directory, and edits in a bot's folder and the extra directories Orca adds; it is not told which bots are meant to be read-only ([details](#permission-default)). Bots inherit your Claude Code MCP servers and plugins and the sign-ins of `gh`, cloud CLIs and `ssh` in your shell.
3. **Narrowly tested.** Only with the ten bots of the core team, on Orca 1.4.301 on macOS with the Traditional Chinese UI, so English UI labels may differ. The [add-on bots](#add-on-bots) have had less testing. Most docs beyond this README and the English runbook are in Traditional Chinese.

When something goes wrong, see [docs/troubleshooting.md](docs/troubleshooting.md) (Traditional Chinese). Got it working, or got stuck? Please file a [setup report](../../issues/new?template=setup-report.yml).

## License

[MIT](LICENSE).

This is an unofficial community template. It is not affiliated with, reviewed or endorsed by the Orca project ([stablyai/orca](https://github.com/stablyai/orca)).

`docs/banner.png`, `docs/avatars.png` and the `bots/<name>/avatar.png` files are AI-generated images. `docs/banner.png` and `docs/avatars.png` have embedded C2PA metadata (content provenance) from generation; the signatures have not been validated. The avatars carry no C2PA metadata: those of the ten core bots are crops of `docs/avatars.png`, and those of the add-on bots were generated separately and resized.
