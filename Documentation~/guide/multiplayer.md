# 多人同步與場館指令

[← 返回文件首頁](../../README.md#目錄)

## 顯示其他玩家

SDK 會自動完成玩家同步，不需要另外寫網路程式：

1. 首次定位完成後，`MultiVRComponent` 每 0.05 秒上傳一次玩家位置。
2. 後台透過 UDP 分送附近玩家的位置。
3. `MultiVRGIS` 用 `User Prefab` 為每位玩家產生角色，並平滑更新位置與朝向。

要換成自己的角色，把 Prefab 指定給 `MultiVRGIS` 的 `User Prefab` 欄位即可。使用 URP 時，角色材質也要用 URP 的 Shader，否則打包後可能無法正常顯示。

需要自行處理玩家資料時，訂閱 `OnDetectNearbyUserData`，會收到 `List<User>`：

| 欄位 | 型別 | 內容 |
|---|---|---|
| `ClientId` | `string` | 玩家的頭盔 ID，預設是頭盔的區網 IP |
| `Position` | `Vector3` | 位置。使用 ArUco 定位時高度固定為 1.75 公尺，不會反映對方蹲下或跳起 |
| `Rotation` | `Vector3` | 朝向（euler 角） |

> 這個同步只包含玩家的位置與朝向。道具、分數、關卡進度等遊戲狀態，需要由遊戲內容透過 [Content Server](content-server.md) 自行同步。

## 接收場館指令

| 指令 | 誰會收到 | 要做的事 |
|---|---|---|
| 開始、暫停遊戲 | Content Server | 由 Content Server 通知頭盔並回報狀態，見 [Content Server 製作](content-server.md#要接收的指令) |
| 緊急警報 | 頭盔：`OnEmergencyAlert`、`OnEmergencyClear` | 見[緊急警報 UI 建議](events.md#緊急警報-ui-建議) |
| 結束遊戲 | 頭盔：`WSMessage_CloseGame` | 見[結束遊戲](#結束遊戲) |

> **頭盔不會收到開始與暫停。** 後台只把這兩個指令送給 Content Server，在 Content APK 訂閱 `OnWebAction_StartGame`、`OnWebAction_PauseGame` 不會觸發。遊戲狀態與載入進度也由 Content Server 回報。

## 結束遊戲

從操作頁面結束遊戲時，SDK 會自動關閉 App，頭盔回到 Lobby，不需要另外寫程式。

關閉前要先做其他事（例如淡出畫面）時，才需要訂閱 `WSMessage_CloseGame`。**訂閱之後 SDK 就不會自動關閉，要由你的程式呼叫 `QuitGame()`**：

```csharp
using UnityEngine;

public class MultiVRQuitHandler : MonoBehaviour
{
    MultiVRGIS gis;

    void OnEnable()
    {
        gis = MultiVRGIS.Instance;
        if (gis != null) gis.WSMessage_CloseGame += HandleCloseGame;
    }

    void OnDisable()
    {
        if (gis != null) gis.WSMessage_CloseGame -= HandleCloseGame;
    }

    void HandleCloseGame()
    {
        // 在這裡做關閉前的處理
        gis.QuitGame();   // 正式版呼叫 Application.Quit()，在編輯器中停止播放
    }
}
```

> **舊版 SDK 不會自動關閉 App。** 使用 1.0.1 時，請更新 SDK，或把上面的元件放到場景中。1.0.0 收到結束指令時觸發的是 `OnWSConnectClose`，當時的寫法（用 `OnWSConnectClose`，或從 `OnWSOnMeesage` 比對 `disconnect`）更新後都可以刪掉；需要關閉前處理的，改成訂閱 `WSMessage_CloseGame`。

App 可能在收到指令後立即關閉，需要保存的資料請在遊戲進行中就保存。場地驗收時，請確認從操作頁面結束遊戲後 App 會關閉。

[← 返回文件首頁](../../README.md#目錄)
