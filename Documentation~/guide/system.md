# 系統與整合流程

[← 返回文件首頁](../../README.md#目錄)

## 第一次整合，從這裡開始

| 階段 | 開發者的整合步驟 | 怎麼知道成功 |
|---|---|---|
| ① 認識系統 | [看懂頭盔的兩條連線](#先認識這個系統) | 知道 WebSocket 與 UDP 各自負責什麼 |
| ② 安裝 SDK | [確認環境](installation.md#環境需求)，再[安裝套件](installation.md#安裝步驟) | Unity 上方選單出現 **MultiVR**，Console 沒有編譯錯誤 |
| ③ 定位一台頭盔 | [跑範例場景](example.md#使用範例場景)，在場地看向牆面標記 | 觸發 `OnSystemReady`，虛擬場景對齊場地 |
| ④ 接到自己的場景 | [擺放物件並填寫欄位](headset.md#快速開始)，再[接上多人與場館指令](multiplayer.md) | 自己的場景完成定位，並看得到其他玩家 |
| ⑤ 製作 Content Server | [接收後台的開始與暫停，並回報狀態](content-server.md) | [自我檢查](content-server.md#沒有後台時先自我檢查)的每個指令都有反應 |
| ⑥ 交付與驗收 | [打包 APK](delivery.md#android-打包)，再[走完一場遊戲](delivery.md#場地驗收) | 兩台頭盔看得到彼此，場館指令正常 |

## 先認識這個系統

圖中紅框是開發者交付的兩個程式：頭盔上的 Content APK，以及場地電腦上的 [Content Server](content-server.md)。APK 裡的 MultiVR SDK 負責定位與連線，遊戲內容透過 SDK 的事件得知定位完成、玩家位置與警報。

[![MultiVR Unity SDK 系統架構：左側為 Quest 上的 Content APK 與 SDK，右側為場地電腦的操作頁面、Local Server 與 Content Server。](../images/multivr/system-architecture.svg)](../images/multivr/system-architecture.svg)

**SDK 會建立兩條連線，都連到場館後台。** 兩者的位址通常相同，但要分別填寫。Content APK 與 Content Server 之間的連線不經過 SDK，由開發者製作。

| 要做的事 | 連線方式 | 填在哪裡 |
|---|---|---|
| 取得標定與地圖、接收警報與結束指令 | WebSocket，預設 5000 | `MultiVRGIS` 的 `Wb_i P`、`Wb_port` |
| 交換玩家位置 | UDP，預設 7000 | `MultiVRGIS` 的 `Udp_ip`、`Udp_port` |

**場地怎麼對齊？** 每個 ArUco 標記都有編號，系統方事先量好它的位置並存成場地地圖。遊戲帶入地圖名稱（`Map Name`），SDK 自動下載地圖和相機標定檔。玩家看向牆面標記站穩後，SDK 算出玩家在場地中的位置與朝向，並移動 Camera Rig 對齊場地。

### 一場遊戲怎麼開始與結束

[![一場遊戲的開場與結束。從授權、連線與首次定位，到由 Content Server 通知開始或暫停，最後結束 App。](../images/multivr/session-sequence.svg)](../images/multivr/session-sequence.svg)

## 執行時程式與功能

| 現場發生什麼事 | 哪個部分負責 | 開發者要接的功能 |
|---|---|---|
| 玩家啟動遊戲 | `QuestPermissionManager` 要求權限，`MultiVRGIS` 在授權後自動連線 | 填好 `MultiVRGIS` 的連線欄位 |
| 虛擬場景對齊場地 | `NativeBridge` 偵測標記，`MultiVRComponent` 移動 Camera Rig | 訂閱 `OnSystemReady`，完成後才開始體驗 |
| 玩家走近彼此 | `MultiVRGIS` 收發位置，並用 `User Prefab` 產生角色 | 換成自己的角色模型 |
| 工作人員開始或暫停遊戲 | 後台通知 Content Server，再由 Content Server 通知頭盔 | 製作 [Content Server](content-server.md) |
| 場館發出或解除警報 | `MultiVRGIS` 接收警報並自動回覆確認 | 訂閱 `OnEmergencyAlert` 顯示指示，`OnEmergencyClear` 清除畫面 |
| 工作人員結束遊戲 | `MultiVRGIS` 接收結束指令並關閉 App | 關閉前要做其他事時才需要處理，見[結束遊戲](multiplayer.md#結束遊戲) |

[← 返回文件首頁](../../README.md#目錄)
