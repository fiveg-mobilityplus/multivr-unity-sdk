# 範例場景

[← 返回文件首頁](../../README.md#目錄)

範例場景用來確認安裝、後台連線和定位都正常。確認後，再照[頭盔端整合](headset.md#快速開始)把 SDK 加進自己的場景。

## 使用範例場景

1. 在 Project 視窗找到 `Packages/MultiVR/Runtime/SampleScene.unity`，**在 Unity 編輯器內複製到 `Assets/`**。套件內的檔案是唯讀的。Unity 範本專案本來就有一個同名的 `Assets/Scenes/SampleScene`，不要開錯。
2. 開啟複製出來的場景，選取 `MultiVRComponent/[BuildingBlock] Camera Rig`，在 `MultiVRGIS` 填入：
   - `Wb_i P` 與 `Udp_ip`：後台位址。預設是場館後台的 `192.168.99.200`，在場館不用改，**在其他網路測試時要換掉**。1.0.2（含）以前的版本，預設值只是範例，一定要換
   - `Wb_port` 與 `Udp_port`：維持預設的 5000 與 7000
   - `Map Name`：場地地圖名稱
3. 選取 `EventSystem`，有出現 **Replace with InputSystemUIInputModule** 按鈕就按下去。
4. 把場景加入 Build Profile，照[打包步驟](delivery.md#android-打包)安裝到頭盔。
5. 戴上頭盔，允許權限（相機視窗要先勾選「頭戴式裝置相機」，見[第一次啟動的權限視窗](delivery.md#第一次啟動的權限視窗)），看向牆上的標記站定約 1 秒。虛擬場景對齊實體空間就代表成功。

場景裡的彩色方塊標示原點與方向，可以用來核對對齊結果。`UI` 物件上有 2 個 Missing Script 是已知問題，不影響功能。

## 請 AI agent 代為安裝

SDK 內附 Claude Code 的安裝 skill，位於 [`.claude/skills/install-multivr-sdk/SKILL.md`](../../.claude/skills/install-multivr-sdk/SKILL.md)。它會修改 manifest、驗證編譯、執行一鍵設定、補上權限，並可代為放入範例場景。

**1. 先準備好這些**

- Unity 6000.3 以上的專案，並**關閉 Unity 編輯器**
- 後台位址與地圖名稱，可以之後再填

**2. 叫 agent 開始**

在 Unity 專案資料夾開啟 Claude Code，輸入：

```
用 https://github.com/fiveg-mobilityplus/multivr-unity-sdk.git 的 v1.0.3 安裝 MultiVR SDK。
請先讀套件裡的 .claude/skills/install-multivr-sdk/SKILL.md，照著步驟做。
```

使用 tgz 時，把網址換成 tgz 檔的路徑。想重複使用時，把 `.claude/skills/install-multivr-sdk/` 複製到專案的 `.claude/skills/`，之後輸入 `/install-multivr-sdk` 即可。

**3. 回答 agent 的問題**

agent 會詢問 SDK 版本、是否啟用手勢追蹤，以及是否放入範例場景。

**4. 確認結果**

完成後 agent 會列出修改過的檔案、每一步的結果與還原方式。打包完成後，也可以請它檢查 APK 的權限與頭盔的 log。

[← 返回文件首頁](../../README.md#目錄)
