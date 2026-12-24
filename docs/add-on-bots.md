# 編制外 Bot

編制外 Bot（add-on bots）是選裝的 Bot，每個只為某一類專案設計。這份說明什麼算編制外、目前有哪些、怎麼安裝，以及怎麼把新的加進這個 repo。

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

| Bot | 預設讀取 | 寫入（須核准） | 你可以這樣說 |
|---|---|---|---|
| Pixel | 專案的美術規格、素材 | 指定的遊戲素材、原始檔與 Blender 腳本 | 「依這份美術規格設計一個新敵人，先給我兩三個方向選」 |
| Balance | 專案的規則、目標與數值資料表 | 指定的數值資料表、自己的模擬腳本 | 「檢查這份掉落表：平均要抽幾次？運氣差的時候要幾次？」 |

**Muse 和 Pixel 的分工**：Muse 負責使用者流程、畫面、UI 元件與設計驗收；Pixel 負責遊戲裡的素材，並提供 Muse 的畫面需要的算圖或圖示。

**驗證到哪裡**：Pixel 與 Balance 是手動建立的。下面透過 manifest 安裝的步驟只用 shell 測試驗證過（假的 `HOME` 和 `orca` stub），還沒有在 Orca 上從頭跑過一次；驗收清單裡這兩個 Bot 的行為測試也還沒有執行。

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
```

只貼你有安裝的。`bot:` 後面是 Bot 在 Orca 裡的名稱。

## 把新的編制外 Bot 加進這個 repo

1. **資料夾**：`bots/<folder>/`，名稱只用 `a-z`、`0-9` 和 `-`，裡面放 `SOUL.md` 和 `avatar.png`。SOUL 的結構見 [`customization.md`](customization.md#soulmd-的結構)；`# Shared Operating Rules` 要和 `bots/shared-operating-rules.md` 逐字相同。和編制內 Bot 的分工寫在它自己的 `# Boundaries`。
2. **manifest**：在 `bots/team-manifest.tsv` 最後的 Add-on bots 區塊加一列，行首加 `#`，欄位之間用 tab。
3. **這份文件**：在[目前的清單](#目前的清單)的兩個表各加一列，[團隊索引的列](#團隊索引的列)也加一列。
4. **驗收清單**：在[編制外 Bot](acceptance-checklist.md#編制外-bot) 加一列行為測試；還沒執行過就寫明。
5. **README**：兩份 README 的「編制外 Bot」各加一行。
6. **`CHANGELOG.md`**：寫在 Unreleased。

不用改：其他 Bot 的 SOUL、共通規範、腳本，以及「十個」這個數字。
