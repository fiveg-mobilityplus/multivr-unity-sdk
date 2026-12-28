# Content Server 製作

[← 返回文件首頁](../../README.md#目錄)

Content Server 是在場地電腦上執行的遊戲伺服器，頭盔上的 Content APK 連到它，才能一起玩同一場遊戲。**它由開發者製作並交付**：MultiVR SDK 只用在頭盔，不包含 Content Server。玩家之間要用哪一套連線方案（例如 Netcode for GameObjects、Mirror），也由開發者決定。

不論用哪一套方案，後台的要求都一樣：Content Server 用 WebSocket 連上後台，接收[三個指令](#要接收的指令)，並每秒[回報遊戲狀態](#要回報的狀態)。

> **沒有 Content Server 連上後台，頭盔就不會啟動遊戲。** 就算遊戲不需要玩家互相連線，也要交付一個負責收發這些訊息的 Content Server。

## 一場遊戲的流程

[![Content Server 的工作流程。後台啟動 Content Server，Content Server 登記後頭盔啟動遊戲，接著接收開始與暫停、回報狀態，最後由後台結束。](../images/multivr/content-server-flow.svg)](../images/multivr/content-server-flow.svg)

1. **後台啟動 Content Server**：工作人員在操作頁面開啟遊戲，後台在場地電腦執行你的程式，並帶入[啟動參數](#啟動參數)。
2. **登記到後台**：Content Server 先開始接受玩家連線，再[連上後台](#連上後台)。
3. **頭盔啟動遊戲**：後台通知房間裡的頭盔，Lobby 約 3 秒後開啟 Content APK，並帶入 Content Server 的位址。
4. **頭盔連進來**：Content APK 讀取位址，[連到 Content Server](#頭盔連到-content-server)。
5. **回報狀態**：Content Server 從連上後台開始，每秒回報一次遊戲狀態。
6. **接收開始與暫停**：工作人員按下按鈕，後台把指令送給 Content Server。
7. **通知頭盔**：Content Server 透過你的多人連線，讓所有頭盔一起開始或暫停。
8. **結束**：工作人員關閉遊戲，後台通知頭盔關閉 App，同時直接結束 Content Server 的程式。

## 要接收的指令

每則訊息是一段 JSON 文字，用 `type` 判斷是哪一種。

| `type` | 什麼時候收到 | Content Server 要做的事 |
|---|---|---|
| `start_game` | 工作人員按下開始。緊急警報解除時，後台也會自動送出，恢復被警報暫停的遊戲 | 還沒開始就開始遊戲，暫停中就從暫停處繼續。通知所有頭盔，並改成回報 `GAME_PLAYING` |
| `pause_game` | 工作人員按下暫停。發出 `WARNING` 或 `CRITICAL` 緊急警報時，後台也會自動送出 | 暫停遊戲並通知所有頭盔，改成回報 `GAME_PAUSE` |
| `close_content_server` | 後台要求結束程式。目前的後台會直接結束程式，不會先送這個指令 | 結束程式 |

```json
{ "type": "start_game", "roomId": "room1" }
{ "type": "pause_game", "roomId": "room1" }
{ "type": "close_content_server" }
```

- **開始與暫停只會送給 Content Server，頭盔不會收到**，要由 Content Server 通知頭盔。
- 同一個指令可能重複收到，已經是那個狀態就不用再處理。
- 其他 `type`（例如 `welcome`、`system_event`、`emergency_clear`）只是通知，忽略即可。警報畫面由頭盔負責，見[緊急警報](events.md#緊急警報)。
- 程式隨時可能被後台結束，需要保存的資料請在遊戲進行中就保存。

## 要回報的狀態

連上後台後，每秒送一次目前的狀態：

```json
{ "type": "game_status", "status": "GAME_IDLE", "roomId": "room1" }
```

| `status` | 意思 | 操作頁面可以按的按鈕 |
|---|---|---|
| `GAME_IDLE` | 準備好了，等待開始 | 開始 |
| `GAME_PLAYING` | 遊戲進行中 | 暫停 |
| `GAME_PAUSE` | 暫停中 | 開始（繼續） |
| `GAME_END` | 這一場已經結束 | 都不能按。要再玩一場，改成回報 `GAME_IDLE` |

> **開始後沒有回報 `GAME_PLAYING`，工作人員就不能按暫停，發出緊急警報時後台也不會暫停這場遊戲。** 操作頁面的按鈕與警報的自動暫停，都是看這裡回報的狀態。

- `status` 要跟上表的文字完全相同，`roomId` 要用啟動參數帶入的值，否則後台會忽略。
- 一場遊戲結束時回報 `GAME_END` 就好，**不要自己結束程式**。Content Server 斷線時頭盔不會收到通知，會停在遊戲裡。
- 選用：載入時間較長時，可以送 `{ "type": "game_progress", "roomId": "room1", "progress": 40 }`（0～100），操作頁面會顯示百分比。

## 啟動參數

後台執行 Content Server 時，會在命令列帶入下列參數，格式是 `-名稱=值`。沒有列在這裡的參數，忽略即可。

| 參數 | 內容 | 用在哪裡 |
|---|---|---|
| `-port` | 這一場分配到的連接埠 | 用它接受玩家連線 |
| `-ip` | 場地電腦的區網 IP | 連上後台時原樣帶回 |
| `-wsserverip`、`-wsport` | 後台的位址與連接埠 | 連上後台 |
| `-roomId` | 房間代號 | 連上後台與回報狀態 |

> **連接埠不要寫死。** 每個房間各執行一個 Content Server，同一台電腦可能同時有好幾個，後台會分配不同的連接埠。程式要寫入的檔案也要用不同的檔名。

## 連上後台

把啟動參數填進下列網址，用 WebSocket 連線：

```
ws://<wsserverip>:<wsport>/?type=game_backend&clientId=<唯一代號>&roomId=<roomId>&ip=<ip>&port=<port>
```

| 要遵守的規則 | 沒做到會發生什麼事 |
|---|---|
| 可以接受玩家連線之後，才連上後台 | 頭盔太早啟動遊戲，連不到 Content Server |
| `clientId`、`roomId`、`ip`、`port` 都要有值 | 看起來有連上，但頭盔不會啟動遊戲，也收不到開始與暫停 |
| 每次連線都用新的 `clientId`，例如 GUID | 跟其他連線重複時收不到指令 |
| 整場遊戲維持同一條連線，換場景也不能斷 | 後台會把這場遊戲當成已經關閉 |
| 連不上或斷線時自動重連 | 後台無法再控制這場遊戲。用相同的 `roomId` 重新連上就會恢復 |

## 頭盔連到 Content Server

Lobby 啟動 Content APK 時，會用 Android Intent 的字串參數帶入下列資料：

| 名稱 | 內容 |
|---|---|
| `serverip` | Content Server 的位址與連接埠，例如 `192.168.1.10:7777` |
| `roomId` | 房間代號 |
| `mapName` | 操作頁面選擇的場地地圖 |
| `wsserverip`、`wsport` | 後台的位址與連接埠 |

SDK 不會處理這些資料，請在 Content APK 裡讀取 `serverip`，再用你的多人連線方案連過去：

```csharp
using UnityEngine;

// 放在 Content APK 的場景
public class ContentServerJoin : MonoBehaviour
{
    MultiVRGIS gis;

    void OnEnable()
    {
        gis = MultiVRGIS.Instance;
        if (gis != null) gis.OnWSConnected += Join;
    }

    void OnDisable()
    {
        if (gis != null) gis.OnWSConnected -= Join;
    }

    void Join()
    {
        gis.OnWSConnected -= Join;                   // 開場連線較慢時可能觸發兩次，只加入一次
        string serverip = LaunchValue("serverip");   // 例如 192.168.1.10:7777
        Debug.Log($"Content Server 位址：{serverip}");
        // 在這裡用你的多人連線方案連到 serverip，連上後呼叫：
        // gis.SetContentServerState("connected");
    }

    // 讀取 Lobby 帶入的資料。不是由 Lobby 啟動時會得到 null
    static string LaunchValue(string name)
    {
#if UNITY_ANDROID && !UNITY_EDITOR
        return UnityEngine.Android.AndroidApplication.currentActivity
            .Call<AndroidJavaObject>("getIntent").Call<string>("getStringExtra", name);
#else
        return null;
#endif
    }
}
```

App 一連上後台，操作頁面就會先顯示這台頭盔已連上遊戲，**不代表真的連到 Content Server**。請依實際狀況呼叫 `SetContentServerState`，工作人員才看得出哪一台有問題：

| 什麼時候 | 呼叫 | 操作頁面的燈號 |
|---|---|---|
| 開始連線 | `SetContentServerState("connecting")` | 黃色閃爍 |
| 連上 | `SetContentServerState("connected")` | 綠色 |
| 連不上 | `SetContentServerState("failed", "原因")` | 紅色，滑鼠移上去會顯示原因 |
| 連上後斷線 | `SetContentServerState("disconnected", "原因")` | 灰色，滑鼠移上去會顯示原因 |

這個方法要在 `OnWSConnected` 之後呼叫，太早呼叫會送不出去。

## 範例程式

下面的元件負責連上後台、接收指令與回報狀態，不需要安裝其他套件。遊戲訂閱 `StartGame` 與 `PauseGame`，結束一場時把 `Status` 改成 `GAME_END`。

```csharp
using System;
using System.IO;
using System.Linq;
using System.Net.WebSockets;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using UnityEngine;

// 放在 Content Server 的第一個場景
public class ContentServerLink : MonoBehaviour
{
    public event Action StartGame;   // 開始，或從暫停處繼續
    public event Action PauseGame;
    public string Status = "GAME_IDLE";

    [Serializable] class Message { public string type; }

    // 讀取啟動參數，例如 -port=7777 用 Arg("port") 讀取
    public static string Arg(string name) => Environment.GetCommandLineArgs()
        .FirstOrDefault(a => a.StartsWith($"-{name}="))?.Substring(name.Length + 2) ?? "";

    async void Start()
    {
        DontDestroyOnLoad(gameObject);          // 換場景時連線不能斷
        Application.runInBackground = true;
        Application.targetFrameRate = 60;       // 沒有畫面時不設上限，會佔滿一個 CPU 核心

        // 在這裡啟動你的多人連線，用 Arg("port") 開始接受玩家，完成後才往下連後台

        while (!destroyCancellationToken.IsCancellationRequested)
        {
            using (var socket = new ClientWebSocket())
            {
                try
                {
                    await socket.ConnectAsync(new Uri(
                        $"ws://{Arg("wsserverip")}:{Arg("wsport")}/?type=game_backend&clientId={Guid.NewGuid()}" +
                        $"&roomId={Uri.EscapeDataString(Arg("roomId"))}&ip={Arg("ip")}&port={Arg("port")}"), destroyCancellationToken);
                    Debug.Log("已連上後台");
                    await await Task.WhenAny(Receive(socket), Report(socket));
                }
                catch (Exception e) { Debug.LogWarning($"後台連線中斷：{e.Message}"); }
            }
            await Task.Delay(3000);             // 連不上或斷線時，3 秒後重試
        }
    }

    async Task Receive(ClientWebSocket socket)
    {
        var buffer = new byte[4096];
        while (true)
        {
            using var data = new MemoryStream();
            WebSocketReceiveResult part;
            do                                  // 一則訊息可能分成好幾段
            {
                part = await socket.ReceiveAsync(new ArraySegment<byte>(buffer), destroyCancellationToken);
                if (part.MessageType == WebSocketMessageType.Close) return;
                data.Write(buffer, 0, part.Count);
            } while (!part.EndOfMessage);

            switch (JsonUtility.FromJson<Message>(Encoding.UTF8.GetString(data.ToArray())).type)
            {
                case "start_game": Status = "GAME_PLAYING"; StartGame?.Invoke(); break;
                case "pause_game": Status = "GAME_PAUSE"; PauseGame?.Invoke(); break;
                case "close_content_server": Application.Quit(); break;
            }
        }
    }

    async Task Report(ClientWebSocket socket)
    {
        while (true)
        {
            string json = $"{{\"type\":\"game_status\",\"status\":\"{Status}\",\"roomId\":\"{Arg("roomId")}\"}}";
            await socket.SendAsync(new ArraySegment<byte>(Encoding.UTF8.GetBytes(json)),
                WebSocketMessageType.Text, true, destroyCancellationToken);
            await Task.Delay(1000, destroyCancellationToken);
        }
    }
}
```

## 打包與交付

1. **打包**：在 Build Profiles 選 **Windows Server**，打包成 64 位元的 Windows 程式。
2. **自我檢查**：照[下一節](#沒有後台時先自我檢查)確認每個指令都有反應。
3. **交付**：把整個輸出資料夾交給系統方，並告知執行檔名稱。之後由後台啟動，不需要自己開啟。
4. **場地驗收**：跟頭盔的 APK 一起照[場地驗收](delivery.md#場地驗收)走一次。

- Content Server 和 Content APK 可以用同一個 Unity 專案，但 `MultiVRGIS` 與 `manager.prefab` 只能放在頭盔的場景。它們一律以頭盔的身分連線，不能當作 Content Server 的連線。
- 場地電腦的防火牆要允許頭盔連到 Content Server 的連接埠。

## 沒有後台時先自我檢查

用 [Node.js](https://nodejs.org) 的 `wscat` 代替後台，在自己的電腦上就能測試：

1. 開啟命令列視窗，執行 `npx wscat --listen 5000`。第一次執行會詢問是否安裝，輸入 `y`。看到 `Listening on port 5000` 就是準備好了。
2. 開啟另一個命令列視窗，啟動 Content Server（執行檔名稱換成自己的）：

   ```
   MyServer.exe -port=7777 -ip=127.0.0.1 -wsserverip=127.0.0.1 -wsport=5000 -roomId=room1
   ```

3. 在第一個視窗依序貼上下列內容，確認結果：

| 操作 | 成功時看得到什麼 |
|---|---|
| 啟動 Content Server | 顯示 `Client connected`，之後每秒收到一次 `GAME_IDLE` |
| 貼上 `{"type":"start_game","roomId":"room1"}` | 遊戲開始，收到的狀態變成 `GAME_PLAYING` |
| 貼上 `{"type":"pause_game","roomId":"room1"}` | 遊戲暫停，收到的狀態變成 `GAME_PAUSE` |
| 再貼一次 `start_game` 那一行 | 遊戲從暫停處繼續，收到的狀態變回 `GAME_PLAYING` |
| 按 Ctrl+C 關掉 `wscat`，再執行一次步驟 1 | 幾秒內重新顯示 `Client connected` |

[← 返回文件首頁](../../README.md#目錄)
