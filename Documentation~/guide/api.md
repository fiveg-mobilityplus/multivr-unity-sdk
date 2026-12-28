# API 參考

[← 返回文件首頁](../../README.md#目錄)

本頁列出內容開發會用到的公開成員。未列出的公開方法由 SDK 內部使用，請不要呼叫。

## MultiVRGIS

以 `MultiVRGIS.Instance` 取得。連線在取得權限後自動開始。

### 狀態回報

| 方法 | 說明 |
|------|------|
| `SetContentServerState(string state, string error = "")` | 回報這台頭盔與 Content Server 的連線狀態：`connecting`、`connected`、`disconnected`、`failed`。用法見[頭盔連到 Content Server](content-server.md#頭盔連到-content-server) |

### 定位

| 方法 | 說明 |
|------|------|
| `RequestResyncPose()` | 重新執行一次首次定位，校正朝向。完成前會暫停上傳位置，也不會再次觸發 `OnSystemReady` |
| `GetZoneState(Vector3 pos)` | 回傳位置相對危險區（牆、柱）的狀態：`Safe`、`Warning`、`Danger` |

### 玩家

| 方法 | 說明 |
|------|------|
| `FindUser(string userId)` | 以頭盔 ID（預設是區網 IP）查詢角色，回傳是否找到與角色物件 |
| `HideAllUsers()` | 隱藏目前所有其他玩家的角色。收到下一筆位置資料時會再次顯示，不能用來長時間隱藏 |

### 不需要呼叫

| 方法 | 原因 |
|------|------|
| `StartSystem`、`StartConnectUDP` | 取得權限後會自動連線，重複呼叫會建立多餘的連線 |
| `WSSend_GameStatus`、`WSSend_Prohress` | 遊戲狀態與載入進度由 [Content Server](content-server.md#要回報的狀態) 回報，頭盔重複回報會互相覆蓋 |
| `GetHeadsetIDBySN` | 只能查詢 SDK 內建的頭盔對照表，不適用於你的頭盔 |
| `UDPSendHeadsetData` | `MultiVRComponent` 會自動上傳位置 |
| `OnSystemReadyFunc`、`OnSlamResult`、`FeedSlamPose` | 由定位流程呼叫 |

## MultiVRComponent

| 方法 | 說明 |
|------|------|
| `SetAutoZonePassthrough(bool enable)` | 開關靠近危險區時的自動透視，預設開啟 |
| `SetMetaPassthroughOpacity(float opacity)` | 設定透視的基礎透明度，0 是關閉，1 是完全透視 |

| 事件欄位 | 說明 |
|------|------|
| `On Relocalize Flash` | 位置大幅校正、直接移動過去時觸發，可以接閃爍過場 |

## 資料型別

| 型別 | 內容 |
|------|------|
| `User` | `ClientId`、`Position`、`Rotation` |
| `EMultiVRZoneState` | `Safe`、`Warning`、`Danger` |
| `EEmergencyLevel` | `NOTICE`、`WARNING`、`CRITICAL` |
| `EEmergencyCause` | `CUSTOM`、`FIRE`、`EARTHQUAKE`、`EVACUATION` |
| `EmergencyAlertData` | `AlertId`、`Level`、`Cause`、`Instruction`、`Timestamp` |
| `EmergencyClearData` | `AlertId`、`ResumedRooms`、`Timestamp` |

除了 `User`，以上型別都定義在 `MultiVRGIS` 裡，使用時要寫成 `MultiVRGIS.EEmergencyLevel`。

[← 返回文件首頁](../../README.md#目錄)
