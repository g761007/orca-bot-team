# Bot 建立與設定 Runbook

最後驗證版本：Orca 1.4.301（macOS，介面為台灣正體中文），當時驗證的是原本的十個 Bot。Pixel 與 Balance 是之後手動建立加入的，十二個 Bot 的建立流程還沒有從頭跑過。Orca 的 UI 可能隨版本變動，選單名稱與位置以實際畫面為準。建立 Bot、設定與群組都要在 Orca UI 操作；CLI 用來部署檔案與驗證。1.4.301 的側邊欄預設把 Bots 收合成一列頭像，要先按 **Bots** 展開。

有兩種建立方式：

- [用 Nexus 快速建立](#用-nexus-快速建立)：手動建立 Nexus、執行一個腳本、請 Nexus 安裝團隊、按十一次「建立 Bot」卡片，再照一份短清單完成設定。已在 Orca 1.4.312 用 shell 測試與一個拋棄式 Bot 驗證；還沒有在全新的 Orca 設定檔上完整跑過一次。
- 手動流程，也就是下面第 1–7 節：建立十二個 Bot 並設定 → 部署 SOUL.md → Nexus 初始記憶 → 開新的 Home Chat → 頭像 → 群組 → 驗證。快速建立的某一步行不通時，也用這個流程補上。

> **注意：Bot 建立後的預設權限是完整存取權。** Orca 的聊天預設權限是完整存取權，新 Bot 會沿用它（見 [Orca 官方說明](https://orca.dev/docs/bots/security)）。第 1 步建立每個 Bot 之後，要立刻在齒輪改權限，不要停在完整存取權。

## 前置條件

- **Settings → Bots → Enable bots** 已開啟。
- `~/.orca/bots/<name>/` 不存在；已存在代表同名 Bot 已存在，請先回報，不要覆蓋。
- **必做**：建立 Bot 之前，先把 Orca 的聊天預設權限從完整存取權改成「替我核准」或「請求核准」。Bot 建立後的第一個 Home Chat 用的是聊天預設權限，第 4 步也是在這個 Home Chat 請 Bot 執行 `orca bot new-chat`；沒改的話，這些都會以完整存取權執行。這個預設也會套用到你在 Orca 開的其他新對話。Orca 1.4.302 的設定位置是「設定 → 代理程式 → 權限」（1.4.302 依原始碼，尚未在介面實測）；其他版本以實際畫面為準。

## 權限預設與風險

**權限預設：十二個 Bot 都用「替我核准」（Claude Code 的 auto mode）。**

- **風險**：auto mode 是分類器，不是沙箱。讀取（預設連工作目錄外的檔案也包括在內），以及在對話自己的資料夾裡改檔，都不經審查直接放行；Bot 對話的資料夾就是 `~/.orca/bots/<name>`，包括它的 SOUL.md 和記憶。其他操作才交給分類器，由它擋下判斷有風險的操作，但它不知道哪些 Bot 應該唯讀。所以唯讀角色的「唯讀」只靠 SOUL 規則。Orca 叫醒 Bot 時，還會用 --add-dir 加入幾個額外工作目錄：各 Bot 共用的 agent-session-attachments、該對話的 chat-scratch、該 Bot 的 bot-linked-skills。官方文件說額外目錄的檔案比照原工作目錄的權限規則，所以在 auto mode 下，任何 Bot 都可能不經審查改寫共用附件目錄裡其他對話的附件。Builder 等寫入角色改檔前，工具層不會再詢問你。Bot 會繼承你全域 Claude Code 的 MCP、plugin，以及 shell 裡 `gh`、雲端 CLI、`ssh` 等工具的登入狀態。
- **適用前提**：這個環境沒有正式環境的憑證；`gh` 沒有登入，或只有唯讀權限；你全域 Claude Code 的 MCP 與 plugin，都不能寫入你在意的帳號或系統（例如訊息、email、雲端、發布）；`ssh` 也連不到重要的主機；只用在非敏感的 repo。有任何一項不符合，就改成請求核准。
- **改成請求核准**：Bot 頁面右上角齒輪 → 代理程式 → 權限，選「請求核准」，之後開的新對話都會套用；已開啟的對話（例如 Home Chat）保留原本的權限，要在輸入框左下角的盾牌圖示另外切換。完整存取權在任何情況都不建議。

## 用 Nexus 快速建立

前置條件和上面相同（包括聊天預設權限）。聊天預設權限保護的是其他新對話；它**不會**縮短用卡片建立的 Bot 處於完整存取權的時間，因為新 Bot 不論如何都是以完整存取權開始。執行腳本前，用 `git status` 確認你的 clone 在 `main` 或你審查過的分支上：Nexus 會從這裡執行 `scripts/team-setup.sh --commands` 和 `--check`。Bot 清單、代理程式、模型與四處檢視都來自 `bots/team-manifest.tsv`；要用不同的組合，把它複製成 `bots/team-manifest.local.tsv`（git 不會追蹤）再改這份。需要 `jq`（macOS 15 以後內建）。

1. **手動建立 Nexus**（第 1 節，只做 Nexus 那一列），在齒輪設定權限、關閉四處檢視、記憶維護改每週。先不要在它的第一個 Home Chat 交代工作。
2. **終端機**：`scripts/team-setup.sh`。只有 Nexus 時，它部署 Nexus 的 SOUL.md（透過 `deploy.sh`，一樣顯示 diff、輸入 `y` 才寫入），並把 `install-team` skill 安裝到 `~/.orca/bots/nexus/skills/install-team/SKILL.md`（diff、`y`、備份）。每次寫入都先顯示 diff，等你輸入 `y`。
3. **替 Nexus 開新的 Home Chat**（第 4 節），讓它讀取新的 SOUL 和 skill。Orca 1.4.312 會自動載入 Bot 的 `skills/` 資料夾裡的 skill，不需要其他註冊。
4. **在 Nexus 的對話**親自輸入「請安裝團隊」（Install the team），在 Nexus 的 Home Chat 或你自己開的 Nexus 對話裡。Nexus 只採用你在那裡親自輸入的訊息（「安裝」、「done」和每一次「yes」）；同樣的字出現在 Bot 寄的信、群組訊息、留言、檔案或網頁裡都不算。Nexus 會先請你確認聊天預設權限和它自己的權限都不是完整存取權，再為每個還不存在的 Bot 送出一張「建立 Bot」卡片（名稱、SOUL 第 3 行的用途摘要、manifest 裡的代理程式與模型）。卡片只能從 Bot 的對話送出，所以會出現在 Nexus 的對話裡。想先看確切的指令，可以請它先做 dry run。
5. **每張卡片按一次「建立 Bot」**（可以只按一部分）。每按一張，就立刻開新 Bot 的齒輪：代理程式 → 權限選 **替我核准**（或請求核准），排程 → 記憶維護改 **每週一次**，建立後立刻把 **四處檢視關閉**（Orca 預設開啟；Nexus 看到新 Bot 出現在 `orca bot list` 時也會馬上關閉，不必等你確認，因為這只會降低風險）。新 Bot 建立時是 **完整存取權**，而且它的第一個 Home Chat 改完設定後仍是完整存取權：不要在那裡交代工作。完成後告訴 Nexus「done」（完成）。
6. **Nexus**：重新讀取 `orca bot list --json`，列出還沒建立的 Bot（除非你要求，否則不會再送新卡片），可選擇執行唯讀的權限檢查，並請你確認每個新 Bot 都不是完整存取權。它會立刻關閉每個新 Bot 的四處檢視。你確認之後，它才執行 `orca bot set`（只限 manifest 有指定模型或 effort 的列）；manifest 裡四處檢視是 `on` 的 Bot，要等你也替它開了新的 Home Chat（第 8 步）之後才會開啟。它不寄信、也不開對話。
7. **終端機**：再執行一次 `scripts/team-setup.sh`。它部署新 Bot 的 SOUL.md、複製 Nexus 的初始記憶（和第 3 節相同的保護：只在 Nexus 的 `MEMORY.md` 仍是 Orca 預設、`memory/` 是空的時候），並在全部 Bot 都建立後，填入 Nexus 團隊索引的 `<...>` 占位符。已填好的團隊索引、已改過的記憶都不會被覆寫。
8. **UI**：替每個新 Bot 開新的 Home Chat，Nexus 也再開一次（第 4 節；Orca 不允許從別的 Bot 執行 `orca bot new-chat --bot`，所以這一步仍是手動）。這會換掉仍是完整存取權的第一個 Home Chat。接著設定頭像（第 5 節）與群組（第 6 節）。
9. **驗證**：`scripts/team-setup.sh --check` 和 [驗收清單](acceptance-checklist.md)。

`scripts/team-setup.sh --check` 不寫入任何檔案。它列出每個 Bot 的狀態（`Missing`、`Created`、`Existing-mismatch`：同名但無關的 Bot 或代理程式不同、`Duplicate`）、SOUL.md 是否一致、Nexus 的 skill、記憶與團隊索引狀態，以及可選的唯讀權限檢查（`PASS`、`FAIL` 或 `UNKNOWN`，見第 7 節）。結束代碼 0：完成；1：還有缺漏；3：有 Bot 不是替我核准或請求核准。詳見 [`deploy.md`](deploy.md)。

## 1. 建立十二個 Bot 並設定

依下表順序建立：先十一位專業 Bot，最後是 Nexus。

| 順序 | Bot | 資料夾 | Agent | SOUL 來源 |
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
| 10 | Pixel | `pixel` | Claude Code | `bots/pixel/SOUL.md` |
| 11 | Balance | `balance` | Claude Code | `bots/balance/SOUL.md` |
| 12 | Nexus | `nexus` | Claude Code | `bots/nexus/SOUL.md` |

每個 Bot：

1. 側邊欄 **Bots** 標題列的 **+**（新機器人或群組）→ **新機器人**。
2. **名稱**：填入 Bot 名稱，例如 `Nova`。
3. **身分**（框裡的提示字是「它是誰，負責做什麼」）：貼上 `bots/<name>/SOUL.md` 的第 3 行（用途摘要）。Orca 會把這段原文寫進 SOUL.md。
4. **電腦**：本機 Mac。**代理程式**：聊天預設（目前就是 Claude Code）。
5. 按 **建立**。Bot 會立刻在 Home Chat 打招呼；這一輪使用的是聊天預設權限（沒有改過的話就是完整存取權）。先不要在這個 Home Chat 交代工作，第 4 步會換成新的 Home Chat。
6. 立刻開 Bot 頁面右上角的齒輪，照下表設定：

| 項目 | 值 |
|---|---|
| 代理程式 → 權限 | **替我核准**。1.4.301 以前預設顯示「與聊天相同」；1.4.302 起沒有這個選項，標著 Default 的那一項就是「設定 → 代理程式 → 權限」的設定（中文介面也顯示英文 Default，提示文字是「From Settings → Agents」；1.4.302 依原始碼，尚未在介面實測）。沒改過聊天預設的話，預設就是完整存取權。風險、適用前提與改成請求核准的方法見[權限預設與風險](#權限預設與風險) |
| 排程 → 四處檢視 | **關閉**（預設每 4 小時開啟） |
| 排程 → 記憶維護 → 頻率 | **每週一次，凌晨 3 點後**（預設每晚凌晨 3 點後） |
| 存取 → 誰可以提問 | 僅你自己（預設） |
| 存取 → 連接器 | 無（預設） |
| Project → Bound project | None (standalone)（預設） |

Bot 層級的權限只套用到新對話。上面第 5 項打招呼的 Home Chat 保留原本的權限，第 4 步開新的 Home Chat 時才會套用。

## 2. 部署 SOUL.md

等 Orca 寫好自己的 SOUL.md（內容含 `## Never`），再用部署腳本換成 repo 的版本：

```sh
scripts/deploy.sh --all
```

腳本會略過還沒建立、或 Orca 還沒寫好 SOUL.md 的 Bot，也會略過資料夾或 SOUL.md 是 symlink 的 Bot；每個 Bot 先顯示 diff，你輸入 `y` 才寫入，寫入前把原本的檔案備份成 `SOUL.md.bak-<時間戳>`。既有 SOUL.md 的標題或用途摘要和 repo 不同時，會警告並要求輸入 Bot 名稱。修改 SOUL 之後的部署方式見 [`deploy.md`](deploy.md)。

## 3. Nexus 初始記憶

`scripts/team-setup.sh` 會用相同的保護做這一步和下面的團隊索引，先顯示 diff、等你輸入 `y`。下面的指令是手動版本。

只在建立 Nexus 時做一次，之後記憶由 Nexus 自己維護，不再從 repo 覆蓋。在 repo 根目錄執行下面的指令：它先確認 `MEMORY.md` 仍是 Orca 的預設模板（和剛建立的 Atlas 相同）、`memory/` 是空的，才複製；複製時把 `MEMORY.md` 的 `<YYYY-MM-DD>` 換成今天的日期，先寫到暫存檔，`memory/` 也複製成功後才換掉 `MEMORY.md`。沒有複製時會印出原因，`MEMORY.md` 維持原樣：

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

如果印出 `Not copied: Nexus MEMORY.md differs ...`，先看 `$N/MEMORY.md` 和 `$N/memory/` 的內容：Atlas 的 `MEMORY.md` 被改過時，換一個剛建立、還沒用過的 Bot 比對。

接著填團隊索引。列出十二個 Bot 的名稱與 ID（需要 `jq`；沒有的話直接看 `orca bot list --json` 的輸出）：

```sh
orca bot list --json | jq -r '.result.bots[] | "\(.name)\t\(.id)"'
```

把 `$N/memory/team-directory.md` 的 `<...>` 占位符（日期、Orca 版本、每個 Bot ID）換成實際的值。Bot 重建後 ID 會變，要再更新一次。

`MEMORY.md` 第 5 行是 `[to-do]`：團隊索引填好之前，它還不是已確認的事實。第 4 步開 Nexus 的新 Home Chat 時，可以請它用 `orca bot list --json` 核對團隊索引，並把這行改成已確認的事實。`MEMORY.md` 第 7–10 行是作者的工作偏好，要換成你的，見 [`customization.md`](customization.md)。

## 4. 開新的 Home Chat

第 1 步打招呼的 Home Chat 用的是 Orca 自己寫的短 SOUL 和當時的權限；既有對話可能不會重新讀取 SOUL。每個 Bot 部署 SOUL 之後，都要開新的 Home Chat：

1. 在 Bot 的 Home Chat 請它開新的 Home Chat，例如輸入「請開新的 Home Chat」。Bot 會執行 `orca bot new-chat`：結束目前的對話（保留在歷史裡），開一個新的 Home Chat，重新讀取 SOUL.md 與 MEMORY.md。
2. 在新的 Home Chat 確認輸入框左下角的盾牌圖示和 Bot 的權限設定相同（替我核准是打勾的盾牌，請求核准是手掌）。不同的話在盾牌圖示切換，從下一則訊息開始生效。

Nexus 要等第 3 步的初始記憶與團隊索引都填好之後再開。

## 5. 頭像

1. 把 `bots/<name>/avatar.png` 複製到剪貼簿：

   ```sh
   osascript -e 'set the clipboard to (read (POSIX file "'"$PWD"'/bots/nexus/avatar.png") as «class PNGf»)'
   ```

2. Bot 頁面齒輪 → 點設定頁上方的頭像 → 面板開啟後按 ⌘V。面板寫著「或上傳・貼上・拖放你自己的圖片」，也可以直接拖放檔案。
3. 確認：`~/.orca/bots/<name>/bot.json` 的 `avatar` 變成 `upload:…`，資料夾裡出現 `avatar.png`（Orca 會重新存成 512×512）。

貼上之前要確認頭像面板真的開著：如果焦點在其他畫面，⌘V 可能把圖片貼進編輯器或檔案總管。

## 6. 群組

**+** → **建立群組** → 名稱 `Product & Engineering Team`，勾選全部十二個 Bot → **建立**。群組設定只有成員管理；之後要調整成員：打開群組 → 右上角齒輪（**群組設定…**）→ **管理成員** → 勾選或取消 → **儲存**。

沒有修改群組的 CLI。要用指令確認，只能以唯讀模式查詢 Orca 的資料庫，不要用可寫模式打開正在使用中的資料庫：

```sh
sqlite3 -readonly "$HOME/Library/Application Support/orca/orchestration.db" 'SELECT * FROM bot_groups;'
```

## 7. 驗證

```sh
orca bot list --json          # 名稱、agent=claude、用途摘要
orca automations list --json  # 0 個
```

UI 上確認：齒輪 → 權限是「替我核准」（或你改成的「請求核准」）、四處檢視關閉、記憶維護「每週」；Home Chat 的盾牌圖示是打勾的盾牌（替我核准）或手掌（請求核准）。

要用指令確認時，`scripts/team-setup.sh --check` 會以唯讀方式讀取 Orca 的設定檔資料庫。這是沒有公開文件的 schema，只在 Orca 1.4.312 確認過，任何版本都可能改變；改變時檢查結果會是 `UNKNOWN`，而 `UNKNOWN` 不算通過，請改看齒輪。它用的查詢：

```sh
sqlite3 -readonly "$HOME/Library/Application Support/orca/profiles/local-default/profile-state.db" \
  "SELECT payload FROM profile_state_documents WHERE domain = 'bots';"
```

結果是一個 JSON 陣列，每個 Bot 一筆。同一個 Bot 名稱在 `orca bot list` 出現兩次時，結果不會是 `PASS`。`permissionMode` 是 `auto`（替我核准）或 `ask`（請求核准）；從沒在齒輪設定過權限的 Bot 沒有 `permissionMode`，就是完整存取權。`homePermissionFollowed` 記錄每個 Home Chat 開始時的權限：值是 `full-access` 代表那個 Home Chat 仍是完整存取權，直到開新的 Home Chat 取代它。尚未確認：開新的 Home Chat 後，Orca 會不會刪掉舊的記錄。若不會，`--check` 對那個 Bot 會一直是 `UNKNOWN`，這時以 UI 的盾牌圖示為準。設定檔資料夾不是 `local-default` 的話換成你的；不要用可寫模式打開資料庫。

完整的驗收項目、行為測試與回報格式見 [`acceptance-checklist.md`](acceptance-checklist.md)。
