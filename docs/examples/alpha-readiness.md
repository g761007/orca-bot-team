# Example: getting a local macOS app ready for Alpha

*Condensed from a real session; product names removed. Security findings are listed by type only.*

[繁體中文](#繁體中文)

The owner asked Nexus to assess a local macOS app and get it to an Alpha that other people could test.

| Step | Bot | Output | Your call |
|---|---|---|---|
| 1. Goal | Nexus | Takes the request: assess the app's progress and get it to an Alpha others can test | You set the goal |
| 2. Three read-only checks, in parallel | Atlas | A plan | — |
| | Critic | Health check: ran the project's existing unit and E2E test suites (several hundred tests; all passed; no bot wrote them) | — |
| | Sentinel | Security and privacy review. Two kinds of issues: one in distribution and first launch, and data flows to disclose to testers in advance | — |
| 3. Decisions | — | — | You decide four things: whether to pay for code signing, where the feedback channel lives, how to close M1, and whether to accept a permission trade-off |
| 4. Fix and package | Builder, then Critic and Sentinel | Builder fixes and packages the app according to the plan. Critic and Sentinel cross-review it and find two more kinds of issues: one in packaging and code signing, and sensitive data that could appear in error messages. Builder fixes them and rebuilds | You approve the handoff |
| 5. Upgrade and rollback drill | Watchdog | Rehearses upgrade and rollback in an isolated environment, confirms that data migrates safely, and writes the steps testers follow | You approve the handoff |
| 6. Tester docs | Librarian | Writes the tester docs from Sentinel's review and Watchdog's results | You approve the handoff |
| 7. Final test, merge and release | — | The final clean-account test, the merge and the release | Left to you |

What to notice:

- Every handoff waited for the owner's approval.
- The bots reviewed each other's work, and the issues they found were real.
- The final clean-account test, the merge and the release are left to the owner.

## 繁體中文

*由真實工作階段精簡，已移除產品名稱。資安發現只列類型。*

使用者請 Nexus 評估一個本機 macOS App 的進度，並讓它進入可以交給別人測試的 Alpha。

| 步驟 | 負責的 Bot | 產出 | 你在哪裡拍板 |
|---|---|---|---|
| 1. 目標 | Nexus | 接下需求：評估 App 的進度，讓它進入可以交給別人測試的 Alpha | 你訂目標 |
| 2. 同時做三個唯讀檢查 | Atlas | 擬出計畫 | — |
| | Critic | 健康檢查：執行專案原有的單元測試與 E2E 測試（數百個，全部通過，不是 Bot 寫的） | — |
| | Sentinel | 安全與隱私審查，找到兩類問題：發布與首次開啟的問題，以及需要事先告知測試者的資料流向 | — |
| 3. 決定 | — | — | 你決定四件事：要不要付費簽章、回饋管道放哪裡、M1 怎麼結案、要不要接受某個權限取捨 |
| 4. 修正與打包 | Builder，接著 Critic 與 Sentinel | Builder 依計畫修正並打包。Critic 與 Sentinel 交叉審查，又找到兩類問題：打包與簽章的問題，以及敏感資料可能出現在錯誤訊息中。Builder 修正後重建 | 你核准交接 |
| 5. 升級與退版演練 | Watchdog | 在隔離環境演練升級與退版，確認資料可以安全遷移，並寫出測試者照著做的步驟 | 你核准交接 |
| 6. 測試者文件 | Librarian | 依據 Sentinel 的審查與 Watchdog 的結果，撰寫測試者文件 | 你核准交接 |
| 7. 最後實測、合併與發布 | — | 最後的乾淨帳號實測、合併與發布 | 由你負責 |

值得注意的地方：

- 每次交接都等使用者核准。
- Bot 之間互相審查，發現的問題都是真實的。
- 最後的乾淨帳號實測、合併與發布由使用者本人負責。
