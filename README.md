# MultiVR Unity SDK

**FreeRoam Studio** 是 Moonshine FreeRoam 多人自由走動式 VR 平台中，負責內容與開發整合的模組。**MultiVR Unity SDK 是 FreeRoam Studio 在 Unity 上的核心套件**，讓開發者能將 Unity 遊戲接入場館後台，把虛擬場景對齊實體場地，並同步同場玩家的位置。

使用 Unreal Engine 開發？請改看 [MultiVR Plugin（Unreal Engine）](https://github.com/fiveg-mobilityplus/fiveg-MultiVRPlugin)。

![FreeRoam Studio 內容與開發整合工具。把內容帶進大型多人自由走動 VR。以 Unreal／Unity Plugin、SDK、自研定位與場域工具鏈，串起內容製作、多人連線與現場部署。內容團隊專注創作，其餘交給平台。](Documentation~/images/multivr/freeroam-studio.webp)

## 主要能力

<table>
  <thead>
    <tr><th width="22%">能力</th><th>用途</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>場地定位</td>
      <td>利用頭盔相機辨識 ArUco 標記，估算位置與朝向，讓虛擬場景對齊實體場地。</td>
    </tr>
    <tr>
      <td>場館連線</td>
      <td>透過 WebSocket 與 UDP 交換玩家位置、遊戲指令及緊急警報。取得權限後自動連線。</td>
    </tr>
    <tr>
      <td>鄰近玩家同步</td>
      <td>自動生成附近玩家的角色，並平滑更新位置與朝向。角色模型可以替換。</td>
    </tr>
    <tr>
      <td>靠牆自動透視</td>
      <td>玩家靠近場地牆面或柱子時，虛擬畫面自動變透明，讓玩家看到現實環境。</td>
    </tr>
    <tr>
      <td>一鍵專案設定</td>
      <td>從 Unity 選單完成 Android、OpenXR 與 Meta Quest 的主要專案設定。</td>
    </tr>
  </tbody>
</table>

開發者負責交付頭盔上的 Android 遊戲 APK（Content），以及場地電腦上的 Windows 遊戲伺服器（[Content Server](Documentation~/guide/content-server.md)）。操作頁面、場館後台（Local Server）與頭盔待機程式（Lobby）由系統方提供。

## 打包上線前必做

漏掉下面任何一項，打包和安裝都會成功，但到了場地會出問題。

1. **環境**：需要 Unity 6000.3 以上。頭盔只支援 Meta Quest 3／3S，其他機型無法定位。完整條件見[環境需求](Documentation~/guide/installation.md#環境需求)。
2. **確認相機權限**：缺少相機權限時，頭盔永遠無法定位。
   - 打包前：一鍵設定會自動補上，請確認結果裡「SDK 權限」那一行有打勾。1.0.2（含）以前的版本不會補，要照[核對權限](Documentation~/guide/installation.md#核對權限)手動處理。
   - 第一次在頭盔上啟動時：相機視窗裡的「頭戴式裝置相機」預設沒有勾選，要先勾選再按「允許」，見[第一次啟動的權限視窗](Documentation~/guide/delivery.md#第一次啟動的權限視窗)。
3. **每台頭盔安裝並開著 Lobby**：遊戲是由 Lobby（頭盔待機程式 `com.quest.lobby`）啟動的，沒開 Lobby，後台就叫不起遊戲。從 [Lobby 資料夾](https://drive.google.com/drive/folders/1_5ZGR_VnQJ6P9skGZ-Hs-CQEoCzxDGWa?usp=sharing)（Google Drive）整個下載，安裝方式見 [Lobby 安裝與使用](https://github.com/fiveg-mobilityplus/fiveg-MultiVRPlugin/blob/main/docs/guide/lobby.md)。
4. **交付 Content Server**：沒有它連上後台，頭盔就不會啟動遊戲。SDK 不包含 Content Server，要由開發者製作，要接收的指令與範例程式見 [Content Server 製作](Documentation~/guide/content-server.md)。
5. **確認結束遊戲時 App 會關閉**：1.0.2 起 SDK 會自動關閉 App。有訂閱 `WSMessage_CloseGame` 的遊戲則要自己呼叫 `QuitGame()`，否則 App 不會關、頭盔回不到 Lobby。詳見[結束遊戲](Documentation~/guide/multiplayer.md#結束遊戲)。

## 目錄

| 想找的內容 | 章節 |
|---|---|
| 系統怎麼運作 | [整合路線](Documentation~/guide/system.md#第一次整合從這裡開始) · [系統架構](Documentation~/guide/system.md#先認識這個系統) · [一場遊戲的時序](Documentation~/guide/system.md#一場遊戲怎麼開始與結束) · [執行時程式與功能](Documentation~/guide/system.md#執行時程式與功能) |
| 安裝 SDK | [環境需求](Documentation~/guide/installation.md#環境需求) · [安裝步驟](Documentation~/guide/installation.md#安裝步驟) · [更新版本](Documentation~/guide/installation.md#更新版本) · [套件目錄結構](Documentation~/guide/installation.md#目錄結構) |
| 在 Unity 專案接線 | [場景物件結構](Documentation~/guide/headset.md#1-擺放場景物件) · [單台頭盔快速開始](Documentation~/guide/headset.md#快速開始) · [多人同步](Documentation~/guide/multiplayer.md#顯示其他玩家) · [場館指令](Documentation~/guide/multiplayer.md#接收場館指令) · [結束遊戲](Documentation~/guide/multiplayer.md#結束遊戲) |
| 製作 Content Server | [流程](Documentation~/guide/content-server.md#一場遊戲的流程) · [要接收的指令](Documentation~/guide/content-server.md#要接收的指令) · [要回報的狀態](Documentation~/guide/content-server.md#要回報的狀態) · [範例程式](Documentation~/guide/content-server.md#範例程式) · [自我檢查](Documentation~/guide/content-server.md#沒有後台時先自我檢查) |
| 打包與場測 | [打包 Android APK](Documentation~/guide/delivery.md#android-打包) · [場地驗收](Documentation~/guide/delivery.md#場地驗收) · [Log](Documentation~/guide/troubleshooting.md#log-說明) · [疑難排解](Documentation~/guide/troubleshooting.md#疑難排解) |
| 查功能與參數 | [API](Documentation~/guide/api.md) · [事件](Documentation~/guide/events.md) · [SLAM 定位](Documentation~/guide/slam.md) · [效能設定](Documentation~/guide/xr-performance.md#效能設定) · [Meta XR](Documentation~/guide/xr-performance.md#meta-xr-功能) |
| Lobby（頭盔待機程式） | [下載](https://drive.google.com/drive/folders/1_5ZGR_VnQJ6P9skGZ-Hs-CQEoCzxDGWa?usp=sharing) · [安裝](https://github.com/fiveg-mobilityplus/fiveg-MultiVRPlugin/blob/main/docs/guide/lobby.md#安裝) · [更換背景圖](https://github.com/fiveg-mobilityplus/fiveg-MultiVRPlugin/blob/main/docs/guide/lobby.md#更換背景圖) · [疑難排解](https://github.com/fiveg-mobilityplus/fiveg-MultiVRPlugin/blob/main/docs/guide/lobby.md#疑難排解) |
| 範例場景與 AI agent 安裝 | [使用範例場景](Documentation~/guide/example.md#使用範例場景) · [請 AI agent 代為安裝](Documentation~/guide/example.md#請-ai-agent-代為安裝) |
| 版本 | [變更紀錄](CHANGELOG.md) |

## 技術支援

回報問題時，請附上以下資訊：

- Unity 版本。
- SDK 版本：Package Manager 裡 MultiVR 顯示的版本。
- 頭盔型號。
- `unity.log`：頭盔接上電腦，執行 `adb logcat -d -s Unity > unity.log` 存下來。頭盔的 log 空間有限，很快會被新的 log 蓋掉，請在問題發生後盡快執行。電腦沒有 `adb` 的話，可以用 Lobby 資料夾裡的 `adb-windows\adb.exe`。
