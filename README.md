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

:: 2. 從 Day 1 開始
cd ..\day01_select
```

sqlcmd 公司 SQL Server 通常已附帶；安裝與驗證方式見 `curriculum/common/SETUP.md`。

## 教材檢查（離線）

不用連資料庫也能確認教材寫的 T-SQL 是 SQL Server 2014 能跑的（需要 .NET 8 以上 SDK）：

```bash
tools/check.sh                                # 檢查 curriculum 下所有 .sql
tools/check.sh curriculum/day01_select        # 只檢查某一天
tools/check.sh 某個檔案.sql --verbose          # 順便列出每個檔案幾個批次
tools/test.sh                                 # 檢查工具自己的測試（乾淨／違規各一份樣本）
```

三層檢查，全部離線：

1. **語法**：微軟官方 ScriptDom 的 `TSql120Parser`（SQL Server 2014 文法），`DROP ... IF EXISTS`、`FOR JSON` 等 2016+ 語法會直接語法錯誤
2. **參考**：DacFx 以 `SqlServerVersion.Sql120` 建立模型（schema 取自 `curriculum/common/seed.sql`），抓不存在的資料表／欄位
3. **版本**：`tools/sqlcheck/compat2014.txt` 黑名單，補解析器放行的 2016+ 函式（例如 `STRING_AGG`、`TRIM`）

有錯誤時離開碼為 1，可直接接進 git hook 或編輯器。

## 課程內容

目前為 5 天版既有教材（已完成）；10 天零基礎改版規劃已確認，見 [`curriculum/README.md`](curriculum/README.md)。

| 天數 | 主題 |
|------|------|
| [Day 1](curriculum/day01_select/lesson.md) | 連線與 sqlcmd、SQLite→T-SQL 遷移、SELECT、WHERE ✅ |
| [Day 2](curriculum/day02_aggregate_join/lesson.md) | 聚合、GROUP BY/HAVING、JOIN ✅ |
| [Day 3](curriculum/day03_subquery_dml/lesson.md) | 子查詢、CTE、INSERT/UPDATE/DELETE 安全實務 ✅ |
| [Day 4](curriculum/day04_transaction_perf/lesson.md) | 交易與隔離級別、索引與執行計畫、T-SQL 程式 ✅ |
| [Day 5](curriculum/day05_window_csharp/lesson.md) | 視窗函數、實務食譜、C# 串接（SqlClient/Dapper/EF Core） ✅ |

每天的資料夾包含：`lesson.md`（觀念）、`exercises.sql`（練習）、`answers.sql`（答案與解說）。
完整架構與 10 天改版規劃見 [`curriculum/README.md`](curriculum/README.md)，進度見 [`TODO.md`](TODO.md)。

## 工具

- **sqlcmd**：終端機互動式 SQL shell（類似 sqlite3），Day 1 有完整教學
- **Neovim**：vim-dadbod、vim-dadbod-ui、nvim-treesitter 作為日常查詢加速器
- **C#**：Day 5 介紹 Microsoft.Data.SqlClient、Dapper、Entity Framework Core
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
