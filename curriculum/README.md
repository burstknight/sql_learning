# SQL 自學教材：10 天零基礎版（2 週）

目標：讓 SQL 零基礎的學習者，用兩週時間建立可自學的 SQL 基礎，能在 SQL Server 2014 環境下完成查詢、JOIN、安全的資料異動，並看懂後續進階主題的入門地圖。

- 目標資料庫：**SQL Server（T-SQL）**，公司環境為 SQL Server 2014 Express（`localhost\SQLEXPRESS`）
- 適合對象：SQL 零基礎（可有 C# 背景，但課程前段不預設 SQL 經驗）
- 節奏：每課約 1.5～2.5 小時（可自行拉長），共 10 天 / 2 週
- 路線：**A（基礎優先）** — 以查詢＋JOIN＋安全 DML＋交易觀念為主；視窗函數/效能/C# 串接做入門地圖

## 每日路線圖

> 10 天零基礎版已全部建立（`10day/day01/`～`10day/day10/`）；
> 既有 5 天版教材已集中封存在 `archive_5day/`（`day01_select/`～`day05_window_csharp/`）供對照。
> 進度見根目錄 `../TODO.md`。

| 天數 | 規劃資料夾 | 主題 | 重點 | 來源/備註 |
|------|------------|------|------|-----------|
| Day 01 | `10day/day01/` | 資料庫與第一個查詢 | 資料庫/資料表/列/欄/主鍵概念、連線、載入 `seed.sql`、sqlcmd `1>`/`2>`/`GO`、第一個 `SELECT` | 由 Day 1 §1 拆出＋零基礎概念 |
| Day 02 | `10day/day02/` | SELECT 基礎與排序 | 選欄位、`*` 的風險、別名、運算式、註解、`ORDER BY`、`TOP N` | 由 Day 1 §3.1/3.4/3.5/TOP 拆出 |
| Day 03 | `10day/day03/` | WHERE 條件篩選 | 比較運算子、`AND/OR/NOT` 與括號、`IN`、`BETWEEN`、日期範圍左閉右開 | 由 Day 1 §4.1-4.4 拆出 |
| Day 04 | `10day/day04/` | NULL 與文字比對 | `IS NULL` 三值邏輯、`COALESCE`、字串 `+` 與 NULL 陷阱、`LIKE`（`%`/`_`）、`N'...'`、`DISTINCT` | 由 Day 1 §3.2/4.5/4.6 補強 |
| Day 05 | `10day/day05/` | 查詢順序、分頁與 T-SQL 差異 | `SELECT` 邏輯順序、`OFFSET/FETCH` 逐段拆解與分頁、SQLite→T-SQL 對照、Week 1 複習 | 由 Day 1 §2/§3.3 補強（含 OFFSET/FETCH 詳解） |
| Day 06 | `10day/day06/` | 彙總資料 | `COUNT/SUM/AVG/MIN/MAX`、`COUNT(*)` vs `COUNT(欄)`、`GROUP BY`、`HAVING`、`WHERE` vs `HAVING`、補完邏輯順序 | 接續第一週單表查詢，Week 2 起點 |
| Day 07 | `10day/day07/` | JOIN 合併多張表 | 外鍵、`INNER JOIN`、`LEFT JOIN`、找沒有對應資料、`ON` vs `WHERE`、三表串接與歷史成交價 | 補足 Day 01 未講的外鍵，串起 6 張練習表 |
| Day 08 | `10day/day08/` | 子查詢與 CTE 入門 | 純量子查詢、`IN`/`NOT IN` 的 NULL 地雷、`NOT EXISTS`、`FROM` 衍生資料表、單一 CTE | 以 Day 04 NULL 與 Day 07 JOIN 為基礎 |
| Day 09 | `10day/day09/` | 安全地修改資料與交易觀念 | `INSERT/UPDATE/DELETE`、先 `SELECT` 再改、`@@ROWCOUNT`、`SCOPE_IDENTITY()`、`BEGIN TRAN`/`ROLLBACK`/`COMMIT` | A 路線：只學保命三步驟，不含 `TRY...CATCH`／隔離級別 |
| Day 10 | `10day/day10/` | 進階入門地圖（選讀） | `ROW_NUMBER` 入門、索引與 SARGable 直覺、`DECLARE`/`TRY...CATCH` 概念、C# 參數化查詢、Week 2 總複習 | 兌現 Day 02 C# 別名與 Day 04 索引的預告；純片段不建專案 |

## 資料夾結構

```
curriculum/
├── README.md          ← 本檔案
├── common/            ← 共用：兩版教材都用同一套環境與種子資料
│   ├── SETUP.md            ← 安裝與連線手冊（公司環境主線、Docker、疑難排解）
│   ├── docker-compose.yml  ← 練習用資料庫（需 x86_64 或 4KB 頁核心，見 SETUP.md 第 4 章）
│   └── seed.sql            ← 範例資料庫（模擬公司訂單系統，全課程共用）
├── 10day/             ← 現行 10 天零基礎版（Day 01-10 已完成）
│   └── day01/ ... day10/   ← 每天同樣維持 lesson.md / exercises.sql / answers.sql
└── archive_5day/      ← 原 5 天密集版（已完成，保留對照；見 archive_5day/README.md）
	├── day01_select/
	│   ├── lesson.md      ← 觀念講解
	│   ├── exercises.sql  ← 練習題（含提示）
	│   └── answers.sql    ← 參考答案＋解說
	├── day02_aggregate_join/   ← 結構同上
	├── day03_subquery_dml/     ← 結構同上
	├── day04_transaction_perf/ ← 結構同上
	└── day05_window_csharp/    ← 結構同上
```

## 使用方式

1. 環境還沒就緒或連不上時，先看 [`common/SETUP.md`](common/SETUP.md)
2. 每天先讀 `lesson.md`，邊讀邊在 sqlcmd 裡試範例（也可用 DbGate 之類 GUI 輔助看表結構與結果，但仍要自己寫 SQL）
3. 做 `exercises.sql`（每題有提示，先自己寫再看 `answers.sql`）
4. 練習檔可直接在 sqlcmd 互動模式貼上執行，或用 `sqlcmd -i exercises.sql` 整份跑
5. 寫完可用 `tools/check.sh`（在專案根目錄執行）離線檢查語法是否符合 SQL Server 2014，
	 不需要連線；規則與限制見根目錄 `README.md` 的「教材檢查（離線）」章節

## 零基礎改版原則

- 每個範例固定格式：**這句在做什麼 → SQL → 逐段拆解 → 結果/為什麼 → 常見錯誤**（短例用註解，易混淆點用小段落＋表格）。
- 第一次出現的名詞就地解釋（資料表、列、欄、主鍵、外鍵、NULL、條件、排序…），不預設 SQL 經驗。
- 每天開頭有「今天學完你會什麼」，結尾有「自我檢查清單」與常見卡關。
- 練習題分基礎/挑戰，提示更具體；答案補上新手容易誤解的點。
- SQL 仍以 **SQL Server 2014** 相容為準；⚠️ 標示代表 2014 不可用的語法。

## 練習環境 vs 公司環境

**本課程以公司環境為主練習場**（最接近工作現場）；本機 Docker 為備用，
需要 x86_64 機器（ARM64 如樹莓派 5 預設是 16KB 頁核心，容器會崩潰；
換 4KB 頁核心的做法見 SETUP.md 第 4 章，尚未驗證）。

| | 練習環境（本機備用） | 公司環境（主線） |
|---|---|---|
| 伺服器 | Docker 容器（SQL Server 2022），`localhost,1433` | `localhost\SQLEXPRESS`（命名實例） |
| 驗證 | SQL 驗證（sa） | 混合模式（Windows 驗證＋SQL 驗證） |
| 版本 | 現代引擎（相容層級可調） | SQL Server 2014 |

**重要**：教材以 SQL Server 2014 為目標。練習環境引擎較新，遇到標示 ⚠️ 的語法
代表 2014 沒有，練習時可試、但公司環境不能用。

## 工具

- **sqlcmd**（主力）：終端機互動式 SQL shell，類似 sqlite3，Day 1 教學
- **Neovim 插件**（日常加速）：vim-dadbod、vim-dadbod-ui、nvim-treesitter
- **C# 串接**（Day 5）：Microsoft.Data.SqlClient、Dapper、Entity Framework Core
