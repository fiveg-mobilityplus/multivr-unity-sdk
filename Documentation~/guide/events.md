# 事件

[← 返回文件首頁](../../README.md#目錄)

所有事件都在 `MultiVRGIS.Instance`。訂閱與取消訂閱的寫法見[訂閱事件](headset.md#3-訂閱事件)。

## 連線

| 事件 | 參數 | 觸發時機 |
|------|------|----------|
| `OnWSConnected` | — | 連上後台 |
| `OnWSConnectClose` | — | 與後台的連線關閉 |
| `OnWSOnMeesage` | `string` | 收到任何原始訊息，事件名稱的拼字就是 `Meesage` |

> **斷線後不會自動重連。** SDK 只在啟動時嘗試連線 5 次。連線成功後若中斷，請提示玩家重新啟動 App。要判斷連線失敗，請確認 `OnWSConnected` 是否在預期時間內觸發。

## 定位

| 事件 | 參數 | 觸發時機 |
|------|------|----------|
| `OnSystemReady` | — | 首次定位完成，可以開始體驗。只觸發一次，重新定位後不會再觸發 |
| `OnDetectAruco` | `Vector3` 位置、`Vector3` 旋轉、`bool` 是否由柱子標記驅動 | 每次定位結果。位置單位是公尺，旋轉只有 y 軸有意義 |
| `OnCameraBlock` | — | 頭盔相機被遮住 |
| `OnRequestResyncPose` | — | 開始重新定位 |

## 玩家與遊戲

| 事件 | 參數 | 觸發時機 |
|------|------|----------|
| `OnDetectNearbyUserData` | `List<User>` | 收到附近玩家的位置，持續觸發 |
| `OnWebAction_StartGame`、`OnWebAction_PauseGame`、`OnUpdateGameStatus` | — | 目前的後台不會送給頭盔，不會觸發。開始與暫停由 [Content Server](content-server.md#要接收的指令) 接收 |
| `WSMessage_CloseGame` | — | 工作人員結束遊戲。沒有訂閱時 SDK 會自動關閉 App，有訂閱就要自己呼叫 `QuitGame()`，見[結束遊戲](multiplayer.md#結束遊戲) |
| `WSMessage_StartGame` | `string` × 4、`int` | 後台派發遊戲的訊息，供待機程式使用，一般遊戲內容不需要訂閱 |
| `OnTemperatureGet` | `int` | 收到場館氣溫 |

## 緊急警報

| 事件 | 參數 | 觸發時機 |
|------|------|----------|
| `OnEmergencyAlert` | `EmergencyAlertData` | 收到緊急警報，SDK 已自動回覆確認 |
| `OnEmergencyClear` | `EmergencyClearData` | 警報解除 |

### 緊急警報 UI 建議

| Level | 建議 UI |
|-------|---------|
| `CRITICAL` | 全螢幕強制遮罩加音效，玩家無法關閉 |
| `WARNING` | 警告 UI 覆蓋，遊戲暫停 |
| `NOTICE` | 角落通知，不中斷遊戲 |

- 顯示文字一律用 `Instruction`，`Cause` 只用來決定圖示或音效。
- 收到 `OnEmergencyClear` 時**一律清除所有警報 UI**，`AlertId` 可能是空字串，不需要比對。

[![緊急警報 UI 的事件接法。發出警報時依 Level 顯示 UI 與 Instruction，解除警報時清除所有警報 UI。](../images/multivr/emergency-ui.svg)](../images/multivr/emergency-ui.svg)

[← 返回文件首頁](../../README.md#目錄)
