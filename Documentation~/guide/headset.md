# 頭盔端整合

[← 返回文件首頁](../../README.md#目錄)

## 快速開始

先用單台 Quest 驗證定位，再加入多人功能。第一次使用時，建議先跑通[範例場景](example.md#使用範例場景)，之後遇到問題比較容易判斷是 SDK 還是場景設定造成的。

[![單台頭盔首次定位。先在 Unity 編輯器設定場景、欄位與事件，再打包到頭盔驗證。](../images/multivr/headset-startup.svg)](../images/multivr/headset-startup.svg)

### 1. 擺放場景物件

照範例場景的結構擺放，不要改變父子關係：

[![場景物件結構。MultiVRComponent 空物件底下放 Camera Rig，manager.prefab 與虛擬場景放在旁邊。](../images/multivr/scene-structure.svg)](../images/multivr/scene-structure.svg)

1. 建立空物件 `MultiVRComponent`，位置設為 0, 0, 0。
2. 把 Meta 的 `[BuildingBlock] Camera Rig` 放在它底下，掛上 `MultiVRGIS` 與 `MultiVRComponent` 元件。
3. 把 `MultiVRComponent` 元件的 `VR Camera` 欄位指定為 Camera Rig 底下的 `CenterEyeAnchor`。
4. 從 `Packages/MultiVR/Runtime/` 把 `manager.prefab` 拖進場景。
5. 加入 Meta 的 `[BuildingBlock] Passthrough`，並在 Camera Rig 的 `OVRManager` 啟用 **Insight Passthrough**。沒有這一步，靠近邊界時不會顯示現實環境。

定位時移動的是玩家的 Camera Rig，**虛擬場景本身不會動**。請以場地地圖的座標原點擺放虛擬物件，就會跟實體空間對齊。

### 2. 填寫連線欄位

| 元件 | 欄位 | 說明 |
|---|---|---|
| MultiVRGIS | `Wb_i P`、`Wb_port` | 後台的 WebSocket 位址與連接埠，預設 5000 |
| MultiVRGIS | `Udp_ip`、`Udp_port` | 後台的 UDP 位址與連接埠，預設 7000。`Udp_ip` 必須是 IP 位址，不能填主機名稱 |
| MultiVRGIS | `Map Name` | 場地地圖名稱，要跟後台一致 |
| MultiVRGIS | `User Prefab` | 其他玩家顯示用的角色 |
| NativeBridge | `Marker Size` | 標記邊長（公尺），預設 0.4。地圖有記錄邊長時以地圖為準 |
| NativeBridge | `Max Detect Distance` | 最大偵測距離（公尺），預設 4 |

其他參數都已依現場調校，**建議維持預設值**。

> SDK 使用元件欄位的值連線，不會自動讀取啟動 APK 時帶入的參數。換場地或地圖時，請更新欄位後重新打包。

### 3. 訂閱事件

新增一個腳本，掛在場景中的任一物件上：

```csharp
using UnityEngine;

public class MultiVREvents : MonoBehaviour
{
    MultiVRGIS gis;

    void OnEnable()
    {
        gis = MultiVRGIS.Instance;
        if (gis == null) return;
        gis.OnSystemReady += HandleReady;
        gis.OnWSConnectClose += HandleDisconnected;
        gis.OnCameraBlock += HandleCameraBlocked;
    }

    void OnDisable()
    {
        if (gis == null) return;
        gis.OnSystemReady -= HandleReady;
        gis.OnWSConnectClose -= HandleDisconnected;
        gis.OnCameraBlock -= HandleCameraBlocked;
    }

    void HandleReady() => Debug.Log("首次定位完成，可以開始體驗");
    void HandleDisconnected() => Debug.Log("與後台的連線已關閉");
    void HandleCameraBlocked() => Debug.Log("請不要遮住頭盔前方");
}
```

`OnDisable` 要取消訂閱同一個方法，所以不要用 lambda 訂閱。全部事件見[事件](events.md)。

**不需要呼叫 `StartSystem`。** `MultiVRGIS` 取得權限後會自動連線，重複呼叫會建立多餘的連線。

### 4. 在頭盔上啟動與驗證

1. 照[打包步驟](delivery.md#android-打包)把 APK 裝到頭盔。
2. 第一次啟動時，每個權限視窗都按「允許」。**相機視窗裡的「頭戴式裝置相機」預設沒有勾選，要先勾選**，否則無法定位，見[第一次啟動的權限視窗](delivery.md#第一次啟動的權限視窗)。
3. 看向牆上的 ArUco 標記，**站定約 1 秒**。虛擬場景對齊場地，並觸發 `OnSystemReady`，就代表成功。

授權後 SDK 會先等待約 5 秒才開始連線，剛啟動時沒有反應是正常的。

> **定位只能在頭盔上測試。** 編輯器沒有頭盔相機，不會觸發 `OnSystemReady`。

[← 返回文件首頁](../../README.md#目錄)
