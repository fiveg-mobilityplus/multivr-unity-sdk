# MultiVR Unity SDK（ArUco 多人定位）

讓多台 Meta Quest 頭盔在同一個實體空間裡，靠牆上的 ArUco 標記定位到同一個座標系，並透過伺服器即時同步每個人的位置。

---

## 1. 環境需求

| 項目 | 需求 |
|---|---|
| Unity | 6000.3 以上 |
| 頭盔 | Meta Quest 3 / Quest 3S |
| 建置平台 | Android，ARM64，Scripting Backend 選 IL2CPP |
| 色彩空間 | Linear（Meta OpenXR 的要求） |
| 伺服器 | MultiVR 伺服器（WebSocket + UDP）。位址、埠號與地圖名稱請向我們索取 |
| 場地 | 已布置 ArUco 標記、並在伺服器建好地圖的場地 |

---

## 2. 安裝

> **使用 Claude Code？可以讓它自動安裝。** 在 Unity 專案資料夾開啟 Claude Code（先關閉 Unity 編輯器），輸入：
>
> ```
> 用 https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git 的 v1.0.0 安裝 MultiVR SDK。
> 請先讀套件裡的 .claude/skills/install-multivr-sdk/SKILL.md，照著步驟做。
> ```
>
> 使用 tgz 的話，把網址換成 tgz 檔的路徑即可。Claude 會修改 manifest、驗證安裝，並自動執行一鍵專案設定，最後只剩填寫伺服器資訊。
> 想重複使用的話，可以把套件裡的 `.claude/skills/install-multivr-sdk/` 複製到專案的 `.claude/skills/`，之後輸入 `/install-multivr-sdk` 就能執行。
>
> 不使用 Claude Code 的話，請照下面的步驟手動安裝。


### 2-1. 加入 OpenUPM registry
相依套件 UniTask、NativeWebSocket 要從 OpenUPM 下載。請在專案的 `Packages/manifest.json` 加入：

```json
"scopedRegistries": [
  {
    "name": "OpenUPM",
    "url": "https://package.openupm.com",
    "scopes": ["com.cysharp.unitask", "com.endel.nativewebsocket"]
  }
]
```

### 2-2. 安裝 SDK（二選一）

**方式 A：Git URL（建議，方便更新）**
Window ▸ Package Manager ▸ ＋ ▸ **Install package from git URL…**，輸入：

```
https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git#v1.0.0
```

`#v1.0.0` 是版本號。repo 為私有，安裝的電腦需要有 GitHub 存取權限。

**方式 B：tgz 檔**
Window ▸ Package Manager ▸ ＋ ▸ **Install package from tarball…**，選擇 `com.unity.multivr-<版本>.tgz`。

Meta XR、OpenXR、WebRTC、Newtonsoft JSON 等相依套件會自動安裝。

### 2-3. 專案設定（一鍵完成）
SDK 安裝好之後，Unity 上方選單會多一個 **MultiVR**。點 **MultiVR ▸ 設定專案**，就會自動完成以下設定，最後跳出視窗列出結果：

- 平台切換到 Android
- Player：Color Space 設為 Linear、Scripting Backend 設為 IL2CPP、只用 ARM64、最低 API 32
- XR Plug-in Management：Android 啟用 OpenXR
- OpenXR：啟用 Meta Quest Support、Meta XR Feature、Meta XR Foveation，以及 Oculus Touch 和 Meta Quest Touch Plus 控制器
- 修正 Meta Project Setup Tool 的必要（Required）項目（不會安裝 Meta XR Simulator 等選用工具）

建議先用版本控制或備份保存專案再執行。

<details>
<summary>一鍵設定失敗時的手動步驟</summary>

1. **File ▸ Build Profiles**：切換到 Android。
2. **Project Settings ▸ Player ▸ Other Settings**：Color Space 選 **Linear**、Scripting Backend 選 **IL2CPP**、Target Architectures 只勾 **ARM64**、Minimum API Level 至少 **32**。
3. **Project Settings ▸ XR Plug-in Management**：切到 **Android 分頁**，勾選 **OpenXR**。
4. 同一頁左邊的 **OpenXR**，一樣在 Android 分頁：
   - Interaction Profiles 加入 **Oculus Touch Controller Profile**、**Meta Quest Touch Plus Controller Profile**。
   - OpenXR Feature Groups 勾選 **Meta Quest Support**、**Meta XR Feature**、**Meta XR Foveation**。
5. **Meta ▸ Tools ▸ Project Setup Tool**：切到 Android，按 **Fix All**，重複按到沒有紅色項目為止。
</details>

---

## 3. 快速開始：跑範例場景

範例場景只是用來確認安裝、伺服器連線和 ArUco 定位都正常。你已經有自己的場景的話，可以跳過這一節，直接看[第 4 節](#4-整合到自己的場景)把 SDK 加進你的場景；不過第一次使用時，建議先用範例場景跑一次，有問題比較容易判斷是 SDK 還是場景設定造成的。

1. 在 Project 視窗找到 `Packages/MultiVR/Runtime/SampleScene.unity`，**複製到 `Assets/`**。套件內的檔案是唯讀的，要先複製出來才能開啟和修改。
2. 開啟複製出來的場景，選取 `MultiVRComponent/[BuildingBlock] Camera Rig`，在 `MultiVRGIS` 元件填入：
   - `Wb_i P`：WebSocket 伺服器位址；`Wb_port` 維持預設的 5000 即可
   - `Udp_ip`：UDP 伺服器位址；`Udp_port` 維持預設的 7000 即可
   - `Map Name`：場地地圖名稱
3. 把場景加入 Build Profile，打包安裝到頭盔。
4. 戴上頭盔，看向牆上的 ArUco 標記，**站定約 1 秒**。第一次定位成功後，虛擬場景就會對齊實體空間。

---

## 4. 整合到自己的場景

### 4-1. 物件結構
請照範例場景的結構擺放，不要改變父子關係：

```
MultiVRComponent              ← 空物件（對齊用的父物件，位置保持 0,0,0）
└─ [BuildingBlock] Camera Rig  ← Meta 的 Camera Rig，掛上 MultiVRGIS、MultiVRComponent
manager.prefab                 ← 從 Packages/MultiVR/Runtime/ 拖進場景（相機擷取、權限、ArUco 偵測）
```

- `MultiVRComponent` 元件的 `VR Camera` 欄位要指定頭盔相機，也就是 Camera Rig 底下的 CenterEyeAnchor。
- `MultiVRGIS` 的 `User Prefab` 是其他玩家顯示用的模型，可以換成你們自己的角色。
- 定位時移動的是 Camera Rig，**虛擬場景本身不會動**。請以伺服器上 ArUco 地圖的座標原點擺放虛擬物件，就會跟實體空間對齊。

### 4-2. 一定要設定的欄位

| 元件 | 欄位 | 說明 |
|---|---|---|
| MultiVRGIS | `Wb_i P`、`Wb_port` | WebSocket 伺服器 |
| MultiVRGIS | `Udp_ip`、`Udp_port` | UDP 伺服器（同步玩家位置） |
| MultiVRGIS | `Map Name` | 伺服器上的地圖名稱 |
| NativeBridge（在 manager 上） | `Marker Size` | 標記邊長（公尺），預設 0.4。地圖有記錄邊長時會以地圖為準 |
| NativeBridge（在 manager 上） | `Max Detect Distance` | 最大偵測距離（公尺），預設 4 |

其他參數（平滑、離群過濾、yaw 修正等）都已經針對現場調校過，**建議維持預設值**。

### 4-3. 程式介面（事件）
透過 `MultiVRGIS.Instance` 訂閱事件：

```csharp
void OnEnable()
{
    var gis = MultiVRGIS.Instance;
    gis.OnSystemReady    += () => Debug.Log("第一次定位完成，可以開始體驗");
    gis.OnWSConnected    += () => Debug.Log("已連上伺服器");
    gis.OnWSConnectClose += () => Debug.Log("與伺服器斷線");
    gis.OnCameraBlock    += () => Debug.Log("相機被遮住");
}
```

| 事件 | 觸發時機 |
|---|---|
| `OnSystemReady` | 第一次定位完成 |
| `OnWSConnected` / `OnWSConnectClose` / `OnWSConnectError` | 伺服器連線狀態 |
| `OnDetectAruco(位置, 旋轉, 柱子驅動)` | 每次 ArUco 定位結果（位置單位公尺；旋轉為 euler 角，只有 y 軸 yaw 有意義） |
| `OnCameraBlock` | 雙眼相機都被遮住 |
| `OnUpdateGameStatus` | 遊戲狀態變更（伺服器下達） |
| `WSMessage_StartGame` / `WSMessage_CloseGame` | 伺服器下達開始／結束 |
| `OnEmergencyAlert` / `OnEmergencyClear` | 緊急警報與解除 |

記得在 `OnDisable` 取消訂閱。

---

## 5. 權限
SDK 會自動要求以下權限，使用者第一次啟動時要按「允許」：

- 頭盔相機（`horizonos.permission.HEADSET_CAMERA`、`android.permission.CAMERA`）：ArUco 偵測
- 麥克風（`RECORD_AUDIO`）：語音
- Scene / Anchor：空間資訊

使用者如果拒絕相機權限就無法定位，需要到頭盔的「設定 ▸ 應用程式 ▸ 權限」重新開啟。

---

## 6. 常見問題

**一直沒有定位成功**
- 確認相機權限已允許。
- 看向標記並站定。第一次定位要求頭部穩定，而且不能太歪（翻滾 < 15°、俯仰 < 30°）。
- 確認 `Map Name` 和伺服器上的地圖一致，且標記在 `Max Detect Distance` 範圍內。

**看不到其他玩家**
- 確認 UDP 位址和埠號正確，且頭盔和伺服器在同一個網路、防火牆有開放 UDP 埠。

**打包時出現 OpenXR / Linear 相關錯誤**
- 執行 **MultiVR ▸ 設定專案**，或照「2-3 專案設定」裡的手動步驟調整。

**場景出現 Missing Script**
- 確認 SDK 安裝成功、Console 沒有編譯錯誤。範例場景中 `UI` 物件上的 2 個 Missing Script 是已知問題，不影響功能。

---

## 7. 更新版本
- **Git URL 安裝**：把 `manifest.json` 中網址的 `#v1.0.0` 改成新版號。
- **tgz 安裝**：在 Package Manager 移除舊版後，再安裝新的 tgz。

已放進場景的元件設定會保留。各版變更請見 [CHANGELOG.md](CHANGELOG.md)。

## 8. 技術支援
回報問題時，請附上 Unity 版本、SDK 版本、頭盔型號，以及 `adb logcat -s Unity` 的 log。
