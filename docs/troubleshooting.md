# 疑難排解

- **Bot 設定改成「請求核准」，但既有對話仍是完整存取權**：Bot 層級權限只套用到新對話。既有對話要在輸入框左下角的盾牌圖示另外切換，並且從下一則訊息開始生效。
- **想移除 Bot 繼承的 Claude Code 工具**：Orca 的「工具」頁對繼承工具是唯讀的，只能改 Claude Code 的全域設定，這會影響所有 Claude Code 工作階段。
- **Bot 回覆 orchestration 訊息時一直跳出「Allow Bash?」**：在「請求核准」模式下，Bot 用 `orca orchestration reply` 回信也需要核准，這是預期行為。
- **收到「<Bot> ended its turn without answering your question」，稍後又收到真正的回覆**：對方可能還在等你按核准，也可能在等背景子代理（例如較久的研究）回報，Orca 就先發出了這則通知。先看對方的狀態：用 `orca bot chats --bot <Name> --json` 找到對話 ID，再用 `orca agent read <chat id> --limit 5 --json`。狀態是 `working` 或還有待核准的操作，就繼續等，以之後真正的回覆為準。Nexus 收到這則通知時也會這樣確認；真的停了才自己查證並分開標示，之後若收到遲到的回覆會再發更正。
- **已核准的 `orca orchestration send --type handoff` 被擋下**：使用「替我核准」（Claude Code auto mode）的 Bot，交辦可能被 auto mode 擋下，即使你已經在對話中核准。Bot 會回報被擋下，不會換方法重試，也不應該自己繞過。處理方式：
  - 在對話裡逐次明確確認這一次交辦（交給誰、做什麼），再請它重送。
  - 仍被擋下的話，把該 Bot 改成請求核准，交辦時逐次按 Allow。
- **專業 Bot 回覆後，後續訊息回傳 `session_caller_not_live`**：原本那個任務對話可能已經關閉。改用 `--chat new` 開新對話重送，並附上完整的交辦內容，因為新對話看不到之前的脈絡。

- **看不到 Nexus 送出的「建立 Bot」卡片**：卡片只出現在執行指令的那個對話，也就是 Nexus 的對話；卡片也不會出現在 `orca bot asks`。從終端機執行 `orca bot create --offer` 會被拒絕（「Run this from a bot's chat.」）。
- **卡片指令回傳 `offered: false`**：已經有同名的 Bot，Orca 不會顯示卡片。用 `scripts/team-setup.sh --check` 看這個 Bot 是 `Created`（已是團隊的 Bot）還是 `Existing-mismatch`（同名但無關的 Bot，或代理程式和 manifest 不同）。
- **同一個 Bot 有兩張卡片**：只按其中一張。Bot 建立後不要再按另一張；同名的新 Bot 兩張都按下會怎樣還沒有測試過。
- **`scripts/team-setup.sh` 說 Nexus 初始記憶 `waiting for another team bot to compare with`**：只有 Nexus 時沒有可以比對的預設 `MEMORY.md`。按完卡片後再執行一次。若顯示 `left alone`，表示 Nexus 的記憶已經改過，腳本不會覆蓋；手動比對 `~/.orca/bots/nexus` 和 `bots/nexus/initial-memory`。
- **`--check` 的權限檢查是 `UNKNOWN (a Home Chat may still be in Full access: …)`**：新 Bot 的第一個 Home Chat 會維持建立時的完整存取權，改了齒輪也一樣。替那些 Bot 開新的 Home Chat，確認盾牌圖示。腳本分不出哪個是目前的 Home Chat，所以舊的記錄還在時仍可能顯示 `UNKNOWN`；這時以 UI 為準。Orca 開新的 Home Chat 後會不會刪掉舊記錄，目前還沒有確認。
- **`scripts/team-setup.sh` 說 repo 路徑含有引號、反引號、`$`、反斜線或換行**：這個路徑會寫進 Nexus 的 skill 裡的指令，腳本為了安全拒絕執行。把 clone 搬到一般的路徑（空白可以）。
- **`--check` 出現 `Duplicate` 或權限檢查顯示 `(duplicate)`**：`orca bot list` 裡有兩個同名的 Bot。權限檢查不會給 `PASS`；在 UI 刪掉多餘的那一個（先確認不是你要保留的）。
- **從 Nexus 執行 `orca bot new-chat --bot <Name>` 被拒絕**：Orca 只允許 Bot 自己的 Home Chat 開新的 Home Chat。到那個 Bot 的 Home Chat 請它開新的（runbook 第 4 節）。
- **`orca bot look-around set --bot <Name>` 被拒絕**：在 Orca 1.4.312 從 Nexus 的對話執行是可以的；被拒絕時改在 Bot 的齒輪 → 排程 → 四處檢視關閉。
- **`scripts/custom-bot.sh` 說草稿含有可能隱藏文字的字元**：訊息會列出字元的代碼，例如 `U+001B`（終端機跳脫序列）或 `U+200B`（看不見的空格）。請 Nexus 用純文字重寫，核准後再執行。emoji 常附帶看不見的 `U+FE0F`，也會被拒絕。
- **`scripts/custom-bot.sh` 說共通規範或 `# Collaboration with Nexus` 不同**：草稿裡的 `# Shared Operating Rules`、`## Never` 的第一條，以及 `# Collaboration with Nexus` 的第一段，都要和 repo 逐字相同。剛更新過 repo 的話，先執行 `scripts/team-setup.sh` 更新 Nexus 的 skill，再請 Nexus 重寫草稿。
- **`scripts/custom-bot.sh` 說 Orca 還沒有這個 Bot**：先在 Nexus 的對話按下「建立 Bot」。按下前改過卡片上的名稱時，請 Nexus 用新名稱重做草稿。
- **腳本說 `<name> is a core bot`，但 `custom-bots/<name>` 存在**：自訂 Bot 不能取代編制內 Bot，所以腳本處理到它就停下來，兩份都不用；Orca 裡的這個 Bot 沒有改變。
  - 不是你建立的：不要相信它。讀過內容之後刪掉 `custom-bots/<name>/`，並查清楚是什麼程式寫進去的。
  - 是你的 Bot，而更新後的 repo 新增了同名的編制內 Bot：把 `custom-bots/<name>/` 移到 repo 外，從 `bots/team-manifest.local.tsv` 刪掉它的那一列，再請 Nexus 用另一個名稱重新建立。舊的 Bot 在你刪除之前仍可使用。
- **`scripts/custom-bot.sh` 說 `custom-bots/.gitignore` 必須忽略所有檔案**：這個檔案要是一般檔案，有一行只寫 `*`，而且沒有 `!` 開頭的行。改好，或刪掉後再執行一次，腳本會重新建立。
- **`scripts/custom-bot.sh` 說 `git failed`**：在 repo 裡執行 `git status`，照它的訊息處理（例如資料夾屬於另一個使用者）。確認 git 會忽略你的 Bot 之前，腳本不會寫入。

## 檢查目前的設定

```sh
orca bot list --json                 # 十個 Bot（加上你裝的編制外 Bot）、agent、用途摘要
orca automations list --json         # 應為 0 個排程
orca bot chats --bot <Name> --json   # 某個 Bot 的對話
scripts/team-setup.sh --check        # 每個 Bot 的狀態、SOUL、Nexus 的檔案、唯讀權限檢查
```

權限、四處檢視（Look around）、記憶維護、誰可以提問等設定只能在 Orca UI 調整：Bot 頁面右上角齒輪 → 設定。完整的驗收項目見 [`acceptance-checklist.md`](acceptance-checklist.md)。
