---
name: install-multivr-sdk
description: 把 MultiVR Unity SDK（ArUco 多人定位，套件 ID com.unity.multivr）安裝到使用者的 Unity 專案，或更新到新版：修改 Packages/manifest.json、驗證套件解析與編譯，呼叫 SDK 內建的一鍵設定完成 Android/Quest/XR 專案設定，再補上相機權限；打包後也能檢查 APK 和頭盔狀態。使用者提到安裝、加入、更新 MultiVR SDK 或 multivr-unity-sdk，或問 MultiVR 裝得對不對、頭盔為什麼沒有定位時使用。
---

# 安裝 MultiVR Unity SDK

目標：使用者只要提供 SDK 來源，就能把 SDK 裝進他的 Unity 專案，並完成所有專案設定，最後只剩填寫伺服器資訊。

會修改的範圍：
- `Packages/manifest.json`：由你修改。
- `ProjectSettings/` 和 `Assets/` 底下的檔案：由 SDK 的一鍵設定（`MultiVR ▸ 設定專案`）修改，你不要直接改這些檔案，只有第 4 步第 7 到 9 點列出的檔案例外。一鍵設定裡的 Meta Project Setup 會改到的地方比較多，以下都是**預期中的變動**：
  - 新增 `Assets/XR/`、`Assets/Oculus/`、`Assets/Plugins/`、`Assets/Resources/`（原本已經有的話，就在裡面新增檔案）。
  - 重新寫入專案使用的 Render Pipeline asset，例如 URP 的 `*_RPAsset.asset`。
  - 新增 Meta 用的 Tag，修改預設螢幕方向和 Android 安裝位置。
  - `Assets/Oculus/OculusProjectConfig.asset` 和 `Assets/XR/` 底下 OpenXR 設定裡的其他欄位，例如 `_systemLoadingScreenBackground`、OpenXR 的移轉旗標。

使用者同意代為放入範例場景時（第 6 節），還會新增 `Assets/MultiVR/`，並修改 `ProjectSettings/EditorBuildSettings.asset` 的場景清單。

改之前一定要先備份，備份必須涵蓋 `Assets/`（見第 1 步第 4 點）。除了上面這些，其他檔案都不要動。

## 怎麼問使用者
這份 skill 裡所有要問使用者的地方，都**用 `AskUserQuestion` 工具跳出選項問答框**，不要只在回覆文字裡發問。用文字發問時，使用者很容易漏看，你也會在沒有答案的情況下自己往下做。
- 每個問題給 2 到 4 個選項，把建議的選項放在第一個，並在標籤後面加上「（建議）」。
- 需要使用者輸入值（例如 IP、埠號）時，選項放預設值或「之後再填」，並在問題裡寫明「要輸入其他值，請選 Other 直接輸入」。
- 一次最多 4 個問題，彼此無關的問題可以放在同一次。
- 沒有 `AskUserQuestion` 工具的環境，才改用文字發問，而且要停下來等使用者回答，不能替他決定。

## 0. 先問清楚
- **Unity 專案路徑**：預設是目前目錄。確認底下有 `Assets/`、`Packages/manifest.json`、`ProjectSettings/ProjectVersion.txt`，不是的話請使用者指定路徑。
- **是安裝還是更新**：`Packages/manifest.json` 的 `dependencies` 裡已經有 `com.unity.multivr`，這次就是**更新**。記下來和原本的版本，第 0 步的手勢追蹤、第 1 步的備份、第 4 步第 7 點、第 5、6 步都會用到。
- **SDK 來源**（二選一）：
  - **tgz 檔**：例如 `com.unity.multivr-1.0.3.tgz` 的路徑。
  - **Git**：`https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git`，再加上版本 tag（例如 `v1.0.3`）。使用者沒指定版本時，用 `git ls-remote --tags <url>` 找最新的 `vX.Y.Z`，並先跟使用者確認。這是公開 repo，不需要 GitHub 帳號。如果 `ls-remote` 失敗，請使用者檢查網路或 proxy，或改用 tgz 安裝。
- **要不要開啟手勢追蹤**：用問答框問「要開啟手勢追蹤嗎？開啟後不拿手把也能用手操作，例如用手勢叫出 Meta 選單。」選項：
  - 「開啟，手把和手勢都能用」
  - 「不開啟，只用手把」
  - 「只用手勢，不支援手把」
  這要看客戶自己的內容怎麼設計，**不要標「（建議）」，也不要替使用者選**，一定要等他回答。記下答案，第 4 步第 8 點照著設定。這只是讓 App 接受手勢輸入，範例場景不會顯示手的模型。
  更新時，先讀 `Assets/Oculus/OculusProjectConfig.asset` 的 `handTrackingSupport`（`0` 只用手把、`1` 手把和手勢、`2` 只用手勢），在問題裡寫出「目前設定是 …」，並把對應的選項標成「（維持目前設定）」。

## 1. 檢查環境
1. 讀 `ProjectSettings/ProjectVersion.txt` 的 `m_EditorVersion`。**低於 6000.3 就停止**，請使用者先升級 Unity。
2. **Unity 編輯器必須關閉**，因為 Unity 開著時會覆蓋 ProjectSettings 的修改。判斷方式：
   - 檢查有沒有 Unity 程序正在開**這個專案**。**不要把 Unity 的完整命令列印出來**：Unity Hub 啟動的編輯器命令列裡有登入用的 `accessToken`，印出來就會留在對話紀錄裡。只輸出符合的程序 ID：
     - Windows（PowerShell）：
       ```powershell
       $p = '<專案絕對路徑>'
       $a = $p.Replace('/', '\')
       Get-CimInstance Win32_Process -Filter "Name='Unity.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine.Replace('/', '\').IndexOf($a, [StringComparison]::OrdinalIgnoreCase) -ge 0 } | Select-Object -ExpandProperty ProcessId
       ```
       比對時不分大小寫，因為磁碟機代號可能是 `f:` 也可能是 `F:`。
     - macOS：`pgrep -f "<專案絕對路徑>"`，只會輸出程序 ID。
   - 有的話，請使用者先關閉 Unity 再繼續。
   - 只有 `Temp/UnityLockfile`、但沒有對應程序時，是上次 Unity 異常結束留下的殘留檔，可以繼續，不需要刪除。
3. **檢查過舊的套件**：使用者專案原本的套件如果比這個 Unity 版本要求的最低版本還舊，會在第 4 步編譯失敗，SDK 也就沒辦法驗證。
   - 編輯器要求的最低版本記錄在 `<Unity 安裝目錄>/Editor/Data/Resources/PackageManager/Editor/manifest.json`（macOS 是 `Unity.app/Contents/Resources/PackageManager/Editor/manifest.json`），格式是 `packages.<套件名>.minimumVersion`。Unity 安裝目錄的找法見第 4 步。
   - 拿專案 `Packages/manifest.json` 的每個 `com.unity.*` 相依去比對。如果版本是一般版號而且低於 `minimumVersion`，就列出來（逐段比數字；同版號的 `-pre.N` 預覽版比正式版低；`file:`、Git 網址這類不是版號的跳過），例如「com.unity.inputsystem 1.12.0 → 至少 1.20.1」。
   - 有過舊的套件時，**用問答框問使用者一次**要不要一併升到 `minimumVersion`，選項是「一併升級（建議）」和「不升級，照原樣繼續」。這超出安裝 SDK 的範圍，不能自己決定。同意的話，在第 2 步一起改；不同意的話，就照原樣繼續，並提醒使用者第 4 步可能會因此編譯失敗。
   - 找不到 Unity 安裝目錄時，跳過這項檢查。
4. 備份（一鍵設定會改到 `Assets/` 裡的檔案，所以備份一定要涵蓋 `Assets/`）：
   - **專案有 git，而且工作目錄是乾淨的**：用 git 還原即可，不另外備份。還原方式：`git checkout -- Packages ProjectSettings Assets`；新增的檔案用 `git clean -fd Packages Assets`，執行前先用 `-n` 列出會刪除哪些檔案。
   - **專案沒有 git，或工作目錄不乾淨**：直接手動備份，**不要問使用者，也不要自己建立 git**。備份全部放在專案根目錄，**不要放在 `Assets/` 底下**，否則 Unity 會把備份當成資產匯入：
     - **先處理上次留下的備份**：下面任何一個備份已經存在（例如上次安裝留下的），先把它改名，在名稱後面加上 `-<日期時間>`（例如 `ProjectSettings.bak-multivr-20261222-1530/`），不要刪掉，也不要直接複製過去。資料夾已經存在時，`cp -r` 會把新備份複製到舊資料夾**裡面**，變成兩層。回報時告訴使用者舊備份改成了什麼名字。
     - `Packages/manifest.json` 複製成 `Packages/manifest.json.bak-multivr`。
     - 整個 `ProjectSettings/` 複製成 `ProjectSettings.bak-multivr/`。
     - `Assets/` 底下所有 `.asset` 檔（含 `.meta`），保留相對路徑複製到 `Assets.bak-multivr/`。這樣 Render Pipeline asset 這類被重新寫入的設定檔才能還原。
     - `Assets/Plugins/Android/AndroidManifest.xml` 存在的話，也保留相對路徑複製到 `Assets.bak-multivr/`，第 4 步第 7、8 點會改它。
     - 把 `Assets/` 底下目前所有檔案（含 `.meta`）相對於 `Assets/` 的路徑，一行一個寫進專案根目錄的 `assets-before-multivr.txt`，第 5 步拿來比對哪些是新增的檔案。
   - 更新時，專案根目錄已經有上次的 `multivr-install.log`、`multivr-setup.log` 的話，也一樣加上 `-<日期時間>` 改名保留，第 4 步會寫新的 log。

## 2. 修改 Packages/manifest.json
用 JSON 解析後再寫回去（例如 python 或 node），不要用字串取代。保留原本的鍵順序，縮排用 2 個空白。

1. **scopedRegistries**：確保有 OpenUPM，而且 scopes 包含 `com.cysharp.unitask` 和 `com.endel.nativewebsocket`。
   - 已經有 `url` 是 `https://package.openupm.com` 的項目：把缺少的 scope 加進去，原本的 scope 保留。
   - 沒有的話，新增：
     ```json
     { "name": "OpenUPM", "url": "https://package.openupm.com", "scopes": ["com.cysharp.unitask", "com.endel.nativewebsocket"] }
     ```
2. **dependencies**：設定 `com.unity.multivr`。更新時（第 0 步判斷過）直接改成新值：
   - Git：`"com.unity.multivr": "https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git#v1.0.3"`
   - tgz：先把 tgz 複製到專案的 `Packages/` 資料夾，讓專案自帶這個檔案，換電腦也能用。再設成 `"com.unity.multivr": "file:com.unity.multivr-1.0.3.tgz"`，路徑相對於 `Packages/`。更新版本時，刪掉 `Packages/` 裡的舊 tgz。
3. 其他相依套件（Meta XR、OpenXR、WebRTC、Newtonsoft）會由 SDK 的 package.json 自動帶入，**不要手動加**。

## 3. 備用方案：手動修改 ProjectSettings/ProjectSettings.asset
**一般情況跳過這一步**，Player 設定會由第 4 步的一鍵設定處理。只有在找不到 Unity 執行檔、沒辦法執行第 4 步時，才用這個方式改最基本的 Player 設定。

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

## 4. 驗證並執行一鍵設定
用 batchmode 開兩次專案：第一次讓 Unity 下載套件、切換到 Android 平台並編譯；第二次執行 SDK 內建的一鍵設定。第一次需要幾分鐘。

1. 找 Unity 執行檔，版本要跟 `m_EditorVersion` 一樣：
   - Windows：`C:/Program Files/Unity/Hub/Editor/<版本>/Editor/Unity.exe`；如果裝在別的地方，看 `%APPDATA%/UnityHub/secondaryInstallPath.json` 記錄的路徑，執行檔在 `<該路徑>/<版本>/Editor/Unity.exe`。
   - macOS：`/Applications/Unity/Hub/Editor/<版本>/Unity.app/Contents/MacOS/Unity`
   - 找不到的話，改做第 3 步的備用方案，並在第 5 步請使用者自己打開專案，按 `MultiVR ▸ 設定專案`。
2. **怎麼執行 Unity**：Unity 切到 Android 平台時，會啟動常駐的 `adb.exe`（Android 連線工具）。直接執行 Unity 時，adb 可能會繼承標準輸出，讓輸出管線一直關不掉；用 `Start-Process -Wait` 時，PowerShell 會等 Unity 和它啟動的所有子程序都結束。兩種寫法都會連 adb 一起等，**Unity 結束了指令也不會結束**。請照下面的方式執行，只等 Unity 本身結束。adb 是 Android 開發會用到的工具，使用者原本就在執行的 adb **不要結束掉**，只有遇到下面的崩潰才重設；這一步自己留下的 adb，則在第 6 點清掉。
   - **第一次執行 Unity 之前，先記下 adb 有沒有在執行**，第 6 點會用到：Windows 用 `@(Get-Process adb -ErrorAction SilentlyContinue).Count`，macOS 用 `pgrep -x adb`。沒有 adb 時，有些環境會把這行（以及第 1 步第 2 點找不到程序時）當成指令失敗、回傳 exit 1；看輸出的數字或有沒有輸出就好，不是錯誤。
   - Windows（PowerShell）：
     ```powershell
     $u = Start-Process -FilePath '<Unity>' -ArgumentList '<參數>' -PassThru -WindowStyle Hidden
     $null = $u.Handle   # 先取得 handle，之後才讀得到 ExitCode
     $u.WaitForExit()
     "exit=$($u.ExitCode)"
     ```
   - macOS：`'<Unity>' <參數> > /dev/null 2>&1 < /dev/null; echo "exit=$?"`
   - 結果一律看 `-logFile` 指定的 log，不要靠指令的輸出。
   - **Unity 一開啟就崩潰**（Windows 的 exit code 是 `-1073740791`，事件檢視器的失敗模組是 `OVRPlugin.dll`）：可能是殘留的 adb 狀態異常，跟專案設定無關，不要急著還原專案。先執行 `& '<Unity 安裝目錄>/Editor/Data/PlaybackEngines/AndroidPlayer/SDK/platform-tools/adb.exe' kill-server`，再重跑同一個指令。這會中斷目前的 adb 連線，執行前先告訴使用者。重跑還是崩潰的話就停下來，把結果告訴使用者。

   第一次執行的參數：
   ```
   -batchmode -quit -nographics -projectPath "<專案>" -buildTarget Android -logFile "<專案>/multivr-install.log"
   ```
   這一步也會把平台切換到 Android。
3. 檢查 log：
   - `An error occurred while resolving packages` 或 `Unable to add package`：套件下載失敗。如果是 Git 來源，通常是網路問題；如果是 OpenUPM，就是網路被擋。把 log 裡的相關行給使用者看。
   - `error CS`：有編譯錯誤，看錯誤的檔案路徑在哪裡：
     - `Library/PackageCache/com.unity.multivr@...`：SDK 本身的問題，把錯誤行完整列出來，請使用者回報給 SDK 提供者。
     - `Library/PackageCache/<其他套件>@...`：通常是那個套件版本太舊。照第 1 步第 3 點查它的 `minimumVersion`，問使用者要不要升級，同意後改 manifest 再重跑一次驗證。
     - `Assets/...`：使用者自己的程式碼，說明跟 SDK 無關。
     - 只要編譯沒有通過，就要明確告訴使用者：**SDK 能不能編譯過還沒有被驗證**。
   - 以下是**無害的訊息**，忽略即可，不用再查證：
     - `[AssemblyUpdater]`、`[API Updater]` 開頭的這一整組：`Failed to resolve assembly UniTask`、`Unable to update following assemblies:…MultiVR.Runtime.dll (… Error = 131)`、`Update finished with error`，以及跟著出現的 `TargetInvocationException`、`Mono.Cecil.AssemblyResolutionException` 堆疊。這個檢查是用來把舊版 Unity API 自動改成新版。SDK 的 DLL 是用同一版 Unity 編譯的，不需要更新，所以略過這個檢查沒有影響。回報時不用特別列出來。
     - `Native extension for Android target not found`、`Native extension for WindowsStandalone target not found`（batchmode 下的雜訊，就算已經裝了對應模組也會出現，實際打包不受影響）
     - `[Licensing::Module] Error: Access token is unavailable`（batchmode 沒有登入 Unity Hub 時會出現，不影響編譯）
4. 確認套件已經安裝：`Packages/packages-lock.json` 裡要有 `com.unity.multivr`。
5. **編譯通過後**，用第 2 點的方式執行一鍵設定（注意這次**不要**加 `-quit`，它完成後會自己結束 Unity）。參數：
   ```
   -batchmode -nographics -projectPath "<專案>" -buildTarget Android -executeMethod MultiVR.EditorTools.ProjectSetup.RunBatch -logFile "<專案>/multivr-setup.log"
   ```
   - exit code 0 代表全部成功；1 代表有步驟失敗；其他值（例如 `-1073740791`）代表 Unity 異常結束，不能當成設定成功。
   - 在 log 裡找 `[MultiVR Setup]` 開頭的行，裡面有每一步的結果，包括切換平台、Player 設定、啟用 OpenXR、啟用 Meta Quest 功能、目標機型、修正 Meta Project Setup 的必要項目、補上 SDK 權限。失敗的步驟會附上原因和手動做法，照實轉告使用者。
   - Player 設定那一行只列出**有改到**的項目。沒列出 IL2CPP、ARM64，而且 `ProjectSettings.asset` 的 `scriptingBackend` 還是 `{}` 時，是因為 Unity 6 的 Android 預設就是 IL2CPP、ARM64，原本就符合，不用再改。
   - log 出現 `executeMethod method MultiVR.EditorTools.ProjectSetup.RunBatch not found`：代表安裝的 SDK 版本太舊，還沒有一鍵設定功能。改成在第 5 步列出手動設定步驟（見套件 `Documentation~/guide/installation.md` 的「一鍵設定失敗時的手動步驟」）。
   - 編譯沒通過時，不要執行這一步。
6. **清掉殘留的 adb**（不管前面成功或失敗，最後一次執行 Unity 之後都要做）：batchmode 的 Unity 結束後，adb 會留在背景，使用者接著打開 Unity 時可能會在載入 `OVRPlugin.dll` 時直接當機，看起來就像專案被裝壞了。
   - 第一次執行 Unity 之前 adb **沒有**在執行：現在的 adb 是這一步留下的，直接重設，不用問使用者。之後 Unity 需要時會自己重新啟動 adb。
     - Windows：`& '<Unity 安裝目錄>/Editor/Data/PlaybackEngines/AndroidPlayer/SDK/platform-tools/adb.exe' kill-server`
     - macOS：`'<Unity 安裝目錄>/PlaybackEngines/AndroidPlayer/SDK/platform-tools/adb' kill-server`
     - 執行後確認 adb 已經不在了。
   - 第一次執行 Unity 之前 adb **已經**在執行：可能是使用者自己在用，不要結束它，改在第 5 步回報時提醒使用者。
   - 這個判斷只看「之前有沒有 adb」。使用者在安裝過程中自己用了 adb（例如另開 Android Studio）時也可能判斷錯，所以執行 `kill-server` 時要在回報裡寫出來，讓使用者知道連線為什麼斷了。
7. **核對相機等權限**（一鍵設定成功後一定要做，Unity 要關著）：Meta 的設定工具產生的 `Assets/Plugins/Android/AndroidManifest.xml` 會取代 SDK 自帶的 manifest，而它是看「目前開啟的場景」有沒有相機元件來決定要不要加相機權限，batchmode 沒有開啟場景，所以裡面不會有。一鍵設定的最後一步會自動補上，log 裡有一行 `[MultiVR Setup] SDK 權限`。
   - 有這一行而且成功：照下面核對兩個檔案，應該都已經補好，不用再改。
   - 沒有這一行（1.0.2（含）以前的 SDK）或這一步失敗：照下面補上。只補缺少的，其他內容不動。

   **缺少相機權限時，打包和安裝都會成功，但頭盔永遠無法定位，也不會跳出相機權限視窗。** 要核對的項目：
   - `Assets/Plugins/Android/AndroidManifest.xml`：在 `</manifest>` 前面加入下列項目，已經有相同 `android:name` 的就跳過。這份清單和 SDK 自帶的 `Library/PackageCache/com.unity.multivr@*/Runtime/Plugins/Android/AndroidManifest.xml` 一致；補完後拿兩份比對，SDK 那份有的 `uses-permission` 這份都要有。`HEADSET_CAMERA` 和 `CAMERA` 缺一個都不會定位；缺 `RECORD_AUDIO` 的話無法使用語音，也可能影響啟動時的權限流程。SDK 不需要圖片（`READ_MEDIA_IMAGES`）或儲存空間權限，不要加。
     ```xml
       <uses-feature android:name="com.oculus.feature.PASSTHROUGH" android:required="true" />
       <uses-permission android:name="horizonos.permission.HEADSET_CAMERA" />
       <uses-permission android:name="android.permission.CAMERA" />
       <uses-permission android:name="android.permission.RECORD_AUDIO" />
       <uses-permission android:name="com.oculus.permission.EYE_TRACKING" />
       <uses-permission android:name="com.oculus.permission.USE_SCENE" />
       <uses-permission android:name="com.oculus.permission.USE_ANCHOR_API" />
     ```
   - `Assets/Oculus/OculusProjectConfig.asset`：下面幾個欄位**原值是 0 才改**。這樣之後有人用 Meta 的工具更新 manifest 時，權限才不會又被刪掉。

     | 欄位 | 改成 |
     |---|---|
     | `  anchorSupport:` | `1` |
     | `  sceneSupport:` | `1` |
     | `  _insightPassthroughSupport:` | `2` |
     | `  isPassthroughCameraAccessEnabled:` | `1` |
     | `  _systemLoadingScreenBackground:` | `1` |

     最後一項是啟動畫面背景：`0` 是黑色，`1` 是現實畫面。開了現實畫面的 App，Meta 規定不能用黑色背景，打包時會出現 `Black System Splash Screen background is prohibited for MR apps`。1.0.2（含）以前的一鍵設定不會改這一項。manifest 裡有 `com.oculus.ossplash.background` 而且值是 `black` 的話，也一起改成 `passthrough-contextual`，跟 SDK 自帶的 manifest 一樣。
   - **只支援 Quest 3 / 3S**：SDK 要用 Quest 3 / 3S 的相機定位，其他機型裝得上但不會定位。一鍵設定會把機型改成只有 Quest 3 / 3S，log 裡有一行 `[MultiVR Setup] 目標機型`。這裡只要確認以下三個地方都是這樣，沒改到的補上（例如那一步失敗，或用的是還沒有這一步的舊版 SDK）。只改一個的話，打包時可能又被另外兩個蓋回去：
     - `Assets/Oculus/OculusProjectConfig.asset` 的 `  targetDeviceTypes:` 改成 `0400000005000000`（Quest 3 是 4、Quest 3S 是 5，每個值是 4 個位元組）。
     - `Assets/XR/Settings/OpenXR Package Settings.asset` 裡 `featureIdInternal: com.unity.openxr.feature.metaquest` 那個區塊的 `targetDevices:` 清單：`manifestName` 是 `eureka`（Quest 3）和 `quest3s` 的 `enabled` 維持 `1`，其他（`quest`、`quest2`、`cambria` 等）改成 `0`。檔案裡這個區塊可能不只一個，每個都要改。
     - `Assets/Plugins/Android/AndroidManifest.xml` 的 `com.oculus.supportedDevices`，`android:value` 改成 `quest3|quest3s`，跟 SDK 自帶的 manifest 一樣。
     更新時也要檢查這三處，已經是這樣就不用改。
   - **從舊版更新時**（第 0 步判斷過）：v1.0.0 的安裝步驟會在 `Assets/Plugins/Android/AndroidManifest.xml` 加入 `android.permission.READ_MEDIA_IMAGES` 和 `android.permission.READ_EXTERNAL_STORAGE`，SDK 已經不需要。但使用者自己的功能可能會用到（例如讀相簿、存截圖），刪之前先在 `Assets/` 底下的 `.cs` 搜尋 `READ_MEDIA_IMAGES`、`READ_EXTERNAL_STORAGE`、`ExternalStorageRead`、`MediaStore`、`NativeGallery`：
     - 都沒找到：把這兩行 `uses-permission` 刪掉。
     - 有找到：先不要刪，列出檔案和行號，用問答框問使用者「刪掉（SDK 不需要）」還是「保留（我的功能會用到）」，不要標「（建議）」。
     這是本步驟唯一要刪除的內容，其他項目照樣只補不刪。
   - 改完後重新讀檔，確認 manifest 仍是合法的 XML，而且上面 7 個項目都在、沒有重複。
   - 一鍵設定是由使用者自己在 Unity 裡按的（第 4 步沒辦法執行，或有步驟失敗後重試），也一樣要核對這一步。請使用者按完後關閉 Unity 並告訴你，再由你核對，缺少的補上。
8. **手勢追蹤**（接在第 7 點後面做，Unity 一樣要關著）：照第 0 步的答案設定。一鍵設定預設是只用手把。
   - `Assets/Oculus/OculusProjectConfig.asset` 的 `  handTrackingSupport:`：「開啟」改成 `1`，「只用手勢」改成 `2`，「不開啟」改成 `0`。
   - 選「開啟」或「只用手勢」時，在 `Assets/Plugins/Android/AndroidManifest.xml` 的 `</manifest>` 前面加入下面兩行，已經有相同 `android:name` 的就跳過。「只用手勢」時，`android:required` 改成 `"true"`。
     ```xml
       <uses-permission android:name="com.oculus.permission.HAND_TRACKING" />
       <uses-feature android:name="oculus.software.handtracking" android:required="false" />
     ```
   - 選「不開啟」時，manifest 已經有這兩行的話就刪掉，避免設定互相矛盾。
   - 改完後一樣重新讀檔，確認 manifest 仍是合法的 XML。
9. **關掉 URP 的 HDR**（接在第 8 點後面做，Unity 一樣要關著；專案不是 URP 就跳過）：Quest 上 URP 開 HDR 時，畫面沒有 alpha 通道。SDK 在使用者走到遊玩區域邊界時，會把虛擬畫面變透明讓現實畫面透出來，有 HDR 時**現實畫面透不出來，只會看到一片黑**。打包、定位都正常，很難看出原因。
   - 找 Android 用的 Render Pipeline asset：`ProjectSettings/QualitySettings.asset` 裡 `m_PerPlatformDefaultQuality` 的 `Android: N`，代表第 N 個（從 0 開始）品質等級；那個等級的 `customRenderPipeline` 有值，就用它的 guid；沒有值，就用 `ProjectSettings/GraphicsSettings.asset` 的 `m_CustomRenderPipeline`。拿 guid 到 `Assets/` 底下的 `.meta` 找出對應的 `.asset`。
   - 把那個 `.asset` 裡的 `  m_SupportsHDR: 1` 改成 `  m_SupportsHDR: 0`，其他不動。
   - 這個檔案在第 1 步的備份範圍內，回報時列在「內容被改過的 `.asset` 檔」。

## 5. 回報使用者
用條列告訴使用者：
1. **改了什麼**：manifest 改了哪幾個項目；一鍵設定改了哪些設定（照 `[MultiVR Setup]` 的 log 列出）；第 4 步第 7 點補了哪些權限、從舊版更新時刪了哪些舊權限；第 4 步第 8 點的手勢追蹤設成哪一種；第 9 點有沒有關掉 HDR、改的是哪個檔案。最上面「會修改的範圍」列出的 Meta 變動是預期中的，簡短帶過即可，不要當成異常。
   - 用 git 備份的話：列出 `git status --short` 的結果。
   - 手動備份的話：拿 `assets-before-multivr.txt` 比對目前的 `Assets/`，**明確列出新增了哪些檔案**；再拿 `Assets.bak-multivr/` 比對，列出內容被改過的 `.asset` 檔。
   - **怎麼還原**：先關閉 Unity。git 備份照第 1 步第 4 點的指令還原。手動備份則用 `manifest.json.bak-multivr` 蓋回 manifest，用 `ProjectSettings.bak-multivr/` 蓋回 `ProjectSettings/`，用 `Assets.bak-multivr/` 蓋回被改過的 `.asset` 和 `AndroidManifest.xml`，最後刪除剛才列出的新增檔案。
2. **驗證與設定結果**：編譯結果，以及一鍵設定每一步的結果。
3. **剩下要手動做的事**：只有在一鍵設定沒有執行或有步驟失敗時才需要。請使用者打開 Unity，按 `MultiVR ▸ 設定專案` 再試一次；還是失敗的話，就照 log 裡提供的手動做法處理。
4. **下一步怎麼開始用**：套件裡的 `Documentation~` 資料夾在 Unity 的 Project 視窗裡看不到，提到文件時一律給 GitHub 網址：`https://github.com/fiveg-mobilityplus/multivr-unity-sdk/blob/<版本 tag>/<檔案路徑>`，例如 `…/blob/v1.0.3/Documentation~/guide/headset.md`。先說明範例場景只是用來確認安裝、伺服器連線和定位正常的範例，不是一定要用它。使用者已經有自己的場景的話，照 `Documentation~/guide/headset.md`「快速開始」，把 `manager.prefab` 和 Camera Rig 的物件結構加進自己的場景即可；但建議第一次先用範例場景跑通，再整合到自己的場景。下面兩點「自己放範例場景、填伺服器資訊」的步驟，等第 5 點問完、使用者選「不用，我自己來」才講；選了放入的話，就由第 6 節代做，不用講：
   - 把 `Packages/MultiVR/Runtime/SampleScene.unity` 複製到 `Assets/` 再開啟。請在 Unity 編輯器裡用 Ctrl+D 或拖曳複製，**不要直接複製檔案系統裡的 .meta**，否則會造成 GUID 衝突。
   - 選取 `MultiVRComponent/[BuildingBlock] Camera Rig`，在 `MultiVRGIS` 填入伺服器 IP（`Wb_i P`、`Udp_ip`）和 `Map Name`，這些資訊要向 SDK 提供者索取。埠號（`Wb_port`、`Udp_port`）維持預設的 5000、7000 即可。
   - 打包後第一次啟動 App 時，**相機權限要按「允許」**，再看向 ArUco 標記站定約 1 秒。
   - 打包安裝到頭盔後，可以接上電腦請你檢查有沒有裝對（見第 7 節）。
   - 不論用範例場景還是自己的場景，都要提醒：
     - **每台頭盔都要先安裝 Lobby（頭盔待機程式）並開著它**，遊戲是由 Lobby 啟動的，沒開 Lobby 後台就叫不起遊戲。APK 下載：`https://drive.google.com/drive/folders/1_5ZGR_VnQJ6P9skGZ-Hs-CQEoCzxDGWa?usp=sharing`；安裝說明：`https://github.com/fiveg-mobilityplus/fiveg-MultiVRPlugin/blob/main/docs/guide/lobby.md`。
     - **要另外製作 Content Server**（場地電腦上的遊戲伺服器）：SDK 不包含這個程式，沒有它連上後台，頭盔就不會啟動遊戲。要接收的指令、要回報的狀態和範例程式見 `Documentation~/guide/content-server.md`。
     - **結束遊戲**：工作人員結束遊戲時，SDK 會自動關閉 App，不用另外寫。有訂閱 `WSMessage_CloseGame` 的話，SDK 就不會自動關閉，要由遊戲自己呼叫 `QuitGame()`，見 `Documentation~/guide/multiplayer.md`〈結束遊戲〉（網址結尾加 `#結束遊戲`）。
     - **更新時**，在 `Assets/` 底下的 `.cs` 搜尋 `OnWSConnectClose`、`OnWSOnMeesage`、`WSMessage_CloseGame`、`OnWebAction_StartGame`、`OnWebAction_PauseGame`，列出檔案和行號，照下面說明：
       - 用 `OnWSConnectClose`，或用 `OnWSOnMeesage` 比對 `disconnect` 來關閉 App 的：這是 1.0.0 的寫法，現在 SDK 會自動關閉，可以刪掉。關閉前要先做其他事的，改成訂閱 `WSMessage_CloseGame`，否則 App 會立即關閉。
       - 有訂閱 `WSMessage_CloseGame` 的：確認處理的最後有呼叫 `QuitGame()`。
       - 有訂閱 `OnWebAction_StartGame`、`OnWebAction_PauseGame` 的：後台不會把開始與暫停送給頭盔，這些程式不會執行，要改由 Content Server 通知。
   - 完整說明從套件的 `README.md` 目錄開始看，包括物件結構、事件 API 和疑難排解。
   - 提醒使用者：如果打開 Unity 時直接當機，先執行第 4 步第 6 點的 `kill-server` 指令再開一次（回報時把完整路徑填好，讓使用者可以直接貼上執行），不需要還原專案。
5. **詢問要不要代為放入範例場景**：只有在一鍵設定成功時才問。回報完之後，用問答框一次問以下兩題：
   - 「要不要幫你把範例場景放進 Assets/MultiVR/？」選項：
     - 「放入，並設為打包的第一個場景（建議）」：打包後一開啟就是範例場景。
     - 「放入，加在打包清單最後面」
     - 「只放入，不加進打包清單」
     - 「不用，我自己來」
     打包清單原本是空的，就不要問順序，把前兩個選項合併成「放入並加進打包清單（建議）」。
   - 「伺服器資訊要現在填進範例場景嗎？」選項：「現在填（建議）」和「先跳過，之後在 Unity 填」。
   使用者選了放入，就做下面的「## 6. 放入範例場景」；選「不用」的話，就讓他照上面的步驟自己操作。
6. **清理**（使用者選了放入範例場景的話，等第 6 節做完再做）：如果你為了讀這份 SKILL.md 而把 SDK clone 或解壓縮到暫存目錄，結束前把那個暫存目錄刪掉。手動備份的檔案和兩個 log（包括第 1 步改名保留的舊備份和舊 log）先保留，告訴使用者確認沒問題後可以刪除哪些項目。

## 6. （使用者同意才做）放入範例場景
這一步要在 Unity 關閉時做，做完再請使用者打開 Unity。

1. **找到範例場景**：在 `Library/PackageCache/` 底下找 `com.unity.multivr@*` 開頭的資料夾，場景在裡面的 `Runtime/SampleScene.unity`。
2. **複製場景**：只複製 `.unity`，放到 `Assets/MultiVR/SampleScene.unity`。**不要複製套件裡的 `.meta`**，否則會跟套件裡的場景 GUID 衝突。`Assets/MultiVR/SampleScene.unity` 已經存在時（通常是舊版 SDK 放的，內容可能跟新版不同），先讀出裡面的 `wb_iP`、`udp_ip`、`MapName`，再用問答框問使用者：
   - 「覆蓋，沿用舊場景填的伺服器資訊（建議）」：覆蓋後，在第 6 點把讀到的值填回去，不用再問。
   - 「覆蓋，伺服器資訊重新填」
   - 「另存為 SampleScene 2.unity」：舊場景保留不動。
   使用者在舊場景裡自己加的物件，覆蓋後就沒有了；問題裡要寫出這一點。
3. **自己產生 `.meta`**：用新的隨機 GUID（32 個小寫十六進位字元，例如 python 的 `uuid.uuid4().hex`），寫入 `Assets/MultiVR/SampleScene.unity.meta`：
   ```
   fileFormatVersion: 2
   guid: <新的 GUID>
   DefaultImporter:
     externalObjects: {}
     userData: 
     assetBundleName: 
     assetBundleVariant: 
   ```
   `Assets/MultiVR/` 是新建立的資料夾時，Unity 開啟時會自己幫資料夾產生 `.meta`，不用處理。
4. **加入打包場景清單**：修改 `ProjectSettings/EditorBuildSettings.asset` 的 `m_Scenes`，只動這個欄位：
   - `m_Scenes: []`：換成
     ```
       m_Scenes:
       - enabled: 1
         path: Assets/MultiVR/SampleScene.unity
         guid: <新的 GUID>
     ```
   - 已經有其他場景：照第 5 步使用者選的，放在第一個或最後面。選「只放入」的話，這一步跳過。
5. **換掉舊版 UI 輸入模組**：`ProjectSettings/ProjectSettings.asset` 的 `activeInputHandler` 是 `1`（只啟用新版 Input System，Unity Hub 範本建立的新專案通常是這個值）時才做。`0`（只用舊版）和 `2`（兩種都用）時，舊版模組可以正常運作，跳過這一點。範例場景的 `EventSystem` 用的是舊版 `StandaloneInputModule`，在這個設定下每一幀都會報 `InvalidOperationException`，UI 也不能操作。**不要改 `activeInputHandler`**，只改複製出來的場景：
   - 把 `m_Script` 裡的 `guid: 4f231c4fb786f3946a6b90b886c48677`（StandaloneInputModule）換成 `guid: 01614664b831546d2ae94a42149d80ac`（InputSystemUIInputModule），其他不動。預設操作會在執行時自動套用。
   - 使用者要用自己的場景時，提醒他選取 `EventSystem`，有出現 **Replace with InputSystemUIInputModule** 按鈕就按下去。
6. **填伺服器資訊**（使用者在第 5 步選了「現在填」，或在第 2 點選了沿用舊場景的值才做；沿用舊值時直接填入讀到的值，不用問下面的問題）：
   - 埠號**不用問**，WebSocket（`wb_port`）和 UDP（`udp_port`）直接沿用範例場景的預設值 5000、7000，不要修改。
   - 用問答框一次問 2 題，每一題的問題文字都要寫「要輸入其他值，請選 Other 直接輸入」：
     | 問題 | 選項 |
     |---|---|
     | 伺服器 IP 是多少？請選 Other 直接輸入。WebSocket 和 UDP 會用同一個 IP；兩個不同時，用逗號分隔（WebSocket, UDP）。 | 「先跳過，之後在 Unity 填」、「還沒拿到 IP，要向 SDK 提供者索取」 |
     | 地圖名稱（Map Name）？ | 「5F（程式預設值）」、「先跳過」 |
   - IP 這一題**不要放任何範例 IP 當選項**，讓使用者自己輸入。兩個選項都代表先不填；選「還沒拿到 IP」的話，回報時提醒使用者向 SDK 提供者索取。
   - 檢查輸入：IP 要是 IPv4 位址或主機名稱。格式不對的欄位，再用問答框問一次那一題。
   - 選「先跳過」或「程式預設值」的欄位不要改，回報時列為「還沒填」或「使用預設值」。IP 沒填時，先讀場景裡的值再回報：是 `192.168.99.200` 就寫明「目前是場館後台的預設位址，在場館可以直接用，在其他網路測試時要改成那邊的伺服器 IP」；是其他值（1.0.2（含）以前的版本）就寫明「目前是範例值 <場景裡的 IP>，打包前一定要改成你們的伺服器 IP，否則連不上伺服器」。
   - 改法：在複製出來的場景裡，找 `wb_iP:` 那一行所在的 MonoBehaviour 區塊（同一個區塊裡有 `udp_ip`），只改 `wb_iP` 和 `udp_ip` 這兩行的值。地圖名稱的欄位叫 `MapName`，範例場景裡沒有這一行（代表使用預設值 `5F`）：使用者自己輸入的地圖名稱正好是 `5F` 時，跟選「程式預設值」一樣，不用加這一行。使用者有提供其他地圖名稱時，在 `udp_port:` 那一行下面加上一行 `  MapName: <地圖名稱>`，縮排和上面幾行一樣是 2 個空白。值裡有 `:` 或 `#` 等特殊字元時，要用引號包起來。
7. **回報**：告訴使用者場景放在 `Assets/MultiVR/SampleScene.unity`、已經加入打包場景清單，以及填了哪些欄位、哪些還沒填。請他打開 Unity 後開啟這個場景，在 `MultiVRComponent/[BuildingBlock] Camera Rig` 的 `MultiVRGIS` 確認欄位值，再從 Build Profiles 打包到頭盔。

## 7. 打包後檢查（使用者說打包好了、問裝得對不對，或說沒有定位時）
只讀取狀態，不要改專案。`adb` 和 `aapt2` 都在 `<Unity 安裝目錄>/Editor/Data/PlaybackEngines/AndroidPlayer/SDK/` 底下（`platform-tools/`、`build-tools/<版本>/`）。

1. **APK 權限**：`aapt dump badging <apk>`（在同一個 `build-tools/<版本>/` 底下），`uses-permission` 和 `uses-feature` 都會列出來；`aapt2 dump permissions` 只看得到權限，看不到 `com.oculus.feature.PASSTHROUGH`。要有 `horizonos.permission.HEADSET_CAMERA`、`android.permission.CAMERA`、`android.permission.RECORD_AUDIO`。沒有的話，回去做第 4 步第 7 點，再請使用者重新打包；在頭盔上重開 App 或調整設定都沒有用。安裝時有開啟手勢追蹤的話，還要有 `com.oculus.permission.HAND_TRACKING`，沒有的話回去做第 4 步第 8 點。支援機型和啟動畫面背景用 `aapt dump xmltree <apk> AndroidManifest.xml` 看：`com.oculus.supportedDevices` 要是 `quest3|quest3s`，`com.oculus.ossplash.background` 要是 `passthrough-contextual`，不是的話回去做第 4 步第 7 點。
2. **頭盔上的 App**：`adb devices` 確認有連線，再用 `adb shell dumpsys package <applicationIdentifier>` 看 `lastUpdateTime` 是不是最新打包的那一版，以及上面三個權限是不是 `granted=true`。是 `false` 的話，請使用者在頭盔的「設定 ▸ 應用程式 ▸ 權限」開啟。
3. **執行紀錄**：`adb logcat -d -s Unity`。同一行會重複幾千次，先去除重複再看：

   | log | 意思 |
   |---|---|
   | `Permission not allow. Skipping update.` 一直出現 | 缺相機權限，看第 1、2 點。在使用者按「允許」之前短暫出現是正常的 |
   | `Failed to initialize Insight Passthrough` | manifest 少了 `com.oculus.feature.PASSTHROUGH`，做第 4 步第 7 點 |
   | `[NET] WebSocket open` | 已連上伺服器。只有 `connecting` 沒有 `open`，就檢查 IP 和網路 |
   | `[NET] 未送位置：SlamState=Init` | 還沒定位成功，所以還沒送出位置，不是 UDP 壞掉 |
   | `[SLAM] 第一次定位完成`，但使用者說畫面全黑 | 多半是站在遊玩區域邊界、SDK 切成現實畫面，但 HDR 讓現實畫面透不出來。檢查第 4 步第 9 點。注意 `adb exec-out screencap` 截圖本來就會把現實畫面拍成黑色，不能用截圖判斷 |
   | `You are trying to read Input using the UnityEngine.Input class` | 場景還在用舊版輸入模組，做第 6 節第 5 點 |
   | `The referenced script on this Behaviour (Game Object 'UI') is missing` 共 2 次 | 範例場景的已知問題，不影響功能 |

回報時把「已確認正常」和「還沒驗證」分開列，不要只因為打包成功就說裝對了。
