# 效能與 Meta XR

[← 返回文件首頁](../../README.md#目錄)

## 效能設定

| 元件 | 欄位 | 預設 | 說明 |
|------|------|------|------|
| NativeBridge | `Detect Hz After Lock` | 5 | 首次定位後每秒最多偵測幾次，0 是不限制。調低可以減少運算，但走動時的校正會變慢 |
| MultiVRComponent | `Send Interval` | 0.05 | 上傳位置的間隔（秒），0.05 等於每秒 20 次 |
| MultiVRGIS | `Remote Smooth` | 10 | 其他玩家移動的平滑程度，越大跟得越緊 |
| MultiVRGIS | `Remote Snap Dist` | 2 | 與目標位置相差超過幾公尺時直接移動，不做平滑 |

首次定位完成前一律全速偵測，不受 `Detect Hz After Lock` 影響。

---

## Meta XR 功能

### 靠牆自動透視

玩家距離牆、柱或場地邊界 0.4 公尺時開始顯示現實環境，0.1 公尺內完全透視。

| 想做的事 | 做法 |
|------|------|
| 調整距離 | `MultiVRGIS` 的 `Danger Margin` 與 `Danger Full Margin` |
| 關閉自動透視 | 呼叫 `MultiVRComponent` 的 `SetAutoZonePassthrough(false)` |
| 設定固定透明度 | 呼叫 `SetMetaPassthroughOpacity(opacity)` |

使用 URP 時必須[關閉 HDR](installation.md#安裝步驟)，否則透視區域會變成黑色。

### 手勢追蹤

SDK 的定位與連線不需要手勢追蹤，一鍵設定也不會開啟。內容要使用時，要改兩個地方：

1. 在 `Assets/Oculus/OculusProjectConfig.asset` 的 **Hand Tracking Support** 選擇 **Controllers And Hands**（手把和手勢都能用）或 **Hands Only**（只用手勢）。
2. 在 `Assets/Plugins/Android/AndroidManifest.xml` 的 `</manifest>` 之前加入下面兩行，已有的不要重複。只用手勢時，`android:required` 改成 `"true"`。

```xml
<uses-permission android:name="com.oculus.permission.HAND_TRACKING" />
<uses-feature android:name="oculus.software.handtracking" android:required="false" />
```

[← 返回文件首頁](../../README.md#目錄)
