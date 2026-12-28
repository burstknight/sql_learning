# sql learning

自學 SQL 的教材與練習專案：為了新工作（C# 開發＋SQL Server 2014）而建。
目標是用 10 天（2 週）零基礎課程，建立可自學的 SQL 基礎，能在 SQL Server 2014 環境下完成查詢、JOIN、安全的資料異動，並看懂後續進階主題的入門地圖。

## 快速開始

```bat
:: 0. 環境安裝與連線問題：見 curriculum\common\SETUP.md
::    （公司 SQL Server 2014 Express 連線為主線；Docker 練習庫僅 x86_64 機器可用）

:: 1. 在公司機上連 SQL Server 2014 Express，載入範例資料庫 learning_db（6 張表）
cd curriculum\common
sqlcmd -S localhost\SQLEXPRESS -E -i seed.sql

:: 2. 從 10 天零基礎版 Day 01 開始
cd ..\10day\day01
```

sqlcmd 公司 SQL Server 通常已附帶；安裝與驗證方式見 curriculum/common/SETUP.md。

## 教材檢查（離線）

不用連資料庫也能確認教材寫的 T-SQL 是 SQL Server 2014 能跑的（需要 .NET 8 以上 SDK）：

```bash
tools/check.sh                                # 檢查 curriculum 下所有 .sql（含 10day 與 archive_5day）
tools/check.sh curriculum/10day/day01         # 只檢查 10 天版某一天
tools/check.sh curriculum/archive_5day/day01_select  # 只檢查 5 天版某一天（封存對照）
tools/check.sh 某個檔案.sql --verbose          # 順便列出每個檔案幾個批次
tools/test.sh                                 # 檢查工具自己的測試（乾淨／違規各一份樣本）
```

三層檢查，全部離線：

1. **語法**：微軟官方 ScriptDom 的 `TSql120Parser`（SQL Server 2014 文法），`DROP ... IF EXISTS`、`FOR JSON` 等 2016+ 語法會直接語法錯誤
2. **參考**：DacFx 以 `SqlServerVersion.Sql120` 建立模型（schema 取自 `curriculum/common/seed.sql`），抓不存在的資料表／欄位
3. **版本**：`tools/sqlcheck/compat2014.txt` 黑名單，補解析器放行的 2016+ 函式（例如 `STRING_AGG`、`TRIM`）

有錯誤時離開碼為 1，可直接接進 git hook 或編輯器。

## 課程內容

現行為 **10 天零基礎版**（`curriculum/10day/`，Day 01-10 已全部完成）。原 5 天密集版已集中封存於 `curriculum/archive_5day/` 供對照（說明見 [`curriculum/archive_5day/README.md`](curriculum/archive_5day/README.md)）。

| 天數 | 主題 |
|------|------|
| [Day 01](curriculum/10day/day01/lesson.md) | 資料庫與第一個查詢 ✅ |
| [Day 02](curriculum/10day/day02/lesson.md) | SELECT 基礎與排序 ✅ |
| [Day 03](curriculum/10day/day03/lesson.md) | WHERE 條件篩選 ✅ |
| [Day 04](curriculum/10day/day04/lesson.md) | NULL 與文字比對 ✅ |
| [Day 05](curriculum/10day/day05/lesson.md) | 查詢順序、分頁與 T-SQL 差異 ✅ |
| [Day 06](curriculum/10day/day06/lesson.md) | 彙總資料（聚合、GROUP BY、HAVING）✅ |
| [Day 07](curriculum/10day/day07/lesson.md) | JOIN 合併多張表 ✅ |
| [Day 08](curriculum/10day/day08/lesson.md) | 子查詢與 CTE 入門 ✅ |
| [Day 09](curriculum/10day/day09/lesson.md) | 安全地修改資料與交易觀念 ✅ |
| [Day 10](curriculum/10day/day10/lesson.md) | 進階入門地圖（選讀）✅ |

每天的資料夾包含：`lesson.md`（觀念）、`exercises.sql`（練習）、`answers.sql`（答案與解說）。
完整路線與資料夾結構見 [`curriculum/README.md`](curriculum/README.md)，進度見 [`TODO.md`](TODO.md)。

## 工具

- **sqlcmd**：終端機互動式 SQL shell（類似 sqlite3），Day 1 有完整教學
- **Neovim**：vim-dadbod、vim-dadbod-ui、nvim-treesitter 作為日常查詢加速器
- **C#**：Day 10 入門地圖介紹參數化查詢（純片段，不建專案）；5 天封存版 Day 5 有 Microsoft.Data.SqlClient、Dapper、EF Core 完整說明
- **tools/check.sh**：離線 T-SQL 2014 語法檢查（.NET 8+，不需資料庫）

## 環境

**以公司環境為主練習場**；本機 Docker 為備用，且僅 x86_64 機器可直接使用
（ARM64 如樹莓派 5 預設是 16KB 頁核心，SQL Server 容器會崩潰；換 4KB 頁核心的做法
見 [`curriculum/common/SETUP.md`](curriculum/common/SETUP.md) 第 4 章，尚未驗證）。

| | 練習環境（備用） | 公司環境（主線） |
|---|---|---|
| 位置 | 本機 Docker（`localhost,1433`，需 x86_64） | `localhost\SQLEXPRESS`（SQL Server 2014 Express） |
| 驗證 | SQL 驗證（sa） | 混合模式 |

教材語法以 **SQL Server 2014** 為準；練習環境引擎較新，遇到 ⚠️ 標示代表該語法 2014 沒有。

## 授權

MIT，見 [LICENSE](LICENSE)。

