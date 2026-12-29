# Log

[← 返回文件首頁](../../README.md#目錄)

## Log 說明

用 `adb logcat -s Unity` 即時查看，按 Ctrl+C 結束。要存成檔案（例如回報問題時附上），改用 `adb logcat -d -s Unity > unity.log`，會把目前的 log 存下來後自動結束。同一行可能重複很多次，請先過濾再判讀。

| 內容 | 意思 |
|--------|------|
| `Permission not allow. Skipping update.` 持續出現 | 缺少相機權限。玩家按下「允許」之前短暫出現是正常的 |
| `Failed to initialize Insight Passthrough` | manifest 缺少 `com.oculus.feature.PASSTHROUGH` |
| `[NET] WebSocket open` | 已連上後台。只有 `connecting` 而沒有 `open`，請檢查位址與網路 |
| `[NET] 未送位置：SlamState=Init` | 還沒定位成功，所以還沒送出位置，不代表 UDP 有問題 |
| `[SLAM] 第一次定位完成` | 首次定位成功 |

---

## 疑難排解

| 症狀 | 可能原因／處理 |
|------|-----------------|
| 套件下載失敗 | 檢查 [OpenUPM 設定](installation.md#安裝步驟)，並確認網路能連到 GitHub 與 `package.openupm.com` |
| 安裝 SDK 時 Unity 停住不動 | 檢查有沒有 **Missing Signature** 視窗還沒關，按 **Close** |
| 選單沒有出現 **MultiVR** | Console 有編譯錯誤，先排除錯誤再重新開啟專案 |
| 打包時出現 OpenXR 或 Linear 相關錯誤 | 執行 **MultiVR ▸ 設定專案**，或照[手動步驟](installation.md#一鍵設定失敗時的手動步驟)調整 |
| 啟動後沒有跳出相機權限視窗，也無法定位 | APK 缺少相機權限，[補上權限](installation.md#核對權限)後重新打包 |
| 相機權限按了「允許」，還是無法定位 | 相機視窗裡的「頭戴式裝置相機」預設沒有勾選。到頭盔的「設定 ▸ 應用程式 ▸ 權限」開啟，或移除 App 重新安裝後再允許一次，見[第一次啟動的權限視窗](delivery.md#第一次啟動的權限視窗) |
| 已允許權限，仍一直無法定位 | 看向牆面標記站定，頭部不要太歪（左右傾斜 15° 以內、俯仰 30° 以內），並讓標記完整出現在視野中間，太靠邊、太高或靠得太近都偵測不到。再確認 `Map Name` 與後台一致，標記在 `Max Detect Distance` 範圍內 |
| 一直連不上後台 | SDK 會嘗試連線 5 次。確認位址與網路後，重新啟動 App |
| 遊戲中途與後台斷線 | SDK 不會自動重連，請重新啟動 App |
| 從電腦直接啟動 App，頭盔上只看到 Lobby | App 被 Lobby 蓋住了，先停掉 Lobby 再啟動，見[打包步驟](delivery.md#打包步驟) 4。從操作頁面開啟遊戲時不會有這個問題 |
| 操作頁面開啟遊戲後，頭盔停在 Lobby | Content Server 沒有連上後台，或網址少了必要的值，見[連上後台](content-server.md#連上後台) |
| 按下開始或暫停，遊戲沒有反應 | 指令只會送給 Content Server，頭盔不會收到，見[要接收的指令](content-server.md#要接收的指令) |
| 結束遊戲後 App 沒有關閉 | SDK 1.0.1 以前不會自動關閉，請更新。有訂閱 `WSMessage_CloseGame` 時要自己呼叫 `QuitGame()`，見[結束遊戲](multiplayer.md#結束遊戲) |
| 看不到其他玩家 | 確認兩台頭盔都已完成定位，`Udp_ip` 是 IP 位址，且防火牆開放 UDP 7000 |
| 走到場地邊界時畫面變黑 | 使用 URP 時[關閉 HDR](installation.md#安裝步驟)。頭盔截圖本來就會把現實畫面拍成黑色，請戴上頭盔確認 |
| 出現 `You are trying to read Input using the UnityEngine.Input class` | 選取場景的 `EventSystem`，按下 **Replace with InputSystemUIInputModule** |
| 範例場景裡找不到 `MultiVRComponent` | 開到 Unity 範本同名的 `Assets/Scenes/SampleScene` 了，改開[從套件複製出來的場景](example.md#使用範例場景) |
| 手勢沒有反應 | 一鍵設定不會開啟手勢追蹤，做法見[手勢追蹤](xr-performance.md#手勢追蹤) |
| 範例場景的 `UI` 物件有 2 個 Missing Script | 已知問題，不影響功能。其他物件也有時，請確認 SDK 沒有編譯錯誤 |
| Unity 一開啟就當機，錯誤模組是 `OVRPlugin.dll` | 可能是殘留的 adb 造成。執行 `adb kill-server` 後重新開啟 Unity，會中斷目前的 adb 連線 |

[← 返回文件首頁](../../README.md#目錄)
