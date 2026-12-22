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

> 這個同步只包含玩家的位置與朝向。道具、分數、關卡進度等遊戲狀態，需要由遊戲內容自行同步。

## 接收場館指令

| 指令 | 事件 | 建議處理 |
|---|---|---|
| 開始遊戲 | `OnWebAction_StartGame` | 開始計時、開放操作 |
| 暫停遊戲 | `OnWebAction_PauseGame` | 暫停遊戲邏輯，保留畫面與定位 |
| 遊戲狀態變更 | `OnUpdateGameStatus` | 依 `EGameStatus` 切換畫面 |
| 緊急警報 | `OnEmergencyAlert`、`OnEmergencyClear` | 見[緊急警報 UI 建議](events.md#緊急警報-ui-建議) |

需要向後台回報時：

| 方法 | 用途 |
|---|---|
| `WSSend_Prohress(int percent)` | 回報載入進度，0～100。方法名稱的拼字就是 `Prohress` |
| `WSSend_GameStatus(EGameStatus status)` | 回報 `GAME_IDLE`、`GAME_PLAYING`、`GAME_PAUSE`、`GAME_END` |

## 結束遊戲

從操作頁面結束遊戲時，由內容負責關閉 App。把下列元件放到場景中，收到結束指令（`WSMessage_CloseGame`）時就會關閉 App，頭盔回到待機程式：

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

    void HandleCloseGame() => gis.QuitGame();   // 正式版呼叫 Application.Quit()，在編輯器中停止播放
}
```

> 舊版 SDK（1.0.0）收到結束指令時觸發的是 `OnWSConnectClose`，跟連線中斷分不開，所以當時建議從 `OnWSOnMeesage` 自行比對 `headset_game_backend_command` 的 `disconnect`。這個寫法在新版仍然有效，但建議改用上面的事件。原本用 `OnWSConnectClose` 關閉 App 的，新版一定要改成 `WSMessage_CloseGame`，否則結束遊戲時 App 不會關。

App 可能在收到指令後立即關閉，需要保存的資料請在遊戲進行中就保存。場地驗收時，請確認從操作頁面結束遊戲後 App 會關閉。

[← 返回文件首頁](../../README.md#目錄)
