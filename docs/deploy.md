# 部署 SOUL.md

`scripts/deploy.sh` 把 repo 的 `bots/<name>/SOUL.md` 寫到 `~/.orca/bots/<name>/SOUL.md`；[自訂 Bot](add-on-bots.md#自訂-bot) 的來源是 `custom-bots/<name>/SOUL.md`。第一次建立時的用法見 [runbook 第 2 節](setup-runbook.md#2-部署-soulmd)；這份說明修改 SOUL 之後怎麼部署。

## 修改 SOUL.md

1. 編輯 `bots/<name>/SOUL.md`。改的是共通規範的話，每份 SOUL 都要同步修改（包括編制外 Bot），`bots/shared-operating-rules.md` 也要一起改。
2. 在 repo 根目錄用部署腳本寫入：

   ```sh
   scripts/deploy.sh --dry-run --all   # 只顯示差異，不寫入
   scripts/deploy.sh nova atlas        # 部署指定的 Bot
   scripts/deploy.sh --all             # 部署 manifest 裡的全部 Bot
   ```

3. 開新的 Home Chat 讓 Bot 讀取新內容；既有對話可能仍保留舊內容（開法見 [runbook 第 4 節](setup-runbook.md#4-開新的-home-chat)）。

## 腳本對每個 Bot 做的事

- 確認 `~/.orca/bots/<name>/` 已存在，而且 SOUL.md 含 `## Never`；否則略過並提示。沒有 `## Never` 可能是 Orca 還沒寫好，也可能是你自己刪掉了；刻意刪掉的話，請自行備份後手動複製。
- Bot 資料夾或 SOUL.md 是 symlink 時略過，不會寫到連結指向的地方。
- 顯示 diff，你輸入 `y` 才寫入；內容相同就不動。既有 SOUL.md 的標題或用途摘要和 repo 不同時（可能是同名但無關的 Bot），會顯示醒目警告，要輸入 Bot 名稱（例如 `nova`）才寫入。自訂 Bot 和 repo 附的編制外 Bot 同名時也一樣。無法顯示 diff 時停下來，不詢問。
- 要部署的編制內 Bot（`bots/team-manifest.tsv` 裡啟用的）在 `custom-bots/` 有同名資料夾時，在問第一個問題之前就停下來，兩份都不部署。處理方式見[疑難排解](troubleshooting.md)。
- 寫入前把原本的 SOUL.md 備份成同資料夾的 `SOUL.md.bak-<時間戳>`；同名備份已存在時加上序號，不會覆蓋。要還原時，把備份複製回 `SOUL.md`。
- 先寫到同資料夾的暫存檔再改名，Orca 不會讀到寫一半的檔案。
- 來源檔案只讀一次，顯示和寫入用同一份內容。diff 裡的控制字元會顯示成 `?`；自訂 Bot 的 SOUL 含有可能隱藏文字的字元時，直接略過不部署。
- 只寫 SOUL.md，不碰 `MEMORY.md`、`memory/`、`AGENTS.md`、`CLAUDE.md`、`bot.json`。

`AGENTS.md`、`CLAUDE.md`、`bot.json` 由 Orca 產生，手動修改會被覆蓋。

## Bot 清單：`bots/team-manifest.tsv`

`deploy.sh --all` 部署的 Bot 來自 `bots/team-manifest.tsv` 的 `folder` 欄。repo 根目錄有 `bots/team-manifest.local.tsv` 時，改用那份（git 不追蹤，放你自己的組合，例如混用 claude 與 codex）。指定的 Bot 不在 manifest 裡時，腳本會拒絕。`#` 開頭的列會略過；編制外 Bot 的列預設就是這樣，要在 `bots/team-manifest.local.tsv` 拿掉行首的 `#` 才會部署和檢查，見 [`add-on-bots.md`](add-on-bots.md)。

## `scripts/team-setup.sh`

[快速建立](setup-runbook.md#用-nexus-快速建立)用的腳本，包住 `deploy.sh` 並加上 Nexus 的檔案步驟。只會執行 `orca bot list --json` 和 `orca --version`，不寫 Orca 的資料庫、`bot.json` 或設定。

```sh
scripts/team-setup.sh             # 檔案步驟，然後顯示狀態
scripts/team-setup.sh --check     # 只顯示狀態，不寫入
scripts/team-setup.sh --commands  # 列出 Nexus 的 install-team skill 要執行的 orca 指令，不寫入
```

不加選項時依序做：

1. **部署 SOUL**：執行 `scripts/deploy.sh --all`，規則同上。
2. **安裝 Nexus 的兩個 skill**：把 `bots/nexus/skills/` 裡 `install-team` 和 `create-bot` 的 `SKILL.md`（`{{REPO_ROOT}}` 換成這個 repo 的路徑，`{{SHARED_OPERATING_RULES}}` 換成共通規範）寫到 `~/.orca/bots/nexus/skills/<skill>/SKILL.md`。兩個分開顯示 diff、分開詢問，輸入 `y` 才寫入，拒絕其中一個不影響另一個；已存在時先備份成 `SKILL.md.bak-<時間戳>`；內容相同就不動；路徑上有 symlink 就略過。
3. **Nexus 初始記憶**：和 [runbook 第 3 節](setup-runbook.md#3-nexus-初始記憶)相同的保護：Nexus 的 `MEMORY.md` 要和另一個團隊 Bot 的 `MEMORY.md`（Orca 給新 Bot 的預設）相同，而且 `memory/` 是空的，才顯示 diff 並等你輸入 `y`。只有 Nexus 時沒有可以比對的 Bot，會等到下一次執行。記憶已被改過就不動。
4. **團隊索引**：初始記憶已部署、manifest 的每個 Bot 都是 `Created` 時，把 `memory/team-directory.md` 的 `<YYYY-MM-DD>`、`<version>` 和 `<folder>-bot-id` 占位符換成實際的值，顯示 diff，輸入 `y` 才寫入，並先備份。只換占位符；沒有占位符時不動。

再執行一次不會重複寫入：內容一致的檔案顯示 `Already up to date.` 或狀態相同，不會再詢問。

`--check` 的結束代碼：0 全部完成；1 還有缺漏；3 可選的權限檢查發現有 Bot 不是替我核准或請求核准；2 是錯誤（例如 manifest 格式不對）。權限檢查讀的是沒有公開文件的資料庫 schema（見 [runbook 第 7 節](setup-runbook.md#7-驗證)），讀不到時顯示 `UNKNOWN`，不算通過。設定檔資料庫不在預設位置時，用 `ORCA_PROFILE_DB=<路徑>` 指定。

## `scripts/custom-bot.sh`

安裝 Nexus 起草的[自訂 Bot](add-on-bots.md#自訂-bot)。只會執行 `orca bot list --json`，不會建立 Bot。寫入 `custom-bots/<folder>/SOUL.md`、`custom-bots/.gitignore`（第一次）和 `bots/team-manifest.local.tsv`。

```sh
scripts/custom-bot.sh <folder>             # 顯示草稿，輸入 y 才寫入，再執行 deploy.sh
scripts/custom-bot.sh --commands <folder>  # 檢查草稿，列出 Nexus 接下來要執行的一行 orca 指令，不寫入
```

結束代碼：0 完成；1 還沒完成（例如 Bot 還沒建立，或你沒有輸入 `y`）；2 拒絕執行或錯誤。

## 測試

`scripts/tests/team-setup.test.sh` 測試三個腳本（需要 `jq`、`sqlite3` 與 `git`）。測試在暫存資料夾複製 repo，使用假的 `HOME`、假的 `~/.orca/bots` 和印出固定 `orca bot list --json` 的 `orca` stub，不會碰到真正的 `~/.orca`。
