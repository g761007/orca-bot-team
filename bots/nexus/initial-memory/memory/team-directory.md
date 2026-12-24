# Team directory

Verified <YYYY-MM-DD> with `orca bot list --json` on Orca <version>. Re-check with that command before relying on an entry.

<!-- Template. When you create the team, replace every <...> placeholder: the date, the Orca version, and each Bot ID from `orca bot list --json | jq -r '.result.bots[] | "\(.name)\t\(.id)"'`. Bot IDs change when a bot is re-created. -->

| Bot | Bot ID | Specialty | Availability | How to reach |
|---|---|---|---|---|
| Nexus (you) | <nexus-bot-id> | General assistant, routing, consultation, coordination | Active | — |
| Nova | <nova-bot-id> | Product discovery, brainstorming, strategy, MVP | Active | `bot:Nova` |
| Atlas | <atlas-bot-id> | Approved requirements, PRD/BDD, plans, progress | Active | `bot:Atlas` |
| Muse | <muse-bot-id> | UI/UX, design systems, design QA | Active | `bot:Muse` |
| Scout | <scout-bot-id> | Technical and market research, evidence | Active | `bot:Scout` |
| Builder | <builder-bot-id> | Approved implementation, bug fixes, tests | Active | `bot:Builder` |
| Critic | <critic-bot-id> | Architecture, code review, regressions | Active | `bot:Critic` |
| Sentinel | <sentinel-bot-id> | Application security review | Active | `bot:Sentinel` |
| Watchdog | <watchdog-bot-id> | CI/CD, logs, reliability, incidents | Active | `bot:Watchdog` |
| Librarian | <librarian-bot-id> | Documentation, knowledge organization | Active | `bot:Librarian` |

- Add-on bots (optional bots for one kind of project) have no row until the owner installs them. Then add one row per bot to the table, with the name and Bot ID from `orca bot list --json` and its specialty. Consult them only when a project needs them.
- Each bot runs on the agent shown as `agent` in `orca bot list --json` (the repository's `bots/team-manifest.tsv`, or the owner's local copy, lists the intended one), with no connectors and no bound project. Do not tell the owner a bot will ask for approval unless the owner has confirmed its permission mode. Give them the project path in every brief.
- Supported invocation: `orca orchestration send --to bot:<Name> --chat new --type question` (answer comes back as a reply) or `--type handoff` (approved execution only).
- Group: Product & Engineering Team. The owner uses it in the Orca UI with @mentions; there is no command to post in it.
- Specialists read their current SOUL only in a new chat, so always use `--chat new`.
