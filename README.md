# ROBOGUIDE V9 Rev.ZP 繁體中文語言包

FANUC ROBOGUIDE 原廠只提供英文、日文、德文和簡體中文介面。在繁體中文（台灣）的 Windows 上，ROBOGUIDE 會改用簡體中文顯示。

這個專案提供一個轉換工具：讀取你電腦上**已安裝的** ROBOGUIDE 簡體中文資源檔，轉換成繁體中文，並改用台灣慣用詞，再安裝成獨立的 `zh-TW` 語言檔。

> 本專案**不包含**任何 ROBOGUIDE 程式或 FANUC 的檔案。語言檔是在你自己的電腦上，從你已安裝的 ROBOGUIDE 產生的。

## 測試環境

| 項目 | 版本 |
|---|---|
| ROBOGUIDE | V9 Rev.ZP（Build 9.40396.00.04） |
| 作業系統 | Windows 11 |
| 執行環境 | .NET Framework 4.x（Windows 內建） |

其他版本的 ROBOGUIDE 理論上也能用，但沒有測試過。

## 使用方式

1. 先安裝好 ROBOGUIDE。
2. 下載本專案（右上角 **Code → Download ZIP**），解壓縮。
3. 執行 `Build_and_Install.bat`，Windows 詢問系統管理員權限時按「是」。
4. 重新開啟 ROBOGUIDE。

只想產生語言檔、不安裝：

```powershell
powershell -ExecutionPolicy Bypass -File .\Build-LanguagePack.ps1
```

產生的檔案會放在 `build\zh-TW`。

## 移除

執行 `Uninstall_zh-TW.bat`，介面就會恢復成簡體中文。

## 運作原理

- ROBOGUIDE 的介面是 .NET 程式，簡體中文放在 `bin\zh` 的衛星資源組件（`*.resources.dll`）裡。
- .NET 在 zh-TW 系統上會依序尋找 `zh-TW` → `zh-CHT` → `zh-Hant` → `zh`。
- 本工具讀取 `bin\zh` 的資源，用 Windows 內建的 `LCMapStringEx` 轉成繁體字，再套用台灣用語對照表，輸出到 `bin\zh-TW`。
- 原廠的 `bin\zh` 完全不會被修改。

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
| 應用（按鈕） | 套用 | | 宏 | 巨集 |

完整對照表在 [`src/Hant.cs`](src/Hant.cs) 的 `Terms`。「示教」、「姿態」、「伺服」、「工件」等 FANUC 專有名詞保留原樣。

## 限制

- 這是依規則自動轉換，不是逐句人工翻譯，部分句子的語法仍偏向簡體中文用法。
- 只轉換 .NET 介面。說明檔（Help）與部分舊元件仍為原廠語言。
- 重新安裝或更新 ROBOGUIDE 後，需要再執行一次。

## 授權

本專案的程式碼與腳本以 [MIT License](LICENSE) 授權。此授權只涵蓋本專案自己的程式碼，不包含 ROBOGUIDE 或任何 FANUC 的檔案。

## 聲明

本專案為非官方工具，與 FANUC 無關。FANUC 與 ROBOGUIDE 為 FANUC CORPORATION 的商標。請依 ROBOGUIDE 的授權條款使用。
