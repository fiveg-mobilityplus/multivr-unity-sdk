# 環境與安裝

[← 返回文件首頁](../../README.md#目錄)

## 環境需求

| 項目 | 需求 |
|------|------|
| Unity | 6000.3 以上，並安裝 Android Build Support（含 SDK／NDK、OpenJDK） |
| 頭盔 | Meta Quest 3／3S |
| 建置平台 | Android，ARM64，Scripting Backend 使用 IL2CPP，最低 API 32 |
| 色彩空間 | Linear（Meta OpenXR 的要求） |
| 網路 | 安裝時需能連到 GitHub 與 OpenUPM |
| 後台 | MultiVR 場館後台（WebSocket 與 UDP）。位址、連接埠與地圖名稱請向系統方索取 |
| 場地 | 已布置 ArUco 標記，並在後台建好地圖 |

---

## 安裝步驟

> **使用 AI Agent 協助安裝**
>
> SDK 內附 Claude Code 的安裝指引，可以代為完成下列步驟。做法見[請 AI agent 代為安裝](example.md#請-ai-agent-代為安裝)。

### 安裝流程一覽

[![Unity SDK 安裝流程。依序備份、加入 OpenUPM、安裝 SDK、一鍵設定、核對權限、關閉 URP HDR，最後用範例場景驗證。](../images/multivr/installation-flow.svg)](../images/multivr/installation-flow.svg)

圖中的編號對應下方七個操作步驟。

1. **確認版本並備份專案**
   一鍵設定會修改 `ProjectSettings/` 與 `Assets/` 內的檔案，請先用版本控制提交，或另存一份專案。

2. **加入 OpenUPM**
   相依套件 UniTask 與 NativeWebSocket 要從 OpenUPM 下載。在專案的 `Packages/manifest.json` 最外層加入：

   ```json
   "scopedRegistries": [
     {
       "name": "OpenUPM",
       "url": "https://package.openupm.com",
       "scopes": ["com.cysharp.unitask", "com.endel.nativewebsocket"]
     }
   ]
   ```

   已經有 `scopedRegistries` 時，只要把缺少的項目加進去。

3. **安裝 SDK**（二選一）
   - **Git URL（建議）**：`Window ▸ Package Manager ▸ ＋ ▸ Install package from git URL…`，輸入下列網址。`#v1.0.3` 是版本號，可用版本見[變更紀錄](../../CHANGELOG.md)。

     ```
     https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git#v1.0.3
     ```

   - **tgz 檔**：`Window ▸ Package Manager ▸ ＋ ▸ Install package from tarball…`，選擇 `com.unity.multivr-<版本>.tgz`。

   Meta XR、OpenXR、WebRTC、Newtonsoft JSON 等相依套件會自動安裝。過程中可能跳出下列視窗：

   | 視窗 | 處理 |
   |---|---|
   | **Enable Meta XR Feature Set** | 按 **Yes** |
   | **Missing Signature** | 按 **Close**。沒有關掉的話，Unity 會停住不動 |
   | **Moving file failed**（存取被拒） | 檔案暫時被占用，按 **Try Again** |

4. **執行一鍵設定**
   安裝完成後，點 Unity 上方選單的 **MultiVR ▸ 設定專案**。它會完成以下設定，並列出每一步的結果：
   - 平台切換到 Android
   - Color Space 設為 Linear、Scripting Backend 設為 IL2CPP、只用 ARM64、最低 API 32
   - XR Plug-in Management 的 Android 分頁啟用 OpenXR
   - OpenXR 啟用 Meta Quest Support、Meta XR Feature、Meta XR Foveation，以及 Oculus Touch 與 Meta Quest Touch Plus 控制器
   - 目標機型只留 Quest 3 / 3S：定位要用它們的相機，其他機型裝得上但不會定位
   - 修正 Meta Project Setup Tool 的必要（Required）項目，不會安裝 Meta XR Simulator 等選用工具
   - 補上 SDK 需要的權限（相機、麥克風、空間資訊等），並在 `OculusProjectConfig` 開啟對應的功能

   有步驟失敗時，照[手動設定](#一鍵設定失敗時的手動步驟)處理。

5. **核對權限**
   確認一鍵設定的結果裡，「SDK 權限」那一行有打勾。沒有這一行（1.0.2（含）以前的版本）或這一步失敗時，照[核對權限](#核對權限)手動補上，**否則頭盔永遠無法定位**。

6. **使用 URP 時關閉 HDR**
   選取 Android 使用的 URP Asset，把 **Quality ▸ HDR** 取消勾選。開著 HDR 時，玩家走到場地邊界會看到黑畫面，而不是現實環境。沒有使用 URP 可以略過。

7. **用範例場景驗證**
   照[使用範例場景](example.md#使用範例場景)打包到頭盔，確認能完成定位。

### 核對權限

Meta 的工具產生的 `Assets/Plugins/Android/AndroidManifest.xml` 會取代 SDK 自帶的版本，裡面通常沒有相機權限。一鍵設定會自動補上；1.0.2（含）以前的版本不會補，需要手動處理。

打開這個檔案，確認 `</manifest>` 之前有下列項目，缺少的補上，已有的不要重複：

```xml
<uses-feature android:name="com.oculus.feature.PASSTHROUGH" android:required="true" />
<uses-permission android:name="horizonos.permission.HEADSET_CAMERA" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="com.oculus.permission.EYE_TRACKING" />
<uses-permission android:name="com.oculus.permission.USE_SCENE" />
<uses-permission android:name="com.oculus.permission.USE_ANCHOR_API" />
```

| 缺少的項目 | 會發生什麼事 |
|---|---|
| `HEADSET_CAMERA` 或 `CAMERA` | 無法定位，也不會跳出相機權限視窗 |
| `RECORD_AUDIO` | 無法使用語音，也可能影響啟動時的權限流程 |
| `PASSTHROUGH` | 靠近邊界時無法顯示現實環境 |

SDK 不需要圖片（`READ_MEDIA_IMAGES`）或儲存空間（`READ_EXTERNAL_STORAGE`）權限，不要加。加了會在 Android 14 啟動時跳出選取相片的視窗。

手動處理時，也要在 `OculusProjectConfig` 啟用 Anchor、Scene、Passthrough 與 Passthrough Camera Access，避免之後 Meta 的工具更新 manifest 時又移除權限。

同一個 `OculusProjectConfig` 的 **System Splash Screen Background** 要是 **Passthrough (Contextual)**。開了現實畫面的 App，Meta 規定啟動畫面背景不能是黑色，否則打包時會出現 `Black System Splash Screen background is prohibited for MR apps`。在 Inspector 打開 Passthrough Support 時會自動改好；如果它仍是 Black 而且無法選取，把 Passthrough Support 先改成 None 再改回 Required 即可。manifest 裡已經有 `com.oculus.ossplash.background` 而且值是 `black` 的話，改成 `passthrough-contextual`。

### 一鍵設定失敗時的手動步驟

1. **File ▸ Build Profiles**：切換到 Android。
2. **Project Settings ▸ Player ▸ Other Settings**：Color Space 選 **Linear**、Scripting Backend 選 **IL2CPP**、Target Architectures 只勾 **ARM64**、Minimum API Level 至少 **32**。
3. **Project Settings ▸ XR Plug-in Management**：切到 **Android 分頁**，勾選 **OpenXR**。
4. 同一頁左邊的 **OpenXR**，一樣在 Android 分頁：
   - Interaction Profiles 加入 **Oculus Touch Controller Profile**、**Meta Quest Touch Plus Controller Profile**。
   - OpenXR Feature Groups 勾選 **Meta Quest Support**、**Meta XR Feature**、**Meta XR Foveation**。
5. **目標機型只留 Quest 3、Quest 3S**，三個地方都要改：
   - 第 4 點的 OpenXR 頁面，**Meta Quest Support** 旁的齒輪：Target Devices 只勾 **Quest 3**、**Quest 3S**。
   - 在 Project 視窗選取 `Assets/Oculus/OculusProjectConfig.asset`：Target Devices 只勾 **Quest 3**、**Quest 3S**。
   - `Assets/Plugins/Android/AndroidManifest.xml` 已經存在的話，把 `com.oculus.supportedDevices` 的值改成 `quest3|quest3s`。
6. **Meta ▸ Tools ▸ Project Setup Tool**：切到 Android，按 **Fix All**，重複按到沒有紅色項目為止。
7. 照[核對權限](#核對權限)補上權限與 `OculusProjectConfig` 的設定。這一點要最後做，因為 manifest 是上一點產生的。

### 不要做的事

- 不要直接修改 `Packages/MultiVR` 裡的檔案：套件內容是唯讀的，更新時會被覆蓋。要改範例場景，請先複製到 `Assets/`。
- 不要在檔案總管連同 `.meta` 一起複製範例場景，會造成 GUID 衝突。請在 Unity 編輯器內複製。

---

## 更新版本

- **Git URL 安裝**：把 `Packages/manifest.json` 中網址的版本號改成新版。
- **tgz 安裝**：在 Package Manager 移除舊版，再安裝新的 tgz。

已放進場景的元件設定會保留。更新後請重新[核對權限](#核對權限)。各版變更見[變更紀錄](../../CHANGELOG.md)。

---

## 目錄結構

```
Packages/MultiVR/
├─ package.json                   套件資訊與相依套件
├─ README.md , CHANGELOG.md       文件首頁與變更紀錄
├─ Documentation~/                完整文件與圖片（Unity 不會匯入）
├─ .claude/skills/                給 AI Agent 的安裝指引
├─ Editor/                        一鍵專案設定
└─ Runtime/
   ├─ MultiVR.Runtime.dll         SDK 主程式
   ├─ SampleScene.unity           範例場景
   ├─ manager.prefab              相機擷取、權限、標記偵測
   ├─ Runtime/UserCharacter.prefab  預設的其他玩家角色
   └─ Plugins/Android/            Android 函式庫與 manifest
```

開發者會用到以下三個元件：

| 名稱 | 在哪裡 | 負責 |
|------|----------|------|
| **MultiVRGIS** | Camera Rig 上 | 連線後台、收發訊息、玩家同步，所有事件都在這裡 |
| **MultiVRComponent** | Camera Rig 上 | 把定位結果套用到玩家位置，並處理靠牆透視 |
| **NativeBridge** | `manager.prefab` 上 | 偵測 ArUco 標記 |

[← 返回文件首頁](../../README.md#目錄)
