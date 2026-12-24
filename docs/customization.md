# 依你的需求調整

這個 repo 保留作者自己的設定當預設值。要換成你的設定，改下列位置。改了共通規範就要每份 SOUL 一起改（包括編制外 Bot 和 `custom-bots/` 裡你自己的），再用 `scripts/deploy.sh` 部署（見 [`deploy.md`](deploy.md)）。

| 預設 | 寫在哪裡 | 說明 |
|---|---|---|
| 溝通語言：繁體中文（台灣） | `bots/shared-operating-rules.md` 的 Communication（每份 SOUL 內嵌同一段）；各 SOUL 角色指令中的「Respond in … Traditional Chinese (Taiwan)」；`bots/nexus/initial-memory/MEMORY.md`；規格第 1 節 | 文件本身以繁體中文撰寫，SOUL 是英文 |
| 時區：Asia/Taipei | `bots/shared-operating-rules.md` 的 Communication；規格第 3 節；`docs/usage-guide.md` 第 6 節 | 用於日期、時間與排程 |
| 模型：Opus 5.5 | README 的需求；`docs/usage-guide.md` 第 1 節；`bots/team-manifest.tsv` 的 `model` 欄 | Orca 的 Bot 設定頁（齒輪）沒有模型選項。Bot 的預設模型與 effort 可以用 CLI 設定（`orca bot set --bot <Name> --model … --effort …`），快速建立時 Nexus 依 manifest 執行；repo 的 manifest 用 `-`，也就是代理程式預設。每個對話仍可在輸入框另外選 |
| 代理程式：Claude Code | `bots/team-manifest.tsv` 的 `agent` 欄；`docs/setup-runbook.md` 第 1 節 | 規格第 2 節的建議 Agent 也列了 Codex。要混用時，見下一列 |
| Bot 清單、代理程式、模型、effort、四處檢視 | `bots/team-manifest.tsv`（tab 分隔，每個 Bot 一列） | repo 版本全部 `claude`、模型與 effort 用 `-`（代理程式預設）、四處檢視 `off`。要用自己的組合，複製成 `bots/team-manifest.local.tsv`（git 不追蹤）再改；`deploy.sh`、`team-setup.sh` 和 Nexus 的 install-team skill 都會優先讀這份。編制外 Bot 的列預設註解掉，在這份裡拿掉行首的 `#` 就會納入，見 [`add-on-bots.md`](add-on-bots.md) |
| 自訂 Bot | `custom-bots/<folder>/SOUL.md`（git 不追蹤） | 由 Nexus 的 create-bot skill 起草，你用 `scripts/custom-bot.sh` 安裝，見[自訂 Bot](add-on-bots.md#自訂-bot)。範本在 `bots/nexus/skills/create-bot/SKILL.md` |
| 權限：十個 Bot 都「替我核准」（Claude Code 的 auto mode） | `docs/setup-runbook.md` 的「權限預設與風險」與第 1 節；`docs/usage-guide.md` 第 2 節；規格第 3 節；README 的權限與風險 | 風險、適用前提與改成請求核准的方法見 [runbook 的權限預設與風險](setup-runbook.md#權限預設與風險)。Nexus 的 SOUL 與 `team-directory.md` 沒有綁定權限模式，改權限不必改它們 |
| 工具與 Skills | 各 SOUL 的 `# Tools and Skills` | 只寫能力類別與使用條件（例如「if installed」「if available in this session」），沒有列特定的安裝清單。要指定你自己的工具，改這一段 |
| Nexus 的初始工作偏好 | `bots/nexus/initial-memory/MEMORY.md` 第 7–10 行（`[decision]`） | 作者的偏好：繁體中文溝通、修改前先說明計畫並等待核准、回歸時先比對正常與出問題的版本、討論不等於授權實作。部署前改成你的，或刪掉不要的行 |
| 團隊名稱：Product & Engineering Team | `bots/shared-operating-rules.md` 開頭；規格第 3 節；`docs/setup-runbook.md` 第 6 節 | |
| 電腦：本機 Mac | `docs/setup-runbook.md` 第 1 節；頭像步驟的 `osascript`（只適用 macOS） | |
| 四處檢視關閉、記憶維護每週、沒有排程 | `docs/setup-runbook.md` 第 1 節；規格第 3 節 | |

README 有兩份：`README.md`（英文）與 `README.zh-TW.md`（繁體中文）。改了上面的預設，兩份的「自訂」與「權限與風險」也要一起改。

## SOUL.md 的結構

每份 SOUL.md 依序是：

1. 用途摘要（Orca 讀取第一段當作 Bot 說明）。
2. 規格第 4 節的英文原文（編制外 Bot 的原文只在各自的 SOUL.md）；Nexus 以外的 Bot 都含 `# Collaboration with Nexus`。
3. 工具與 Skills（`# Tools and Skills`）：能力類別與使用條件。
4. 共通規範（`# Shared Operating Rules`），和 `bots/shared-operating-rules.md` 相同。
5. Orca 預設的 `## Never` 規則。

改完後的部署方式見 [`deploy.md`](deploy.md)。
