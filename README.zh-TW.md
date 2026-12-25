# Orca Bot Team

**十位 AI 隊友，決定權只在你手上。**

[English](README.md) · 繁體中文

![Orca Bot Team：團隊領導 Nexus 與九位專業 Bot](docs/banner.png)

可以直接部署到 [Orca](https://github.com/stablyai/orca) 的產品與工程 Bot 團隊：Nexus 協調九位專業 Bot，負責發想、規劃、實作、審查與文件；關鍵決定留給你。

*非官方的社群範本，和 Orca 官方無關，也沒有經過官方背書。*

> **你**：幫我研究我的一個產品未來要怎麼收費，可以參考同類產品的做法。\
> **Nexus**：同時諮詢兩位專家。Scout 查同類產品的現行官方定價，每項附來源和查閱日期；Nova 提出 2～3 個收費模式。\
> **Nova**：提出幾個收費模式，並建議其中一個。*（引用的價格出自它自己的知識，有標明可能過時。）*\
> **Scout**：交回 8 個產品的官方定價，每項附來源。\
> **Nexus**：我用 Scout 附來源的資料更正了 Nova 過時的價格，也標出其中一個落差：Nova 列的一個備案，Scout 的證據支持度偏弱。最後的建議是我自己的判斷。\
> **Nexus**：我的建議只是工作假設，不是已核准的方向；現在不做任何收費實作。\
> **你**：*（決定要不要照做、什麼時候做）*
>
> <sub>由真實工作階段精簡，已移除產品細節。完整版：[docs/examples/pricing-research.md](docs/examples/pricing-research.md#繁體中文)。</sub>

## 運作方式

```mermaid
flowchart TD
    You(["👤 你"])
    Nexus["Nexus<br/>協調者"]
    Consult["專業 Bot 回答問題<br/>Nova · Scout · Atlas · Muse · Builder · Critic · Sentinel · Watchdog · Librarian"]
    Gate{{"✋ 核准點<br/>你在 Nexus 的對話中核准計畫與範圍"}}
    Work["專業 Bot 執行核准的工作<br/>例如 Builder 在分支上實作、Librarian 改文件"]
    Yours(["👤 你負責 merge、部署與發布"])
    Never["❌ 規則禁止<br/>部署 · merge · 刪除資料 · 擴大自己的權限"]

    You -->|提問| Nexus
    Nexus -->|"諮詢：唯讀的提問"| Consult
    Consult -->|"發現、來源、彼此的出入"| Nexus
    Nexus -->|"整合後的回答，標明哪些是專業 Bot 的結果"| You
    Nexus -->|"提出交接"| Gate
    Gate -->|交接| Work
    Work -->|"結果交給你審查"| Yours
    Work ~~~ Never
```

![Orca 對話：Nexus 交辦 Sentinel 檢查、收到回覆，再把修正交給 Builder，並把決定留給你](docs/screenshots/dispatch-and-reply.png)

*截圖為 Orca 的繁體中文介面。*

- **提問不用核准，動手要。** Nexus 用唯讀的提問諮詢專業 Bot，不必每次問你。要交出實際工作（`--type handoff`）之前，它會先在對話中問你，等你明確核准。
- **先給計畫，再動手。** 任何修改之前，每個 Bot 都會先說明它的理解與計畫，等你確認。
- **整合時標明來源。** Nexus 把專業 Bot 的實際結果和自己的分析分開，保留來源，有出入就直說，不硬湊共識。
- **不一定要經過 Nexus。** 每位專業 Bot 都可以直接找。

## 團隊

![十個 Bot](docs/avatars.png)

- **Nexus**——團隊領導：直接回答、把需求轉給合適的 Bot、諮詢專業 Bot 並整合它們的實際結果。只負責協調，不核准修改。
- **Nova**——產品策略：和你一起探索點子、使用者、定位、商業模式與 MVP 範圍，不把腦力激盪當成已核准的需求。
- **Atlas**——專案管理：把已核准的概念寫成 PRD、驗收條件與任務，追蹤里程碑。
- **Muse**——產品設計：使用者流程、UI、設計系統，以及對照已核准設計的設計驗收。
- **Scout**——研究：附一手來源，比較技術、套件、競品與趨勢。唯讀。
- **Builder**——軟體工程：你核准計畫之後，才實作已核准的功能與修正並附測試；支援時在獨立的 Git worktree 進行。
- **Critic**——架構與程式碼審查：審查 diff 與 PR 的正確性、回歸與缺少的測試。唯讀。
- **Sentinel**——資安：審查程式碼、相依套件與設定中已確認、可觸及的風險，附證據。唯讀。
- **Watchdog**——DevOps／SRE：分析 CI/CD 失敗與授權的日誌，建議緩解方式。唯讀；沒有你的核准不會動手修復。
- **Librarian**——技術文件：讓 README、指南、ADR 與版本說明和程式碼、已核准的決定保持一致。

![Orca 側欄：Bot 團隊與共用群組](docs/screenshots/bot-team.png)

### 編制外 Bot

選裝的 Bot，每個只為某一類專案設計。它們不算在這十個 Bot 裡，預設也不安裝；遵守同一份共通規範，也由 Nexus 協調。

- <img src="bots/pixel/avatar.png" width="40" align="middle" alt="Pixel 的頭像"> **Pixel**——遊戲美術：用 Blender 建模、綁骨架、做動畫並匯出遊戲裡的素材。
- <img src="bots/balance/avatar.png" width="40" align="middle" alt="Balance 的頭像"> **Balance**——遊戲數值與系統設計：處理戰鬥數值、難度、經濟與隨機獎勵，提案都附計算或模擬。
- <img src="bots/echo/avatar.png" width="40" align="middle" alt="Echo 的頭像"> **Echo**——遊戲音效與音樂：規劃、製作並剪輯音效和音樂，檢查音量、循環和授權。它聽不到聲音，只能量測，好不好聽由你決定。

安裝方式，以及怎麼加入新的編制外 Bot，見 [docs/add-on-bots.md](docs/add-on-bots.md)。Pixel 與 Balance 是作者手動建立的，Echo 是作者用自訂 Bot 的做法做的；你安裝時，三個都是透過 manifest。這個安裝方式只用 shell 測試驗證過，三項行為測試也還沒有執行。

**想要自己的 Bot**：跟 Nexus 說「我想要一個做 X 的 Bot」。它會先看現有的 Bot 能不能做，再問你幾個問題、寫出 SOUL 草稿；你核准內容之後，它才送出一張「建立 Bot」卡片。接著你在終端機執行 `scripts/custom-bot.sh`，它會顯示整份草稿，等你輸入 `y` 才寫入。用途那一行在你按下卡片時就生效，請先看過。你的 Bot 放在 `custom-bots/`，git 不會追蹤，也不能取代編制內的 Bot。做法見[自訂 Bot](docs/add-on-bots.md#自訂-bot)。檔案步驟用 shell 測試驗證過。真正的卡片和終端機的檔案步驟用過一次，做出 Echo；照 skill 走完每一步的整個流程，還沒有從頭到尾跑過。

## 實際案例：讓 App 進入 Alpha

作者在自己的專案上實際使用這個團隊。其中一次：Nexus 同時派出三個唯讀檢查，使用者拍板四件事，Builder 修正並打包，Critic 與 Sentinel 交叉審查又找到兩類問題，Watchdog 演練升級與退版，Librarian 撰寫測試者文件。每次交接都由使用者核准；最後的乾淨帳號實測、合併與發布由使用者本人負責。

<details>
<summary>時間軸（由真實工作階段精簡，已移除產品名稱）</summary>

| 步驟 | 負責的 Bot | 產出 | 你在哪裡拍板 |
|---|---|---|---|
| 1 | Nexus | 需求：評估一個本機 macOS App，讓它進入可以交給別人測試的 Alpha | 你訂目標 |
| 2 | Atlas、Critic、Sentinel 同時進行 | 計畫；健康檢查執行專案原有的單元測試與 E2E 測試（數百個，全部通過，不是 Bot 寫的）；安全與隱私審查找到兩類問題 | — |
| 3 | — | — | 四個決定：要不要付費簽章、回饋管道放哪裡、M1 怎麼結案、要不要接受某個權限取捨 |
| 4 | Builder，接著 Critic 與 Sentinel | 修正並打包；交叉審查又找到兩類問題；Builder 修正後重建 | 你核准交接 |
| 5 | Watchdog | 在隔離環境演練升級與退版，確認資料可以安全遷移，寫出測試者步驟 | 你核准交接 |
| 6 | Librarian | 依據 Sentinel 的審查與 Watchdog 的結果撰寫測試者文件 | 你核准交接 |
| 7 | — | 最後的乾淨帳號實測、合併與發布 | 由你負責 |

完整表格：[docs/examples/alpha-readiness.md](docs/examples/alpha-readiness.md#繁體中文)。

</details>

## 需求

- macOS 上的 Orca，**Settings → Bots → Enable bots** 已開啟。
- 最後測試版本：Orca 1.4.301，介面為台灣正體中文。這些步驟是十個 Bot 分兩次建立時測試的（九位專業 Bot 在 1.4.292，Nexus 在 1.4.301）；整併後的一次建立流程還沒有從頭重跑。Orca 的 UI 可能隨版本變動，選單名稱與位置以實際畫面為準。
- 每個 Bot 的代理程式是 Claude Code（預設）。作者在每個對話選 Opus 5.5。
- 這個 repo 的 clone。`scripts/team-setup.sh` 需要 `jq`（macOS 15 以後內建）；手動流程只用它取出 Bot ID。

## 快速開始

1. **必須先做：** 在「設定 → 代理程式 → 權限」（Orca 1.4.302）把 Orca 的聊天預設權限從完整存取權改成「替我核准」或「請求核准」（[原因](#權限與風險)）。
2. 在 Orca 建立十個 Bot，每個建立後立刻設定權限（[runbook 第 1 步](docs/setup-runbook.md#1-建立十個-bot-並設定)）。
3. 在 repo 根目錄用 `scripts/deploy.sh --all` 部署 SOUL（[第 2 步](docs/setup-runbook.md#2-部署-soulmd)）。
4. 部署 Nexus 初始記憶，填好團隊索引（[第 3 步](docs/setup-runbook.md#3-nexus-初始記憶)）。
5. 每個 Bot 開新的 Home Chat，再加上頭像與群組（[第 4–6 步](docs/setup-runbook.md#4-開新的-home-chat)）。
6. 依[驗收清單](docs/acceptance-checklist.md)檢查。

**較短的流程**：手動建立 Nexus，執行 `scripts/team-setup.sh`，請 Nexus「安裝團隊」，按下它送出的九張「建立 Bot」卡片並照它的清單設定，再執行一次 `scripts/team-setup.sh`（[用 Nexus 快速建立](docs/setup-runbook.md#用-nexus-快速建立)）。上面的步驟保留為手動流程，也是行不通時的備案。

完整步驟：[繁體中文 runbook](docs/setup-runbook.md)，或[英文精簡版](docs/setup-runbook.en.md)。

## 權限與風險

> **注意：Bot 建立後的預設權限是完整存取權。** Orca 的聊天預設權限是完整存取權，新 Bot 會沿用它（見 [Orca 的 Bot 安全說明](https://orca.dev/docs/bots/security)）。建立 Bot 之前**必須**先把 Orca 的聊天預設權限改成「替我核准」或「請求核准」（Orca 1.4.302 在「設定 → 代理程式 → 權限」；見 runbook 的前置條件）：每個 Bot 的第一個 Home Chat 用這個權限，runbook 第 4 步也在那裡下指令。建立每個 Bot 之後，再照 runbook 第 1 步立刻改 Bot 的權限，不要停在完整存取權。

### 規則保留給你決定的事

- **每一次交接。** Nexus 送出任何交接（`--type handoff`）之前，都會先在對話中問你，等你明確核准。
- **每一次修改。** 任何修改之前，Bot 都會先說明它的理解與計畫，等你確認。這一步在對話中進行；在「替我核准」下，改檔前不會再跳出工具層的核准請求。
- **部署、merge、刪除資料、擴大權限。** 共通規範禁止每個 Bot 部署、merge PR、刪除資料，或擴大自己的權限、工具、連接器、Skills 與存取範圍。
- **自動化與排程。** 共通規範禁止每個 Bot 在你沒有明確要求時，建立、開啟或修改自動化、排程、webhook 或事件觸發。
- **安裝與憑證。** 共通規範禁止每個 Bot 未經你明確核准就安裝 Skills、相依套件或 MCP，或加入憑證。
- **需求。** 草案不會被當成已核准的需求。

![Orca 項目面板：你用一句話回答 Nexus 的問題，Nexus 才開始核准的工作](docs/screenshots/owner-decision.png)

### 這些規則靠什麼維持

兩樣東西：每份 SOUL 的指令與內嵌的共通規範，加上你選的 Orca 權限模式。預設是「替我核准」，也就是 Claude Code 的 auto mode：它是分類器，會擋下判斷有風險的操作，但讀取（預設連工作目錄外的檔案也包括在內），以及在 Bot 自己資料夾和 Orca 加入的額外目錄裡改檔，都不經審查直接放行（見[權限預設](#權限預設)的風險）。這些是指令和分類器，不是權限隔離：SOUL.md 是行為指令，不是安全沙箱；共通規範也寫明了這一點。

### 權限預設

**權限預設：十個 Bot 都用「替我核准」（Claude Code 的 auto mode）。**

- **風險**：auto mode 是分類器，不是沙箱。讀取（預設連工作目錄外的檔案也包括在內），以及在對話自己的資料夾裡改檔，都不經審查直接放行；Bot 對話的資料夾就是 `~/.orca/bots/<name>`，包括它的 SOUL.md 和記憶。其他操作才交給分類器，由它擋下判斷有風險的操作，但它不知道哪些 Bot 應該唯讀。所以唯讀角色的「唯讀」只靠 SOUL 規則。Orca 叫醒 Bot 時，還會用 --add-dir 加入幾個額外工作目錄：各 Bot 共用的 agent-session-attachments、該對話的 chat-scratch、該 Bot 的 bot-linked-skills。官方文件說額外目錄的檔案比照原工作目錄的權限規則，所以在 auto mode 下，任何 Bot 都可能不經審查改寫共用附件目錄裡其他對話的附件。Builder 等寫入角色改檔前，工具層不會再詢問你。Bot 會繼承你全域 Claude Code 的 MCP、plugin，以及 shell 裡 `gh`、雲端 CLI、`ssh` 等工具的登入狀態。
- **適用前提**：這個環境沒有正式環境的憑證；`gh` 沒有登入，或只有唯讀權限；你全域 Claude Code 的 MCP 與 plugin，都不能寫入你在意的帳號或系統（例如訊息、email、雲端、發布）；`ssh` 也連不到重要的主機；只用在非敏感的 repo。有任何一項不符合，就改成請求核准。
- **改成請求核准**：Bot 頁面右上角齒輪 → 代理程式 → 權限，選「請求核准」，之後開的新對話都會套用；已開啟的對話（例如 Home Chat）保留原本的權限，要在輸入框左下角的盾牌圖示另外切換。完整存取權在任何情況都不建議。

### 成本

一共十個 Bot，Nexus 每次諮詢都開新對話，用量會比單一對話高。

## 自訂

這個範本保留作者自己的設定當預設值：

- **語言**：繁體中文（台灣），寫在 `bots/shared-operating-rules.md`（每份 SOUL 內嵌同一段）與各角色的「Respond in …」那一行。
- **時區**：Asia/Taipei，寫在同一份共通規範。
- **模型**：Opus 5.5，在 Orca 的每個對話選擇。
- **權限模式**：十個 Bot 都用「替我核准」（見[權限與風險](#權限與風險)）。Nexus 的 SOUL 與團隊索引沒有綁定權限模式，改權限不必改 SOUL。
- **工具與 Skills**：各 SOUL 的 `# Tools and Skills` 只寫能力類別與使用條件（例如「if installed」「if available in this session」），沒有列特定的安裝清單。要指定你自己的工具，改這一段。
- **Nexus 的初始工作偏好**：`bots/nexus/initial-memory/MEMORY.md` 第 7–10 行（`[decision]`）是作者的工作偏好。部署前改成你的，或刪掉不要的行。

每個預設寫在哪裡，見 [docs/customization.md](docs/customization.md)。改完 SOUL 後，先用 `scripts/deploy.sh --dry-run --all` 預覽，再部署並開新的 Home Chat，見 [docs/deploy.md](docs/deploy.md)。

## 文件索引

| 路徑 | 內容 | 語言 |
|---|---|---|
| [`CHANGELOG.md`](CHANGELOG.md) | 各版本的變更與升級步驟 | 英文 |
| [`docs/setup-runbook.md`](docs/setup-runbook.md) | 建立與設定的完整步驟 | 繁體中文 |
| [`docs/setup-runbook.en.md`](docs/setup-runbook.en.md) | 建立與設定的精簡步驟 | 英文 |
| [`docs/acceptance-checklist.md`](docs/acceptance-checklist.md) | 建立後的驗收項目、指令、預期結果與回報格式 | 繁體中文 |
| [`docs/usage-guide.md`](docs/usage-guide.md) | 日常使用、權限核准原則與典型流程 | 繁體中文 |
| [`docs/add-on-bots.md`](docs/add-on-bots.md) | 編制外 Bot：清單、安裝方式、怎麼加入新的 | 繁體中文 |
| [`docs/customization.md`](docs/customization.md) | 每個預設寫在哪裡、SOUL.md 的結構 | 繁體中文 |
| [`docs/deploy.md`](docs/deploy.md) | 用 `scripts/deploy.sh` 部署修改過的 SOUL | 繁體中文 |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | 常見問題與處理方式 | 繁體中文 |
| [`docs/examples/`](docs/examples/) | 由真實工作階段精簡的案例 | 英文與繁體中文 |
| [`docs/Orca-Bot-Team-Setup.md`](docs/Orca-Bot-Team-Setup.md) | 規格：角色、SOUL 原文、協作協議、建立順序、權限 | 繁體中文，SOUL 原文為英文 |
| `bots/<name>/SOUL.md` | 各 Bot 的 SOUL.md，旁邊是它的 `avatar.png` | 英文 |
| `bots/shared-operating-rules.md` | 內嵌在每份 SOUL 的共通規範 | 英文 |
| `bots/nexus/initial-memory/` | Nexus 的初始記憶，含團隊索引範本 | 英文 |
| `bots/team-manifest.tsv` | 團隊清單：每個 Bot 的名稱、資料夾、代理程式、模型、effort 與四處檢視；要用自己的組合，複製成 `bots/team-manifest.local.tsv` | — |
| `bots/nexus/skills/install-team/SKILL.md` | 快速建立用的 Nexus skill：建立 Bot 卡片、權限關卡、設定 | 英文 |
| `bots/nexus/skills/create-bot/SKILL.md` | 建立自訂 Bot 用的 Nexus skill：提問、草稿、一張「建立 Bot」卡片 | 英文 |
| `scripts/team-setup.sh` | 快速建立的檔案步驟（部署 SOUL、兩個 Nexus skill、記憶、團隊索引）與 `--check` | — |
| `scripts/custom-bot.sh` | 檢查並安裝 Nexus 起草的 Bot；你的 Bot 放在 `custom-bots/`（git 不追蹤） | — |
| `scripts/deploy.sh` | 部署 SOUL：先備份、顯示 diff、確認後才寫入 | — |
| `scripts/tests/team-setup.test.sh` | 三個腳本的測試，用假的 `HOME` 與 `orca` stub | — |

## 已知限制

1. **部分自動化。** 一個腳本（執行兩次）、一次請 Nexus 安裝、按九次「建立 Bot」。每個 Bot 的權限、記憶維護、新的 Home Chat、頭像與群組仍要在 Orca 介面設定，因為 Orca 沒有對應的指令。新 Bot 建立時是完整存取權，要改好齒輪設定並換掉第一個 Home Chat 才算安全。
2. **靠規則，不是隔離。** 核准規則是指令。auto mode 是分類器，不是沙箱：讀取（預設連工作目錄外的檔案也包括在內），以及在 Bot 自己資料夾和 Orca 加入的額外目錄裡改檔，都不經審查，它也不知道哪些 Bot 應該唯讀（見[權限預設](#權限預設)）。Bot 會繼承你 Claude Code 的 MCP、plugin，以及 shell 裡 `gh`、雲端 CLI、`ssh` 的登入狀態。
3. **測試範圍有限。** 只用編制內的十個 Bot，在 macOS 上的 Orca 1.4.301、繁體中文介面測試過，英文介面的名稱可能不同。[編制外 Bot](#編制外-bot) 的測試更少。除了英文 README 和英文 runbook，大部分文件是繁體中文。

遇到問題見 [docs/troubleshooting.md](docs/troubleshooting.md)。裝好了或卡住了，歡迎填一份 [setup report](../../issues/new?template=setup-report.yml)（英文表單）。

## 授權

[MIT](LICENSE)。

這是非官方的社群範本，和 Orca（[stablyai/orca](https://github.com/stablyai/orca)）官方無關，也沒有經過官方審查或背書。

`docs/banner.png`、`docs/avatars.png` 與各個 `bots/<name>/avatar.png` 是 AI 生成的圖片。`docs/banner.png` 與 `docs/avatars.png` 內嵌生成時的 C2PA metadata（內容來源資訊），簽章沒有驗證過。頭像都沒有 C2PA metadata：編制內十個 Bot 的頭像是從 `docs/avatars.png` 裁切的，編制外 Bot 的頭像是另外生成再縮小的。
