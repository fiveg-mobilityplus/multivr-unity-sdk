---
name: install-multivr-sdk
description: 把 MultiVR Unity SDK（ArUco 多人定位，套件 ID com.unity.multivr）安裝到使用者的 Unity 專案，或更新到新版：修改 Packages/manifest.json、調整 Android/Quest 必要的專案設定、驗證套件解析與編譯。使用者提到安裝、加入、更新 MultiVR SDK 或 multivr-unity-sdk 時使用。
---

# 安裝 MultiVR Unity SDK

目標：使用者只要提供 SDK 來源，就能把 SDK 裝進他的 Unity 專案，並完成能改的專案設定；改不了的設定，整理成清楚的手動步驟。

整個流程只會改兩個檔案：`Packages/manifest.json` 和 `ProjectSettings/ProjectSettings.asset`。改之前一定要先備份。不要動專案的其他檔案。

## 0. 先問清楚
- **Unity 專案路徑**：預設是目前目錄。確認底下有 `Assets/`、`Packages/manifest.json`、`ProjectSettings/ProjectVersion.txt`，不是的話請使用者指定路徑。
- **SDK 來源**（二選一）：
  - **tgz 檔**：例如 `com.unity.multivr-1.0.0.tgz` 的路徑。
  - **Git**：`https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git`，再加上版本 tag（例如 `v1.0.0`）。使用者沒指定版本時，用 `git ls-remote --tags <url>` 找最新的 `vX.Y.Z`，並先跟使用者確認。這是私有 repo，如果 `ls-remote` 認證失敗，告訴使用者要先向 SDK 提供者申請 GitHub 存取權限，或改用 tgz 安裝。

## 1. 檢查環境
1. 讀 `ProjectSettings/ProjectVersion.txt` 的 `m_EditorVersion`。**低於 6000.3 就停止**，請使用者先升級 Unity。
2. **Unity 編輯器必須關閉**，因為 Unity 開著時會覆蓋 ProjectSettings 的修改。判斷方式：
   - 檢查有沒有 Unity 程序正在開**這個專案**。Windows 用 PowerShell 執行 `Get-CimInstance Win32_Process -Filter "Name='Unity.exe'" | Select-Object CommandLine`，macOS 用 `pgrep -fl Unity`，看命令列裡有沒有這個專案的路徑。
   - 有的話，請使用者先關閉 Unity 再繼續。
   - 只有 `Temp/UnityLockfile`、但沒有對應程序時，是上次 Unity 異常結束留下的殘留檔，可以繼續，不需要刪除。
3. **檢查過舊的套件**：使用者專案原本的套件如果比這個 Unity 版本要求的最低版本還舊，會在第 4 步編譯失敗，SDK 也就沒辦法驗證。
   - 編輯器要求的最低版本記錄在 `<Unity 安裝目錄>/Editor/Data/Resources/PackageManager/Editor/manifest.json`（macOS 是 `Unity.app/Contents/Resources/PackageManager/Editor/manifest.json`），格式是 `packages.<套件名>.minimumVersion`。Unity 安裝目錄的找法見第 4 步。
   - 拿專案 `Packages/manifest.json` 的每個 `com.unity.*` 相依去比對。如果版本是一般版號而且低於 `minimumVersion`，就列出來，例如「com.unity.inputsystem 1.12.0 → 至少 1.20.1」。
   - 有過舊的套件時，**先問使用者一次**要不要一併升到 `minimumVersion`。這超出安裝 SDK 的範圍，不能自己決定。同意的話，在第 2 步一起改；不同意的話，就照原樣繼續，並提醒使用者第 4 步可能會因此編譯失敗。
   - 找不到 Unity 安裝目錄時，跳過這項檢查。
4. 備份：把 `Packages/manifest.json` 和 `ProjectSettings/ProjectSettings.asset` 各複製一份，檔名加上 `.bak-multivr`。如果專案有 git 而且工作目錄是乾淨的，可以改用 git 還原，但還是要告訴使用者怎麼還原。

## 2. 修改 Packages/manifest.json
用 JSON 解析後再寫回去（例如 python 或 node），不要用字串取代。保留原本的鍵順序，縮排用 2 個空白。

1. **scopedRegistries**：確保有 OpenUPM，而且 scopes 包含 `com.cysharp.unitask` 和 `com.endel.nativewebsocket`。
   - 已經有 `url` 是 `https://package.openupm.com` 的項目：把缺少的 scope 加進去，原本的 scope 保留。
   - 沒有的話，新增：
     ```json
     { "name": "OpenUPM", "url": "https://package.openupm.com", "scopes": ["com.cysharp.unitask", "com.endel.nativewebsocket"] }
     ```
2. **dependencies**：設定 `com.unity.multivr`。如果已經存在，代表這次是更新，直接改成新值：
   - Git：`"com.unity.multivr": "https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git#v1.0.0"`
   - tgz：先把 tgz 複製到專案的 `Packages/` 資料夾，讓專案自帶這個檔案，換電腦也能用。再設成 `"com.unity.multivr": "file:com.unity.multivr-1.0.0.tgz"`，路徑相對於 `Packages/`。更新版本時，刪掉 `Packages/` 裡的舊 tgz。
3. 其他相依套件（Meta XR、OpenXR、WebRTC、Newtonsoft）會由 SDK 的 package.json 自動帶入，**不要手動加**。

## 3. 修改 ProjectSettings/ProjectSettings.asset
先確認檔案開頭是 `%YAML`。如果是二進位格式，就跳過這一步，把這些項目改列進第 5 步的手動清單。

只改下面這幾行，其他內容一律不要動，也不要重新排版：

| 設定 | 要改成 | 說明 |
|---|---|---|
| `  m_ActiveColorSpace:` | `1` | Linear，Meta OpenXR 必要 |
| `  AndroidTargetArchitectures:` | `2` | 只用 ARM64 |
| `  AndroidMinSdkVersion:` | 原值小於 32 時改成 `32` | Quest 3 / 3S |
| `  scriptingBackend:` 底下的 `    Android:` | `1` | IL2CPP |

`scriptingBackend` 有三種情況：
- 已經有 `    Android: N`：直接改成 `1`。
- 是一個區塊，但沒有 Android：在區塊裡加一行 `    Android: 1`。
- 是 `  scriptingBackend: {}`：換成兩行 `  scriptingBackend:` 和 `    Android: 1`。

改完後用 diff 確認只有這幾行變動。

## 4. 驗證（建議執行）
用 batchmode 開一次專案，讓 Unity 下載套件、切換到 Android 平台並編譯。第一次需要幾分鐘。

1. 找 Unity 執行檔，版本要跟 `m_EditorVersion` 一樣：
   - Windows：`C:/Program Files/Unity/Hub/Editor/<版本>/Editor/Unity.exe`；如果裝在別的地方，看 `%APPDATA%/UnityHub/secondaryInstallPath.json` 記錄的路徑，執行檔在 `<該路徑>/<版本>/Editor/Unity.exe`。
   - macOS：`/Applications/Unity/Hub/Editor/<版本>/Unity.app/Contents/MacOS/Unity`
   - 找不到的話，就跳過這一步，請使用者自己打開專案確認。
2. 執行：
   ```
   <Unity> -batchmode -quit -nographics -projectPath "<專案>" -buildTarget Android -logFile "<專案>/multivr-install.log"
   ```
   這一步也會把平台切換到 Android。
3. 檢查 log：
   - `An error occurred while resolving packages` 或 `Unable to add package`：套件下載失敗。如果是 Git 來源，通常是存取權限或網路問題；如果是 OpenUPM，就是網路被擋。把 log 裡的相關行給使用者看。
   - `error CS`：有編譯錯誤，看錯誤的檔案路徑在哪裡：
     - `Library/PackageCache/com.unity.multivr@...`：SDK 本身的問題，把錯誤行完整列出來，請使用者回報給 SDK 提供者。
     - `Library/PackageCache/<其他套件>@...`：通常是那個套件版本太舊。照第 1 步第 3 點查它的 `minimumVersion`，問使用者要不要升級，同意後改 manifest 再重跑一次驗證。
     - `Assets/...`：使用者自己的程式碼，說明跟 SDK 無關。
     - 只要編譯沒有通過，就要明確告訴使用者：**SDK 能不能編譯過還沒有被驗證**。
   - `[AssemblyUpdater] Failed to resolve assembly UniTask` 是**無害的警告**，忽略即可。
4. 確認套件已經安裝：`Packages/packages-lock.json` 裡要有 `com.unity.multivr`。

## 5. 回報使用者
用條列告訴使用者：
1. **改了什麼**：manifest 的哪幾個項目、ProjectSettings 的哪幾行、備份檔放在哪裡、要怎麼還原。
2. **驗證結果**：有執行第 4 步才報告。
3. **剩下要在 Unity 編輯器裡手動做的事**（這些都無法安全地用改檔案的方式完成）：
   - 如果沒有執行第 4 步：File ▸ Build Profiles ▸ 切換到 Android。
   - Project Settings ▸ XR Plug-in Management ▸ Android 分頁：勾選 **OpenXR**，並啟用 Meta Quest 相關的 feature group。
   - 執行 Meta 的 **Project Setup Tool**，套用所有建議修正。
4. **下一步怎麼開始用**：
   - 把 `Packages/MultiVR/Runtime/SampleScene.unity` 複製到 `Assets/` 再開啟。請在 Unity 編輯器裡用 Ctrl+D 或拖曳複製，**不要直接複製檔案系統裡的 .meta**，否則會造成 GUID 衝突。
   - 選取 `MultiVRComponent/[BuildingBlock] Camera Rig`，在 `MultiVRGIS` 填入 WebSocket 位址與埠號（`Wb_i P`、`Wb_port`）、UDP 位址與埠號（`Udp_ip`、`Udp_port`），以及 `Map Name`。這些資訊要向 SDK 提供者索取。
   - 完整說明在套件的 `README.md`，包括物件結構、事件 API 和常見問題。
