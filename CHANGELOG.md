# 變更紀錄

## [1.0.1] - 2026-12-22
- 移除用不到的圖片／儲存空間權限（READ_MEDIA_IMAGES、READ_EXTERNAL_STORAGE）。
- 工作人員結束遊戲（後台送 `headset_game_backend_command` 的 `disconnect`）時，現在會觸發 `WSMessage_CloseGame`，跟 Unreal 版一樣；請在這個事件裡關閉 App，見 `Documentation~/guide/multiplayer.md`〈結束遊戲〉。以前觸發的是 `OnWSConnectClose`，現在 `OnWSConnectClose` 只代表與後台的連線關閉。
- README 補上 Lobby（頭盔待機程式）的下載與安裝連結。
- AI 安裝 skill：從舊版更新時刪掉 manifest 裡的兩個舊權限；完成回報時提醒安裝 Lobby、接上結束遊戲（`WSMessage_CloseGame`）。

## [1.0.0] - 2026-12-14
- 第一版。
- ArUco 標記定位：Quest 3 / 3S 雙眼相機偵測、第一次定位站定判定、離群過濾、延遲補償、yaw 自動修正。
- 多人同步：WebSocket + UDP 同步玩家位置、遠端玩家平滑顯示。
- 危險區自動通透、緊急警報事件。
