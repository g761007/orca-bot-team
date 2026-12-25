# 編制外 Bot

編制外 Bot（add-on bots）是選裝的 Bot，每個只為某一類專案設計。這份說明什麼算編制外、目前有哪些、怎麼安裝、怎麼請 Nexus 幫你做一個自己的，以及怎麼把新的加進這個 repo。

## 正式編制和編制外

| | 正式編制（core team） | 編制外 Bot（add-on bots） |
|---|---|---|
| 適合誰 | 幾乎每個產品或工程專案都用得到 | 只有某一類專案用得到，例如遊戲 |
| 預設安裝 | 是 | 否，需要時才安裝 |
| 算在團隊人數裡 | 是，十個 | 否 |
| 列在哪裡 | 共通規範的 Team 那一行、Nexus 的 SOUL、`bots/team-manifest.tsv` | `bots/team-manifest.tsv` 裡註解掉的列；安裝後列在 Nexus 的團隊索引 |
| 共通規範、權限預設 | 相同 | 相同 |
| 協調者 | Nexus | Nexus，只在專案需要時諮詢它 |

加入新的編制外 Bot 時，不需要改其他 Bot 的 SOUL：共通規範和 Nexus 的 SOUL 只寫「編制外 Bot 列在團隊索引」，不寫名字。

## 目前的清單

| Bot | 用在 | 做什麼 | SOUL |
|---|---|---|---|
| <img src="../bots/pixel/avatar.png" width="40" alt="Pixel 的頭像"> Pixel | 遊戲專案 | 遊戲美術：用 Blender 建模、綁骨架、做動畫並匯出遊戲裡的素材，對照已核准的美術規格檢查 | [`bots/pixel/SOUL.md`](../bots/pixel/SOUL.md) |
| <img src="../bots/balance/avatar.png" width="40" alt="Balance 的頭像"> Balance | 遊戲專案 | 遊戲數值與系統設計：戰鬥數值、難度、經濟與隨機獎勵，每個提案都附計算或模擬 | [`bots/balance/SOUL.md`](../bots/balance/SOUL.md) |
| <img src="../bots/echo/avatar.png" width="40" alt="Echo 的頭像"> Echo | 遊戲專案 | 遊戲音效與音樂：規劃、製作並剪輯音效和音樂，量測每個檔案的音量、長度和循環，並記錄來源與授權 | [`bots/echo/SOUL.md`](../bots/echo/SOUL.md) |

| Bot | 預設讀取 | 寫入（須核准） | 你可以這樣說 |
|---|---|---|---|
| Pixel | 專案的美術規格、素材 | 指定的遊戲素材、原始檔與 Blender 腳本 | 「依這份美術規格設計一個新敵人，先給我兩三個方向選」 |
| Balance | 專案的規則、目標與數值資料表 | 指定的數值資料表、自己的模擬腳本 | 「檢查這份掉落表：平均要抽幾次？運氣差的時候要幾次？」 |
| Echo | 專案的故事與調性、事件清單、現有的聲音與音訊設定 | 核准的輸出資料夾裡的音檔、自己的腳本、表格與筆記 | 「幫這個遊戲規劃音效，先給我兩三個方向，各附一小段試聽」 |

**Muse 和 Pixel 的分工**：Muse 負責使用者流程、畫面、UI 元件與設計驗收；Pixel 負責遊戲裡的素材，並提供 Muse 的畫面需要的算圖或圖示。

**Pixel 和 Echo 的分工**：有安裝 Echo 時，聲音都找 Echo，包括聲音清單，Pixel 只管看得到的。Echo 交出音檔和對照表，遊戲裡的播放由 Builder 實作。加入編制外 Bot 不改其他 Bot 的 SOUL，所以 Pixel 的 SOUL 沒有變；沒有安裝 Echo 時，Pixel 仍然可以準備聲音清單。

**Echo 聽不到聲音**：它只能量測，例如音量、峰值、長度和循環接點，不能判斷好不好聽。好不好聽由你試聽決定。

**Echo 的聲音從哪裡來**：Echo 用程式合成聲音、剪輯錄音，或找授權允許商用的素材，會用到 Python 和 ffmpeg。AI 生成的只算草稿；下載、註冊、購買和花點數的工具，每次都要你核准。

**驗證到哪裡**：Pixel 與 Balance 是作者手動建立的，Echo 是作者用[自訂 Bot](#自訂-bot) 的做法做的；你安裝時，三個都是透過 manifest。下面的安裝步驟只用 shell 測試驗證過（假的 `HOME` 和 `orca` stub），還沒有在 Orca 上從頭跑過一次；驗收清單裡這三個 Bot 的行為測試也還沒有執行。

## 安裝一個編制外 Bot

先完成正式編制的十個 Bot（[runbook](setup-runbook.md)）。以下以 Pixel 為例，指令都在 repo 根目錄執行。

1. **啟用它的列**：把 `bots/team-manifest.tsv` 複製成 `bots/team-manifest.local.tsv`（git 不追蹤），在複本裡拿掉 `#Pixel` 那一列行首的 `#`。已經有自己的 `team-manifest.local.tsv` 的話，把那一列加進去就好；這份存在時，腳本只讀這份。
2. **建立 Bot**：二選一。
   - 請 Nexus「安裝團隊」：它只會為還不存在的 Bot 送出「建立 Bot」卡片（[用 Nexus 快速建立](setup-runbook.md#用-nexus-快速建立)第 4–6 步）。
   - 照 [runbook 第 1 節](setup-runbook.md#1-建立十個-bot-並設定)手動建立。

   新 Bot 建立時是**完整存取權**：建立後立刻在齒輪設定權限、關閉四處檢視、把記憶維護改成每週，先不要交代工作。
3. **部署 SOUL**：執行 `scripts/team-setup.sh`，或只部署它：`scripts/deploy.sh pixel`。
4. **加進 Nexus 的團隊索引**：打開 `~/.orca/bots/nexus/memory/team-directory.md`，把[下面](#團隊索引的列)對應的列貼到表格最後，再把 `<pixel-bot-id>` 換成 `orca bot list --json` 裡的 ID。也可以保留占位符，再執行一次 `scripts/team-setup.sh`，它會顯示 diff，等你輸入 `y` 才填入。腳本不會自己加列；少了這一列時，`--check` 仍會顯示 `filled`。
5. **開新的 Home Chat**：在新 Bot 的 Home Chat 請它開新的（[runbook 第 4 節](setup-runbook.md#4-開新的-home-chat)），換掉仍是完整存取權的第一個 Home Chat。
6. **頭像和群組**：[runbook 第 5 節](setup-runbook.md#5-頭像)和[第 6 節](setup-runbook.md#6-群組)。
7. **驗收**：`scripts/team-setup.sh --check`，以及[驗收清單的編制外 Bot](acceptance-checklist.md#編制外-bot)。

### 團隊索引的列

```markdown
| Pixel | <pixel-bot-id> | Game art: in-game 3D and 2D assets, rigging, animation | Active | `bot:Pixel` |
| Balance | <balance-bot-id> | Game balance and systems: combat numbers, difficulty, economy | Active | `bot:Balance` |
| Echo | <echo-bot-id> | Game sound and music: sound effects, music, measurements, license records | Active | `bot:Echo` |
```

只貼你有安裝的。`bot:` 後面是 Bot 在 Orca 裡的名稱。

## 自訂 Bot

現有的 Bot 都不合用時，可以請 Nexus 幫你設計一個。自訂 Bot 也是編制外 Bot：遵守同一份共通規範，由 Nexus 協調，只留在你自己的電腦上。

**驗證到哪裡**：腳本用 shell 測試驗證過（假的 `HOME` 和 `orca` stub）。真正的卡片和終端機的檔案步驟用過一次，做出 Echo；照 skill 走完每一步的整個流程，還沒有從頭到尾跑過。

先決條件：Nexus 已經裝好 `create-bot` skill。執行 `scripts/team-setup.sh`，在它的 diff 之後輸入 `y`，再替 Nexus 開新的 Home Chat。

1. **跟 Nexus 說你要什麼**：在 Nexus 的 Home Chat 或你自己開的 Nexus 對話，親自輸入例如「我想要一個幫我寫版本說明的 Bot」。Nexus 只採用你在那裡親自輸入的訊息，包括每一次回答和核准。
2. **先看有沒有現成的**：已安裝的 Bot 或 repo 附的編制外 Bot 已經能做的話，Nexus 會直接說，並建議用現成的。
3. **回答幾個問題**：做什麼、交回什麼、能不能改東西、可以寫在哪裡、不能做什麼、和最接近的 Bot 怎麼分工、名稱。沒有特別說的話，預設是只讀取和回報。
4. **核准草稿**：Nexus 把草稿存在自己的資料夾（`~/.orca/bots/nexus/drafts/<folder>/SOUL.md`），顯示全文，等你核准。它會把第 3 行（用途）另外列出來：**這一行在你按下「建立 Bot」時就生效**，比終端機那一步早，而且新 Bot 的第一輪對話是完整存取權。它只該說明這個 Bot 是什麼、做什麼，最多 400 個字元；裡面有指示、指令、網址或路徑時，不要核准。
5. **按一次「建立 Bot」**：按之前，先比對卡片上的用途和你核准的那一行；不一樣就不要按，告訴 Nexus。卡片上的名稱和用途不要改。新 Bot 建立時是**完整存取權**，它的第一個 Home Chat 改完設定後也仍然是：立刻在齒輪設定權限、關閉四處檢視、把記憶維護改成每週，先不要交代工作。完成後告訴 Nexus「done」，再回答它的權限確認。
6. **在終端機安裝**：

   ```sh
   scripts/custom-bot.sh <folder>
   ```

   它顯示整份草稿和 manifest 要加的一列，你輸入 `y` 才寫入；接著 `scripts/deploy.sh` 顯示 Bot 目前的 SOUL 會怎麼變，再問一次。**草稿是 Bot 寫的，會變成新 Bot 的指令，請整份讀過再按 `y`。** 第一次執行時，它也會建立 `custom-bots/.gitignore`。
7. **開新的 Home Chat**，確認盾牌圖示，再告訴 Nexus「done」。Nexus 會把新 Bot 加進自己的團隊索引，給你兩三個行為測試，並列出剩下要手動做的事（頭像、群組）。

### 檔案放在哪裡

| 檔案 | 內容 | git |
|---|---|---|
| `custom-bots/<folder>/SOUL.md` | 你核准的內容，`deploy.sh` 從這裡部署 | 忽略 |
| `custom-bots/.gitignore` | 只有一行 `*`。切到還沒有 `custom-bots/` 忽略規則的分支時，你的 Bot 也不會被 commit | 忽略 |
| `bots/team-manifest.local.tsv` | 本機 manifest，多一列你的 Bot。原本沒有的話，會先複製 `bots/team-manifest.tsv` | 忽略 |

- `scripts/deploy.sh --all` 和 `scripts/team-setup.sh --check` 都包含你的 Bot。`--check` 會在來自 `custom-bots/` 的 Bot 後面標出來源。
- `git pull` 不會動到這些檔案。
- 日後 repo 出現同名的**編制外 Bot** 時，仍以你的那一份為準，但 `scripts/deploy.sh` 會先警告，要輸入 Bot 名稱才寫入。要改用 repo 附的那一份：把 `custom-bots/<folder>/` 移出 clone，保留本機 manifest 的那一列，再執行 `scripts/deploy.sh <folder>`；內容有更新時，再開新的 Home Chat。
- **編制內 Bot**（`bots/team-manifest.tsv` 裡啟用的）不能用 `custom-bots/` 取代。`custom-bots/` 裡有同名資料夾時，腳本處理到這個 Bot 就停下來，兩份都不用。日後的版本新增了和你的 Bot 同名的編制內 Bot 時也一樣，處理方式見[疑難排解](troubleshooting.md)。
- 有了本機 manifest 之後，腳本只讀這份。repo 的 manifest 之後有新的列時，要自己加進來。
- git 不追蹤，所以沒有備份；重要的話請自己備份 `custom-bots/`。`git clean -fdx` 會刪掉 `custom-bots/` 和本機 manifest。
- **不要把密碼、金鑰、token、個人資料或私人專案名稱寫進 SOUL**。SOUL 是一般文字檔，內容也會送給代理程式使用的模型。
- 腳本寫入前會用 `git check-ignore` 確認 SOUL 和本機 manifest 真的被忽略；沒有被忽略，或 git 本身執行失敗，就不寫入。已經有 `custom-bots/.gitignore` 時不會改它，但它必須能忽略所有檔案，否則停下來。

### 腳本怎麼處理草稿

草稿由 Bot 寫成，所以當成不可信的輸入：

- 資料夾名稱只能用 `a-z`、`0-9` 和 `-`，而且不能是 repo 已有的 Bot。
- 草稿、它上層的任何資料夾，或要寫入的位置是 symlink 時，拒絕執行。
- 含有控制字元、終端機跳脫序列、看不見的字元、改變文字方向的字元，或無效的 UTF-8 時，拒絕執行。emoji 也可能因此被拒絕。
- 用途（第 3 行）最多 400 個字元。
- 共通規範、`## Never` 的第一條，以及 `# Collaboration with Nexus` 的第一段，必須和 repo 逐字相同。`## Never` 必須是最後一節，裡面每一行都以 `- ` 開頭。
- 草稿只讀一次，檢查、顯示和寫入都用同一份內容。你在讀的時候檔案被改掉，也不會影響寫入的內容；要被取代的檔案或 manifest 在這段時間有變動時，腳本會停下來。
- 無法顯示差異時（例如 `diff` 執行失敗），不會詢問，也不會寫入。
- 不執行草稿裡的任何內容，也不會替你建立 Bot。

擋不了的事：腳本不會判斷草稿的內容好不好，形狀相近的字母（例如不同語言的 a）也分不出來。請自己讀過。

### 之後要修改或移除

- **修改**：請 Nexus 改草稿，核准後再執行一次 `scripts/custom-bot.sh <folder>`，不需要新的卡片。改完開新的 Home Chat。改了用途那一行或名稱的大小寫時，`scripts/deploy.sh` 會警告，要輸入資料夾名稱才寫入。
- **改名**：換成不同的名稱就是新的 Bot，從頭走一次流程，再移除舊的。
- **移除**：在 Orca 刪除 Bot，刪掉 `bots/team-manifest.local.tsv` 裡它的那一列和 `custom-bots/<folder>/`，再請 Nexus 從團隊索引拿掉。
- **分享給別人**：確認沒有私人資料之後，照下一節把它加進 repo。

## 把新的編制外 Bot 加進這個 repo

1. **資料夾**：`bots/<folder>/`，名稱只用 `a-z`、`0-9` 和 `-`，裡面放 `SOUL.md` 和 `avatar.png`。SOUL 的結構見 [`customization.md`](customization.md#soulmd-的結構)；`# Shared Operating Rules` 要和 `bots/shared-operating-rules.md` 逐字相同。和編制內 Bot 的分工寫在它自己的 `# Boundaries`。
2. **manifest**：在 `bots/team-manifest.tsv` 最後的 Add-on bots 區塊加一列，行首加 `#`，欄位之間用 tab。
3. **這份文件**：在[目前的清單](#目前的清單)的兩個表各加一列，[團隊索引的列](#團隊索引的列)也加一列。
4. **驗收清單**：在[編制外 Bot](acceptance-checklist.md#編制外-bot) 加一列行為測試；還沒執行過就寫明。
5. **README**：兩份 README 的「編制外 Bot」各加一行。
6. **`CHANGELOG.md`**：寫在 Unreleased。

不用改：其他 Bot 的 SOUL、共通規範、腳本，以及「十個」這個數字。
