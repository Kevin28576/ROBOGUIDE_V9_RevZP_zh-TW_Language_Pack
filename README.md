# ROBOGUIDE V9 Rev.ZP 繁體中文語言包

FANUC ROBOGUIDE 原廠只提供英文、日文、簡體中文介面（德文僅少量翻譯）。在繁體中文（台灣）的 Windows 上，ROBOGUIDE 會自動顯示簡體中文，而且無法在程式裡切換語言。

這個專案提供一個**語言切換工具**，可以隨時把 ROBOGUIDE 的介面切換為：

| 選項 | 說明 |
|---|---|
| 繁體中文（台灣用語） | 由原廠簡體中文轉換為繁體，並改用台灣慣用詞 |
| 簡體中文（原廠） | 恢復原廠預設 |
| English | 使用原廠內建的英文 |
| 日本語 | 使用原廠內建的日文 |

> 本專案**不包含**任何 ROBOGUIDE 程式或 FANUC 的檔案。語言檔是在你自己的電腦上，從你已安裝的 ROBOGUIDE 產生的。

## 測試環境

| 項目 | 版本 |
|---|---|
| ROBOGUIDE | V9 Rev.ZP（Build 9.40396.00.04） |
| 作業系統 | Windows 11（繁體中文） |
| 執行環境 | .NET Framework 4.x（Windows 內建） |

其他版本的 ROBOGUIDE 理論上也能用，但沒有測試過。

## 使用方式

1. 先安裝好 ROBOGUIDE，並**關閉** ROBOGUIDE。
2. 下載本專案（右上角 **Code → Download ZIP**），解壓縮。
3. 執行 `Select_Language.bat`，Windows 詢問系統管理員權限時按「是」。
4. 輸入數字選擇語言：

   ```
   目前介面語言：簡體中文（原廠）

   請選擇 ROBOGUIDE 的介面語言：
     [1] 繁體中文（台灣用語）
     [2] 簡體中文（原廠）
     [3] English
     [4] 日本語
     [Enter] 不變更
   ```

5. 重新開啟 ROBOGUIDE。

之後想換語言，再執行一次 `Select_Language.bat` 即可。也可以直接指定語言：

```powershell
powershell -ExecutionPolicy Bypass -File .\Select-Language.ps1 -Lang en   # zh-TW / zh-CN / en / ja
```

## 運作原理

- ROBOGUIDE 的介面是 .NET 程式，各語言放在 `bin\zh`、`bin\ja` 等衛星資源組件（`*.resources.dll`）裡，英文則內建在主程式中。
- .NET 在繁體中文 Windows 上會依序尋找 `zh-TW` → `zh-CHT` → `zh-Hant` → `zh`。
- 工具會產生一組 `zh-TW` 資源組件放到 `bin\zh-TW`，內容依選擇的語言而定：
  - 繁體中文：讀取 `bin\zh`，用 Windows 內建的 `LCMapStringEx` 轉成繁體字，再套用台灣用語對照表。
  - English：從主程式取出原廠英文資源。
  - 日本語：使用 `bin\ja` 的原廠日文資源。
- 選擇「簡體中文（原廠）」會刪除 `bin\zh-TW`，恢復原廠狀態。
- 原廠的任何檔案都不會被修改。

## 台灣用語對照（節錄）

| 原文 | 轉換後 | | 原文 | 轉換後 |
|---|---|---|---|---|
| 程序 | 程式 | | 傳送帶 | 輸送帶 |
| 文件 | 檔案 | | 托板／托盤 | 棧板 |
| 默認 | 預設 | | 電機 | 馬達 |
| 設置 | 設定 | | 報警 | 警報 |
| 內存 | 記憶體 | | 寄存器 | 暫存器 |
| 列表 | 清單 | | 傳感器 | 感測器 |
| 獲取 | 取得 | | 許可證 | 授權 |
| 模板 | 範本 | | 工裝 | 治具 |
| 自定義 | 自訂 | | 標定 | 校正 |
| 應用（按鈕） | 套用 | | 特征 | 特徵 |

完整對照表在 [`src/Hant.cs`](src/Hant.cs) 的 `Terms`。「示教」、「姿態」、「伺服」、「工件」等 FANUC 專有名詞保留原樣。

## 限制

- 只適用於繁體中文（台灣）的 Windows。
- 繁體中文是依規則自動轉換，不是逐句人工翻譯，部分句子的語法仍偏向簡體中文用法。
- 只切換 .NET 介面。說明檔（Help）與部分舊元件仍為原廠語言。
- 重新安裝或更新 ROBOGUIDE 後，需要再執行一次。

## 授權

本專案的程式碼與腳本以 [MIT License](LICENSE) 授權。此授權只涵蓋本專案自己的程式碼，不包含 ROBOGUIDE 或任何 FANUC 的檔案。

## 聲明

本專案為非官方工具，與 FANUC 無關。FANUC 與 ROBOGUIDE 為 FANUC CORPORATION 的商標。請依 ROBOGUIDE 的授權條款使用。
