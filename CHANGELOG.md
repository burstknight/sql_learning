# Change Log


## [Unreleased]
### [Added]
- `curriculum/10day/day10/exercises.sql`、`answers.sql`：Day 10 練習與參考答案（共 6 題，含 ROW_NUMBER 分組編號、每組最新一筆、變數條件、第二週總複習、TRY...CATCH 結構與金額排名挑戰題），全部只讀 2014 年訂單；`-- 預期：` 已於本機 SQL Server 2014 Express 實跑核對。
- `curriculum/10day/day10/lesson.md`：新增 10 天零基礎版 Day 10「進階入門地圖（選讀）」——`ROW_NUMBER()` 與每組前 N 筆入門、索引與 SARGable 直覺（兌現 Day 04 預告）、`DECLARE` 與 `TRY...CATCH` 概念、C# 參數化查詢與照別名讀欄位（兌現 Day 02 預告，純片段不建專案）、Week 2 總複習與後續學習地圖。
- `curriculum/10day/day09/exercises.sql`、`answers.sql`：Day 09 練習與參考答案（共 7 題，含 INSERT/UPDATE/DELETE、UPDATE + JOIN、SCOPE_IDENTITY()、交易回滾觀察與三表新增挑戰題），全部包在交易中並回滾；`-- 預期：` 已於本機 SQL Server 2014 Express 實跑核對，並以 `COUNT(*)` 與 `CHECKSUM_AGG` 確認資料未變。
- `curriculum/10day/day09/lesson.md`：新增 10 天零基礎版 Day 09「安全地修改資料與交易觀念」課程——`INSERT`/`UPDATE`/`DELETE`、先 `SELECT` 再改與 `@@ROWCOUNT` 核對、`SCOPE_IDENTITY()`、`UPDATE + JOIN`，以及 `BEGIN TRANSACTION`/`ROLLBACK`/`COMMIT` 保命三步驟（不含 `TRY...CATCH` 與隔離級別）。
- `curriculum/10day/day08/exercises.sql`、`answers.sql`：Day 08 練習與參考答案（共 7 題，含純量子查詢、IN 子查詢、NOT EXISTS、衍生資料表、CTE 改寫與 CTE 訂單金額挑戰題），`-- 預期：` 已於本機 SQL Server 2014 Express 實跑核對。
- `curriculum/10day/day08/lesson.md`：新增 10 天零基礎版 Day 08「子查詢與 CTE 入門」課程——純量子查詢、`IN` 子查詢、`NOT IN` 遇 NULL 地雷與 `NOT EXISTS` 解法、`FROM` 衍生資料表、單一 CTE，以及子查詢/JOIN/CTE 的選用對照。
- `curriculum/10day/day07/exercises.sql`、`answers.sql`：Day 07 練習與參考答案（共 7 題，含 INNER/LEFT JOIN、找未下單客戶、三表明細金額、JOIN＋分組與四表 DISTINCT 挑戰題），`-- 預期：` 已於本機 SQL Server 2014 Express 實跑核對。
- `curriculum/10day/day07/lesson.md`：新增 10 天零基礎版 Day 07「JOIN 合併多張表」課程——補充外鍵觀念（接續 Day 01 主鍵）、`INNER JOIN`、`LEFT JOIN` 與 `IS NULL` 找沒有對應資料、`ON` vs `WHERE` 陷阱、三表串接與歷史成交價提醒。
- `curriculum/10day/day06/exercises.sql`、`answers.sql`：Day 06 練習與參考答案（共 7 題，含總數/平均、各類別分組、NULL 分組、`HAVING` 與組合挑戰題），`-- 預期：` 已於本機 SQL Server 2014 Express 實跑核對。
- `curriculum/10day/day06/lesson.md`：新增 10 天零基礎版 Day 06「彙總資料」課程——聚合函式（`COUNT(*)` vs `COUNT(欄)` 的 NULL 陷阱、`SUM/AVG/MIN/MAX`）、`GROUP BY` 分組、`HAVING` 濾組、`WHERE` vs `HAVING`，並補完 Day 05 的邏輯順序為 `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY`；SQL 維持 SQL Server 2014 相容。
- `curriculum/archive_5day/`：集中封存原 5 天密集版教材（`day01_select/`～`day05_window_csharp/`）並新增 `README.md` 說明其為對照封存、現行改版在 `../10day/`。
- `curriculum/day01/`～`curriculum/day05/`：新增 10 天零基礎版 Day 01-05 教材（各含 `lesson.md`、`exercises.sql`、`answers.sql`）——Day 01 資料庫/連線/sqlcmd/第一個 SELECT、Day 02 欄位別名運算式排序與 TOP、Day 03 WHERE 條件篩選與日期範圍、Day 04 NULL/COALESCE/LIKE/DISTINCT、Day 05 查詢邏輯順序與 OFFSET/FETCH 分頁（含逐段拆解與分頁公式）；範例採零基礎說明格式，SQL 維持 SQL Server 2014 相容。
- `curriculum/README.md`：新增 10 天（2 週）零基礎改版規劃（Day 01-10 路線、A 路線終點、零基礎改版原則與規劃後目錄結構），目前既有 5 天版內容維持不變。
- `tools/sqlcheck/`：離線 T-SQL 2014 檢查器——ScriptDom `TSql120Parser`（2014 文法）＋ DacFx `SqlServerVersion.Sql120` 模型（抓不存在的資料表／欄位）＋ `compat2014.txt` 黑名單（補 `STRING_AGG`、`TRIM` 等解析器放行的 2016+ 函式）。
- `tools/check.sh`：一行檢查 `curriculum/` 下所有 `.sql` 是否符合 SQL Server 2014，不需要資料庫；有問題時離開碼為 1。
- `tools/test.sh` 與 `tools/sqlcheck/tests/`：檢查工具的自測案例（一份乾淨 2014 語法、一份故意違規的 2016+ 語法、以及教材本身）。
- `curriculum/common/SETUP.md`：安裝與環境設定手冊——公司 SQL Server 2014 Express 連線與驗證（主線）、Windows 靜默安裝、x86_64 Linux Docker 佈署、ARM64（樹莓派 5）實測不可行結論、疑難排解。
- `curriculum/common/SETUP.md`：補上 go-sqlcmd（v1.11.0）連本機 `localhost\SQLEXPRESS` 的實測紀錄（1.7）——服務/協定狀態、`lpc:` + `-N disable` 試錯矩陣、原因與根治方式；並在 1.1/1.2/1.6 與疑難排解表補上對應說明。
- `curriculum/README.md`：5 天 SQL 教材學習路線圖、資料夾結構、環境對照與工具清單。
- `TODO.md`：教材產出進度追蹤。
- `curriculum/common/docker-compose.yml`：一鍵啟動練習用 SQL Server（Azure SQL Edge，ARM64）。
- `curriculum/common/seed.sql`：共用範例資料庫 `learning_db`（訂單系統，6 張資料表，SQL Server 2014 相容）。
- `curriculum/day01_select/`：Day 1 課程——環境建置（Docker＋sqlcmd 互動介面教學）、SQLite→T-SQL 遷移對照、SELECT 基礎、WHERE 完整攻略，含 13 題練習與解說答案。
- `curriculum/day02_aggregate_join/`：Day 2 課程——聚合函數（COUNT/AVG 的 NULL 陷阱）、GROUP BY/HAVING、INNER/LEFT JOIN 與多表串接（含 ON vs WHERE 常見坑），含 12 題練習與解說答案。
- `curriculum/day03_subquery_dml/lesson.md`：Day 3 課程——子查詢（純量／IN／EXISTS／相關子查詢／派生資料表）、CTE 與遞迴 CTE、型別轉換與 NULL，以及 INSERT／UPDATE／DELETE 的安全流程；特別用真實資料示範 `NOT IN` 遇到 NULL 的地雷。
- `curriculum/day03_subquery_dml/exercises.sql`、`answers.sql`：Day 3 練習與解說答案——9 題查詢＋5 題 DML；DML 全部以 `BEGIN TRAN` 包裹並在結尾 `ROLLBACK`，正常執行不會留下資料變更。
- `curriculum/day04_transaction_perf/lesson.md`：Day 4 課程——交易與 `TRY/CATCH`／`XACT_STATE`、四種隔離級別與兩視窗 lab（`##IsolationLab`）、索引與 SARGable、`STATISTICS IO` 與執行計畫、變數／流程控制／預存程序／動態 SQL（`sys.sp_executesql` 參數化）。
- `curriculum/day04_transaction_perf/exercises.sql`、`answers.sql`：Day 4 練習與解說答案——12 題交易／`TRY/CATCH`／`SAVE TRANSACTION`／索引與 SARGable／變數與流程控制／預存程序／動態 SQL；需要改資料或建索引的題目都包在交易中並在結尾 `ROLLBACK`。
- `curriculum/day05_window_csharp/lesson.md`：Day 5 課程——視窗函數（`ROW_NUMBER`／`RANK`／`DENSE_RANK`／`NTILE`、`LAG`／`LEAD`／`FIRST_VALUE`／`LAST_VALUE`、累計與移動平均、占比）、實務食譜（Top N per group、分頁、`TOP WITH TIES`、2014 的 `FOR XML PATH` 字串聚合），以及 C# 串接（`Microsoft.Data.SqlClient`、Dapper、EF Core、參數化與 `SqlException`）。
- `curriculum/day05_window_csharp/exercises.sql`、`answers.sql`：Day 5 練習與解說答案——13 題視窗函數與實務查詢（排名、Top N per group、月成長、累計、移動平均、占比、分頁），全部只讀 2014 年訂單，答案附 `-- 預期：` 與實測值。
- `AGENTS.md`：新增「工作流程（Workflow）」章節——動工前確認、編輯規範、Commit 規則（每次修改都要提交，且說明改了什麼與為何）、大變動拆成多次 commit、CHANGELOG 與 TODO 維護方式、Python 一律使用 `uv`、未經允許不得 push、完成前檢查清單與回報格式。

### [Changed]
- `curriculum/10day/day02/lesson.md`：補強 6.3 節 `WITH TIES` 的說明——拆解 `TOP N` 與 `WITH TIES` 的差異、以分數並列小表對照範例、說明「並列」依 `ORDER BY` 欄位值判斷且需搭配 `ORDER BY`，並把課文範例對回 `seed.sql` 的產品類別筆數。
- `curriculum/`：將原 5 天版移入 `curriculum/archive_5day/`、將 10 天零基礎版 Day 01-05 集中到 `curriculum/10day/`，避免兩套教材混在同一層目錄。
- `README.md`：專案定位改為 10 天（2 週）零基礎課程；快速開始與課程總覽改指向 `curriculum/10day/`，並標示 5 天版已封存於 `curriculum/archive_5day/`。
- `curriculum/README.md`：由 5 天密集版說明改為 10 天零基礎版規劃（含每日路線、節奏、使用方式與零基礎改版原則），並明確區分 `10day/` 現行版與 `archive_5day/` 封存版。
- `TODO.md`：新增 10 天零基礎改版規劃已確認的紀錄，並更新目錄重編進度（5 天版封存/10 天版集中完成，Day 06-10 待補）。
- `AGENTS.md`：`## Repo status` 與範例路徑改為新目錄結構（`curriculum/10day/`、`curriculum/archive_5day/`）。
- `tools/check.sh`：註解範例補上 `curriculum/10day/day01` 與 `curriculum/archive_5day/day01_select`。
- `AGENTS.md`：註明驗證指令是舊版 ODBC `sqlcmd.exe` 寫法；若用 go-sqlcmd 連本機 SQLEXPRESS 需改用 `lpc:` + `-N disable`（原因與實測見 `curriculum/common/SETUP.md` §1.7）。
- `README.md`：課程總覽的 Day 5 改為連結 `curriculum/day05_window_csharp/lesson.md` 並標記完成。
- `curriculum/README.md`：5 天教材全部完成，資料夾結構加入 `day05_window_csharp/`。
- `TODO.md`：勾選 Day 5 與「全部完成後更新根目錄 README」，並修正錯字。
- `README.md`：課程總覽的 Day 4 改為連結 `curriculum/day04_transaction_perf/lesson.md` 並標記完成。
- `curriculum/README.md`：路線圖的待完成範圍改為 Day 5，資料夾結構加入 `day04_transaction_perf/`。
- `TODO.md`：勾選 Day 4 教材產出完成；檢查工具限制補上 `sp_executesql`。
- `README.md`：課程總覽的 Day 3 改為連結 `curriculum/day03_subquery_dml/lesson.md` 並標記完成。
- `curriculum/README.md`：路線圖的待完成範圍改為 Day 4～5，資料夾結構加入 `day03_subquery_dml/`。
- `TODO.md`：勾選 Day 3 教材產出完成。
- `AGENTS.md`：專案現況改為「離線檢查工具＋手動實跑」——新增 `tools/check.sh`／`tools/test.sh` 指令、三層檢查說明與已知限制（暫存表、`ALTER TABLE`、`sp_executesql` 批次跳過參考檢查），移除「完全沒有 build/test」與「ARM64 不可行」的過時敘述；編輯規則與完成檢查清單補上執行檢查工具。
- `README.md`：新增「教材檢查（離線）」章節與工具清單項目；環境章改為「ARM64 需先換 4KB 頁核心，尚未驗證」。
- `curriculum/README.md`：使用方式補上離線檢查步驟；環境對照與資料夾結構的 ARM64 敘述同步更新。
- `curriculum/common/SETUP.md`：第 4 章標題與內容改寫為「16KB 頁核心下的兩條死路」，並新增「換 4KB 頁核心（`kernel8.img`）再走 Azure SQL Edge」的待驗證路線、風險與回滾方式；疑難排解同步更新。
- `TODO.md`：補上檢查工具完成項、Pi 5 4KB 核心實測待辦與工具限制，並修正 Day 1／Day 2 兩條進度黏在同一行的格式。
- `curriculum/day01_select/lesson.md`：第 1 章改為公司環境優先（連線＋seed.sql 載入為起點），sqlcmd 安裝與 Docker 啟動細節移至 SETUP.md，章節瘦身重編為 1.1～1.4。
- `curriculum/README.md`：新增 SETUP.md 連結與資料夾結構項目，環境對照改為「公司主線、本機 Docker 備用（僅 x86_64）」。
- `README.md`：快速開始改為公司連線流程（cmd/bat 語彙，避免 bash 吃掉反斜槓），環境章補上公司主線與 ARM64 不可行的說明與連結。
- `curriculum/common/docker-compose.yml`：練習映像從 Azure SQL Edge 換成官方 SQL Server 2022 Developer（前者已退役，且在 16KB 頁大小核心上實測會崩潰——見 SETUP.md 第 4 章）。
- `TODO.md`：新增「到公司實測 SETUP.md 公司章節」等待辦。
- `README.md`：從只有標題改為完整專案簡介——專案目的、快速開始步驟、5 天課程總覽、工具與環境對照。
- `AGENTS.md`：「Repo status」改寫為專案現況（5 天教材、Day 1–2 已完成、Day 3–5 規劃中、SQL Server 2014 為目標方言、無 build/test/lint/CI、驗證靠 sqlcmd 手動執行），並將與工作流程重覆的內容改為指向 `## Workflow` 的對應章節。
- `.gitignore`：忽略 `.venv/`（Python 虛擬環境目錄）。

### [Fixed]
- `curriculum/day01_select/lesson.md`：4.4 節補上 `BETWEEN` 漏掉 12/31 下午的原因——DATETIME 字面值會被解讀為當天 00:00:00，`<= '2014-12-31'` 只收得到午夜那一筆；改寫為半開區間並說明為何 `>= 起點 AND < 下一天` 對 DATE/DATETIME 都安全。4.6 節補上可執行的 `<>` vs `IS NULL` 對照範例，並修正原本「想找沒電話卻拿某號碼比」措辭繞口的註解，讓「NULL 列被默默丟掉」的陷阱可實際跑出來看。
- `curriculum/day02_aggregate_join/answers.sql`：修正第 9、12 題的員工統計預期值——實際為陳大明 7 張／6245.00、林小芳 6 張／5144.00、李惠雯 5 張／3520.00。
- `tools/sqlcheck`：含 `sp_executesql` 的批次不再被誤報「無法解析的參考」——DacFx 模型沒有系統預存程序，改為跳過該批次的參考檢查並顯示提醒（語法與 2014 黑名單檢查照常）。

### [Security]

### [Removed]

### [Deprecated]

