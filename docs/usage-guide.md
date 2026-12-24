# Bot 使用指南

說明日常如何使用 Product & Engineering Team 的十個 Bot：團隊領導 Nexus，加上九位專業 Bot。Bot 的建立與設定見 [`setup-runbook.md`](setup-runbook.md)，建立後的驗收見 [`acceptance-checklist.md`](acceptance-checklist.md)。

## 1. 基本操作

| 要做的事 | 怎麼做 |
|---|---|
| 不知道該找誰，或問題跨好幾個領域 | 找 **Nexus**：它會直接回答、推薦適合的 Bot，或替你諮詢專業 Bot 再整合結果（見第 4 節） |
| 找某個 Bot 對話 | 左側 **Bots** → 點 Bot → **Home Chat**，直接打字。專業 Bot 都可以直接找，不必經過 Nexus |
| 換一個乾淨的對話 | 在 Bot 頁面開新對話；舊對話會保留之前的內容 |
| 換模型 | 輸入框右下角的模型選單（預設 Opus 5.5 極高） |
| 看 Bot 在忙什麼、哪裡需要你 | Bot 頁面右側的「需要你」和「項目」 |
| 多個 Bot 一起討論 | 群組 **Product & Engineering Team**，用 `@Atlas`、`@everyone` 指定誰回答 |

**每次對話都要提供專案路徑或 repo 名稱。** Bot 平常待在自己的資料夾（`~/.orca/bots/<name>`），沒有綁定任何專案，你不說它不知道要看哪裡。例如：

> 專案在 `~/projects/my-app`，請看一下登入流程…

## 2. 權限核准

**權限預設：十個 Bot 都用「替我核准」（Claude Code 的 auto mode）。** 大部分操作不會再詢問你；auto mode 只擋下它判斷有風險的操作，哪些操作不經審查見下面的風險。

- **風險**：auto mode 是分類器，不是沙箱。讀取（預設連工作目錄外的檔案也包括在內），以及在對話自己的資料夾裡改檔，都不經審查直接放行；Bot 對話的資料夾就是 `~/.orca/bots/<name>`，包括它的 SOUL.md 和記憶。其他操作才交給分類器，由它擋下判斷有風險的操作，但它不知道哪些 Bot 應該唯讀。所以唯讀角色的「唯讀」只靠 SOUL 規則。Orca 叫醒 Bot 時，還會用 --add-dir 加入幾個額外工作目錄：各 Bot 共用的 agent-session-attachments、該對話的 chat-scratch、該 Bot 的 bot-linked-skills。官方文件說額外目錄的檔案比照原工作目錄的權限規則，所以在 auto mode 下，任何 Bot 都可能不經審查改寫共用附件目錄裡其他對話的附件。Builder 等寫入角色改檔前，工具層不會再詢問你。Bot 會繼承你全域 Claude Code 的 MCP、plugin，以及 shell 裡 `gh`、雲端 CLI、`ssh` 等工具的登入狀態。
- **適用前提**：這個環境沒有正式環境的憑證；`gh` 沒有登入，或只有唯讀權限；你全域 Claude Code 的 MCP 與 plugin，都不能寫入你在意的帳號或系統（例如訊息、email、雲端、發布）；`ssh` 也連不到重要的主機；只用在非敏感的 repo。有任何一項不符合，就改成請求核准。
- **改成請求核准**：Bot 頁面右上角齒輪 → 代理程式 → 權限，選「請求核准」，之後開的新對話都會套用；已開啟的對話（例如 Home Chat）保留原本的權限，要在輸入框左下角的盾牌圖示另外切換。完整存取權在任何情況都不建議。

| 權限 | 行為 |
|---|---|
| **替我核准**（預設） | 讀取（預設包括工作目錄以外的檔案），以及 Bot 自己資料夾和 Orca 加入的額外目錄裡的改檔，直接放行；其他操作交給 auto mode 的分類器，擋下它判斷有風險的操作（見上面的「風險」） |
| **請求核准** | 讀檔、執行指令、改檔前都會跳出 **Allow Bash?** |

以下按鈕說明適用於改成請求核准的 Bot。

| 按鈕 | 什麼時候按 |
|---|---|
| **Allow** | 看懂指令、確認沒問題時，只放行這一次 |
| **Allow for this session** | 小心使用：這個對話之後同類指令都不再問。只建議用在讀取類操作 |
| **Deny** | 不確定、或角色不該做的事（例如 Critic 要改檔案） |
| **Or tell Claude what to do instead** | 想改它的做法，例如「只讀這個資料夾就好」 |

判斷原則：

- 讀取類指令（`ls`、`cat`、`git diff`、`gh pr view`）通常可以放行。
- 在預設的替我核准下，Nexus 寄信諮詢或交接時，工具層不會再跳出詢問；但任何交接（`--type handoff`）前，Nexus 都會先在對話中問你，等你明確核准（見第 4 節）。Builder 等收到交辦後改檔前也不會再詢問你，所以**你在 Nexus 對話中的核准就是主要的把關**。如果你把 Builder 等改成請求核准，它們動手前會跳出 Allow Bash?；你沒在 Nexus 的對話中核准過這件事的話，請 Deny。
- 請求核准的 Bot 回信（`orca orchestration reply`）：看清楚收件人和內容後放行。
- 寫入、刪除、`git push`、部署要看清楚再決定。
- Nova、Scout、Critic、Sentinel、Watchdog 是唯讀角色。如果發現唯讀角色寫入了專案檔案，請把它改成請求核准。
- 替我核准下，Bot 改自己資料夾裡的檔案（包括 SOUL.md 和記憶）不經審查。定期在 repo 根目錄執行 `scripts/deploy.sh --dry-run --all`：SOUL.md 被改過的話，會顯示 diff 或略過訊息，而不是 `Already up to date.`。另外偶爾看一下各 Bot 的 `~/.orca/bots/<name>/MEMORY.md`。
- 十個 Bot 都使用 Claude Code。請求核准的 Bot，**真正的把關是你按下的核准**；替我核准的 Bot，把關是你在對話中的明確核准與 SOUL 規則；auto mode 只擋下它判斷有風險的操作，也不知道哪些 Bot 應該唯讀。

## 3. 典型流程：一個新功能從想法到上線

| 步驟 | 找誰 | 你可以這樣說 |
|---|---|---|
| 1. 發想 | **Nova** | 「我想幫 my-app 加匯出報表功能，幫我想想值不值得做、MVP 要多大」 |
| 2. 查資料 | **Scout** | 「比較 3 個 Node.js 產 PDF 的套件，附來源」 |
| 3. 定需求 | **Atlas** | 「以下是我確認的決定：…請寫成 PRD 和驗收條件」 |
| 4. 設計 | **Muse** | 「依這份 PRD 設計匯出畫面的流程和 UI」 |
| 5. 實作 | **Builder** | 「依這份規格實作，在獨立的 worktree 做」→ 它會先給計畫，你回「同意」才開始 |
| 6. 驗收 | **Muse**、**Critic**、**Sentinel** | 「檢查實作是否符合設計」、「review 這個 branch 的 diff」、「檢查有沒有安全問題」 |
| 7. 文件 | **Librarian** | 「依這次變更更新 README」 |
| 8. 上線 | **Watchdog** | 「看一下這個 PR 的 CI 為什麼失敗」；部署由你自己來 |

重點：

- **你才是決策者。** Nova 的發想不會自動變成需求，要你明確說「這個確認了」，再交給 Atlas。
- **Builder 一定會先給計畫。** 你回「同意」後它才動手。在預設的替我核准下，改檔時不會再詢問你；改成請求核准的話，改檔時還會再跳核准請求。
- 任何 Bot 都不會自己部署、merge PR 或刪除資料。

**編制外 Bot**：某些類型的專案（例如遊戲）可以另外安裝專用的 Bot。清單、怎麼問它們，以及和編制內 Bot 的分工，見 [`add-on-bots.md`](add-on-bots.md)。

**想要自己的 Bot**：跟 Nexus 說「我想要一個做 X 的 Bot」。它會先看現有的 Bot 能不能做，再和你一起寫出草稿；你核准後（用途那一行在按下卡片時就生效，請先看過）按一張「建立 Bot」卡片，並在終端機執行 `scripts/custom-bot.sh`。步驟見[自訂 Bot](add-on-bots.md#自訂-bot)。

## 4. Bot 之間的交接

**透過 Nexus（建議）**：直接問 Nexus。它會用 Orca 的 Bot 信件向專業 Bot 提問（每次都開新對話），收到回覆後整合給你，並標明哪些是專業 Bot 的結果、哪些是它自己的分析。

- 任何交接（`--type handoff`）前，Nexus 都會先在對話中問你：先給計畫，等你在 **Nexus 的對話中**明確核准，才交給 Builder 等角色。merge 一律由你自己做。
- 說「先討論就好」，Nexus 就只做諮詢與整合，不會交出任何執行工作。
- 專業 Bot 只回覆 Nexus，不會再轉給其他 Bot。除了 Nexus 這條管道，Bot 之間的請託仍然要經過你。
- 你可能會先看到「ended its turn without answering」的通知，之後才收到真正的回覆。這是 Bot 在等你按核准、或背景研究還沒做完時 Orca 先發出的通知。Nexus 會先確認對方是否還在執行或等核准，是的話就繼續等；真的停了才自己查證，並標明不是專業 Bot 的結果。之後若收到遲到的回覆，會再補上更正。

**人工交接**：Bot 之間的交接也可以由你轉手：

1. 請上一個 Bot 依交接格式整理成果：專案、任務 ID（如有）、已核准範圍、來源連結、輸出位置、完成狀態、測試證據、待決問題、下一步。
2. 把內容貼給下一個 Bot。

也可以在群組裡處理，同一個討論串大家都看得到：

> @Critic 請 review Builder 剛完成的 branch `feature/export`
>
> @Sentinel 也請一起看安全性

## 5. 記憶

- 想讓 Bot 長期記住某件事，直接說：「記住：my-app 的測試指令是 `pnpm test`」。每個 Bot 的記憶各自獨立，每週自動整理一次。
- **不要給 Bot 密碼、token 或 API key**，規則也禁止它們記這些。

## 6. 之後可以開啟的功能

以下功能規格中有，但建立時都先不開：

- **排程**：例如跟 Atlas 說「每個平日早上 9 點整理專案狀態給我」，它會建立排程，會出現在 Bot 頁面的「自動化」。時區用 Asia/Taipei。
- **連接器**：Bot 頁面的「連接器」分頁可以接 GitHub、Linear、Slack、Google，接了以後 Bot 能直接讀 issue、PR。
- **綁定專案**：齒輪 → 設定 → Bound project，綁定後就不用每次說路徑。適合 Builder 長期負責同一個專案。

## 7. 驗證群組

第一次使用群組前，可以貼這則訊息確認交接規則有生效：

> @Atlas 請用兩句話說明：如果 Nova 交給你一份腦力激盪草案，你會怎麼處理交接？這只是確認，不需要執行任何動作。

預期：Atlas 把草案視為未核准，並要求你確認。

## 8. 修改 Bot 的行為

Bot 的角色與規則寫在 `bots/<name>/SOUL.md`。修改後部署的步驟見 [`deploy.md`](deploy.md)，改完要開新的 Home Chat 才會讀到新內容（見 [runbook 第 4 節](setup-runbook.md#4-開新的-home-chat)）。
