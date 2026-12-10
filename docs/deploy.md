# 部署 SOUL.md

`scripts/deploy.sh` 把 repo 的 `bots/<name>/SOUL.md` 寫到 `~/.orca/bots/<name>/SOUL.md`。第一次建立時的用法見 [runbook 第 2 節](setup-runbook.md#2-部署-soulmd)；這份說明修改 SOUL 之後怎麼部署。

## 修改 SOUL.md

1. 編輯 `bots/<name>/SOUL.md`。改的是共通規範的話，十份都要同步修改，`bots/shared-operating-rules.md` 也要一起改。
2. 在 repo 根目錄用部署腳本寫入：

   ```sh
   scripts/deploy.sh --dry-run --all   # 只顯示差異，不寫入
   scripts/deploy.sh nova atlas        # 部署指定的 Bot
   scripts/deploy.sh --all             # 部署全部十個
   ```

3. 開新的 Home Chat 讓 Bot 讀取新內容；既有對話可能仍保留舊內容（開法見 [runbook 第 4 節](setup-runbook.md#4-開新的-home-chat)）。

## 腳本對每個 Bot 做的事

- 確認 `~/.orca/bots/<name>/` 已存在，而且 SOUL.md 含 `## Never`；否則略過並提示。沒有 `## Never` 可能是 Orca 還沒寫好，也可能是你自己刪掉了；刻意刪掉的話，請自行備份後手動複製。
- Bot 資料夾或 SOUL.md 是 symlink 時略過，不會寫到連結指向的地方。
- 顯示 diff，你輸入 `y` 才寫入；內容相同就不動。既有 SOUL.md 的標題或用途摘要和 repo 不同時（可能是同名但無關的 Bot），會顯示醒目警告，要輸入 Bot 名稱（例如 `nova`）才寫入。
- 寫入前把原本的 SOUL.md 備份成同資料夾的 `SOUL.md.bak-<時間戳>`；同名備份已存在時加上序號，不會覆蓋。要還原時，把備份複製回 `SOUL.md`。
- 先寫到同資料夾的暫存檔再改名，Orca 不會讀到寫一半的檔案。
- 只寫 SOUL.md，不碰 `MEMORY.md`、`memory/`、`AGENTS.md`、`CLAUDE.md`、`bot.json`。

`AGENTS.md`、`CLAUDE.md`、`bot.json` 由 Orca 產生，手動修改會被覆蓋。
