# 變更紀錄

## [1.0.3] - 2026-12-29
- 一鍵設定（MultiVR ▸ 設定專案）新增「SDK 權限」：自動補上相機、麥克風、空間資訊等權限，在 `OculusProjectConfig` 開啟對應的功能，並把黑色的啟動畫面背景改成現實畫面。以前要自己核對，漏掉時頭盔永遠無法定位。你自己加的權限和刻意移除的權限不會被動到。
- 範例場景的後台位址預設值改成場館後台 `192.168.99.200`，在其他網路測試時要換掉。
- 安裝說明補上：安裝時會跳出的視窗、第一次啟動時要先勾選「頭戴式裝置相機」、手勢追蹤的設定步驟，以及更多疑難排解。
- SDK 執行時的程式沒有變動，從 1.0.2 更新不需要改程式。

## [1.0.2] - 2026-12-28
- 工作人員結束遊戲時，SDK 現在會自動關閉 App，頭盔回到 Lobby。以前沒有訂閱 `WSMessage_CloseGame` 的場景（包括範例場景）不會關閉。已經訂閱這個事件的遊戲行為不變，由你的程式呼叫 `QuitGame()`。關閉前要先做其他事、但目前是用 `OnWSOnMeesage` 比對 `disconnect` 的，請改成訂閱 `WSMessage_CloseGame`，否則 App 會立即關閉。
- 新增 `Documentation~/guide/content-server.md`〈Content Server 製作〉：要接收的指令、要回報的狀態、連線方式、範例程式與自我檢查。
- 文件更正：開始與暫停只會送給 Content Server，頭盔不會收到，`OnWebAction_StartGame`、`OnWebAction_PauseGame`、`OnUpdateGameStatus` 不會觸發。

## [1.0.1] - 2026-12-22
- 移除用不到的圖片／儲存空間權限（READ_MEDIA_IMAGES、READ_EXTERNAL_STORAGE）。
- 工作人員結束遊戲（後台送 `headset_game_backend_command` 的 `disconnect`）時，現在會觸發 `WSMessage_CloseGame`，跟 Unreal 版一樣；請在這個事件裡關閉 App，見 `Documentation~/guide/multiplayer.md`〈結束遊戲〉。以前觸發的是 `OnWSConnectClose`，現在 `OnWSConnectClose` 只代表與後台的連線關閉：**原本用 `OnWSConnectClose` 關閉 App 的，要改成訂閱 `WSMessage_CloseGame`**。照舊版文件用 `OnWSOnMeesage` 比對 `disconnect` 的寫法仍然有效。
- 一鍵設定（MultiVR ▸ 設定專案）新增「目標機型」：只留 Quest 3 / 3S，同時改 OpenXR Meta Quest Support、`OculusProjectConfig`、已存在的 `AndroidManifest.xml`。定位要用 Quest 3 / 3S 的相機，其他機型裝得上但不會定位。
- README 補上 Lobby（頭盔待機程式）的下載與安裝連結、「遊戲必須自己關閉 App」提醒；必讀提醒整理成「打包上線前必做」清單，目錄加上〈結束遊戲〉；回報問題改附 `adb logcat -d` 存下的 log 檔。
- 安裝說明〈核對權限〉補上啟動畫面背景要設成 Passthrough (Contextual)。
- AI 安裝 skill：從舊版更新時刪掉 manifest 裡的兩個舊權限（使用者程式碼有用到時先問）、找出用到 `OnWSConnectClose` 的程式碼；完成回報時提醒安裝 Lobby、接上結束遊戲（`WSMessage_CloseGame`）。更新時保留上次的備份和 log、備份 `AndroidManifest.xml`、沿用目前的手勢追蹤設定和舊範例場景填的伺服器資訊；文件改給 GitHub 網址。另外補上啟動畫面背景改成現實畫面（Meta 規定 MR App 不能用黑色）、支援機型只留 Quest 3 / 3S（拿掉 Quest、Quest 2、Quest Pro）、列出更多無害的 log 訊息、改用 `aapt dump badging` 檢查 APK。

## [1.0.0] - 2026-12-14
- 第一版。
- ArUco 標記定位：Quest 3 / 3S 雙眼相機偵測、第一次定位站定判定、離群過濾、延遲補償、yaw 自動修正。
- 多人同步：WebSocket + UDP 同步玩家位置、遠端玩家平滑顯示。
- 危險區自動通透、緊急警報事件。
