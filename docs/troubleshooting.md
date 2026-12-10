# 疑難排解

- **Bot 設定改成「請求核准」，但既有對話仍是完整存取權**：Bot 層級權限只套用到新對話。既有對話要在輸入框左下角的盾牌圖示另外切換，並且從下一則訊息開始生效。
- **想移除 Bot 繼承的 Claude Code 工具**：Orca 的「工具」頁對繼承工具是唯讀的，只能改 Claude Code 的全域設定，這會影響所有 Claude Code 工作階段。
- **Bot 回覆 orchestration 訊息時一直跳出「Allow Bash?」**：在「請求核准」模式下，Bot 用 `orca orchestration reply` 回信也需要核准，這是預期行為。
- **收到「<Bot> ended its turn without answering your question」，稍後又收到真正的回覆**：對方可能還在等你按核准，也可能在等背景子代理（例如較久的研究）回報，Orca 就先發出了這則通知。先看對方的狀態：用 `orca bot chats --bot <Name> --json` 找到對話 ID，再用 `orca agent read <chat id> --limit 5 --json`。狀態是 `working` 或還有待核准的操作，就繼續等，以之後真正的回覆為準。Nexus 收到這則通知時也會這樣確認；真的停了才自己查證並分開標示，之後若收到遲到的回覆會再發更正。
- **已核准的 `orca orchestration send --type handoff` 被擋下**：使用「替我核准」（Claude Code auto mode）的 Bot，交辦可能被 auto mode 擋下，即使你已經在對話中核准。Bot 會回報被擋下，不會換方法重試，也不應該自己繞過。處理方式：
  - 在對話裡逐次明確確認這一次交辦（交給誰、做什麼），再請它重送。
  - 仍被擋下的話，把該 Bot 改成請求核准，交辦時逐次按 Allow。
- **專業 Bot 回覆後，後續訊息回傳 `session_caller_not_live`**：原本那個任務對話可能已經關閉。改用 `--chat new` 開新對話重送，並附上完整的交辦內容，因為新對話看不到之前的脈絡。

## 檢查目前的設定

```sh
orca bot list --json                 # 十個 Bot、agent、用途摘要
orca automations list --json         # 應為 0 個排程
orca bot chats --bot <Name> --json   # 某個 Bot 的對話
```

權限、四處檢視（Look around）、記憶維護、誰可以提問等設定只能在 Orca UI 調整：Bot 頁面右上角齒輪 → 設定。完整的驗收項目見 [`acceptance-checklist.md`](acceptance-checklist.md)。
