# 打包與場地驗收

[← 返回文件首頁](../../README.md#目錄)

## Android 打包

### 打包步驟

[![打包與交付流程。左欄在 Unity 完成打包，右欄在頭盔完成安裝與檢查，最後進行場地驗收。](../images/multivr/packaging-flow.svg)](../images/multivr/packaging-flow.svg)

1. **核對打包設定**：平台是 Android，並已執行 [MultiVR ▸ 設定專案](installation.md#安裝步驟)。在 **Project Settings ▸ Player** 填好 Package Name，例如 `com.YourCompany.example`。
2. **加入場景**：在 **File ▸ Build Profiles** 把要打包的場景加入清單，並確認連線欄位已填好。
3. **檢查權限後打包**：先[核對權限](installation.md#核對權限)，再按 **Build**。
4. **安裝到頭盔**：頭盔開啟開發者模式並接上 USB，執行 `adb install -r <apk>`，或直接用 **Build And Run**。頭盔上開著 Lobby 時，從電腦直接啟動的 App 會被 Lobby 蓋住，要先執行 `adb shell am force-stop com.quest.lobby`；測完再用 `adb shell am start -n com.quest.lobby/.MainActivity` 打開 Lobby。
5. **啟動並允許權限**：第一次啟動時，每個權限視窗都按「允許」，相機視窗要先勾選「頭戴式裝置相機」，見[第一次啟動的權限視窗](#第一次啟動的權限視窗)。
6. **確認定位**：看向牆面標記站定，確認觸發 `OnSystemReady`。

### SDK 需要的權限

| 權限 | 用途 |
|---|---|
| `horizonos.permission.HEADSET_CAMERA`、`android.permission.CAMERA` | 偵測 ArUco 標記 |
| `android.permission.RECORD_AUDIO` | 語音。拒絕後仍會連線後台，但不能使用語音 |
| `USE_SCENE`、`USE_ANCHOR_API` | 空間資訊 |

### 第一次啟動的權限視窗

頭盔會依序詢問空間資料、虛擬相機、頭戴式裝置相機、相機與麥克風，都按「允許」。

其中「要允許此應用程式使用你的相機嗎？」這個視窗，下方有「虛擬相機」與「頭戴式裝置相機」兩個選項。**「頭戴式裝置相機」預設沒有勾選，要先勾選再按「允許」**。漏掉時 App 仍會執行，但無法定位。

拒絕或漏勾時，到頭盔的「設定 ▸ 應用程式 ▸ 權限」重新開啟，或移除 App 後重新安裝。

### 檢查打包好的 APK

安裝後無法定位時，先確認 APK 裡有沒有權限。`aapt2` 位於 Unity 安裝目錄的 Android SDK `build-tools` 底下：

```
aapt2 dump permissions <apk>
```

結果要包含 `HEADSET_CAMERA`、`CAMERA` 與 `RECORD_AUDIO`。缺少時請[補上權限](installation.md#核對權限)並重新打包，只重開 App 或調整頭盔設定都沒有用。

---

## 場地驗收

交付頭盔 APK、Android package name，以及 [Content Server](content-server.md#打包與交付) 的輸出資料夾與執行檔名稱。與系統方用同一張地圖、兩台頭盔依序走一次下表。

| 現場操作 | 成功時看得到什麼 | 若卡住，先查 |
|---|---|---|
| 從操作頁面開啟遊戲 | Content Server 啟動，兩台頭盔的 Lobby 各自開啟 APK | [Content Server 有沒有連上後台](content-server.md#連上後台)、APK 的 package name、每台頭盔是否開著 Lobby |
| 在 APK 允許權限 | 後台看得到兩台頭盔連線 | 後台位址、頭盔與後台是否在同一個網路 |
| 兩位玩家各自看向牆面標記站穩 | 兩端都觸發 `OnSystemReady`，場景方向與實體場地一致 | `Map Name`、相機權限 |
| 兩位玩家靠近並移動 | 看得到對方的角色跟著移動 | UDP 7000 是否被防火牆阻擋 |
| 玩家走近場地邊界 | 逐漸看到現實環境 | URP 的 HDR 是否關閉 |
| 從操作頁面開始、暫停，再關閉遊戲 | 兩台頭盔一起開始與暫停，結束後 App 關閉、回到 Lobby | Content Server 有沒有[通知頭盔與回報狀態](content-server.md#要接收的指令)、[結束遊戲](multiplayer.md#結束遊戲)的處理 |

[← 返回文件首頁](../../README.md#目錄)
