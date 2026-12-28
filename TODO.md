# To Do List

## 教材產出

- [x] 規劃 5 天課程架構與 `curriculum/README.md`
- [x] Day 1：環境建置、sqlcmd、SQLite→T-SQL 遷移、SELECT、WHERE
- [x] Day 2：聚合、GROUP BY/HAVING、JOIN
- [x] Day 3：子查詢、CTE、INSERT/UPDATE/DELETE 安全實務
- [x] Day 4：交易與隔離級別、索引與執行計畫、變數與流程控制
- [x] Day 5：視窗函數、實務食譜、C# 串接（SqlClient/Dapper/EF Core）
- [x] 規劃 10 天（2 週）零基礎改版：確認對象/節奏/A 路線/目錄重編，並更新 `curriculum/README.md`、`README.md`、`AGENTS.md`、`TODO.md`、`CHANGELOG.md`

## 待辦

- [x] **10 天零基礎改版**：現行 10 天零基礎版放在 `curriculum/10day/`（`10day/day01/`～`10day/day10/`），對象為 SQL 零基礎、每課 1.5～2.5 小時、採 A 路線（查詢＋JOIN＋安全 DML＋交易觀念為主，進階為入門地圖）；10 天 lesson/exercises/answers 到位、索引/連結同步、`tools/check.sh` 通過，Day 06-10 答案檔已在本機 SQL Server 2014 Express 實跑核對
- [x] 承上：重編目錄與索引——5 天版集中到 `curriculum/archive_5day/`（並新增用途說明 `archive_5day/README.md`），10 天版集中到 `curriculum/10day/`；已同步更新 `curriculum/README.md`、根 `README.md`、`AGENTS.md`、`TODO.md`、`tools/check.sh` 範例路徑（Day 01-10 皆已建立）
- [x] 承上：建立 Day 01-05（查詢基礎）零基礎版教材（`curriculum/10day/day01/`～`day05/`，每課含 lesson/exercises/answers；範例採「這句在做什麼→SQL→逐段拆解→結果/為什麼→常見錯誤」格式），並補強 `OFFSET/FETCH` 分頁說明（Day 05）；`dotnet run --project tools/sqlcheck -- curriculum/10day/day01 curriculum/10day/day02 curriculum/10day/day03 curriculum/10day/day04 curriculum/10day/day05` 通過（10 檔/85 批次/0 錯誤）
- [x] 承上：建立 Day 06-10（彙總/JOIN/子查詢與 CTE/安全 DML 與交易/進階地圖）零基礎格式教材，保留 SQL Server 2014 相容與 DML 交易回滾安全寫法
- [x] 承上：內容完成後以 `tools/check.sh` 檢查受影響 `.sql`（全數通過），並在本機 SQL Server 2014 Express 實跑 Day 06-10 答案檔確認 `-- 預期：` 成立（Day 09 另以 `COUNT(*)` + `CHECKSUM_AGG` 驗證資料未變）
- [x] 離線 T-SQL 2014 檢查工具：`tools/sqlcheck/`＋`tools/check.sh`／`tools/test.sh`，
			涵蓋語法（ScriptDom `TSql120Parser`）、參考（DacFx `SqlServerVersion.Sql120` 模型）
			與新函式黑名單（`compat2014.txt`）；`tools/test.sh` 全數通過
- [ ] **Pi 5 換 4KB 頁核心並實跑 SQL Edge**：`getconf PAGE_SIZE` 需變成 4096、容器能啟動、
			`seed.sql` 載得進去，且 Day 1／Day 2 `answers.sql` 的 `-- 預期：` 數值全部對上
- [ ] 承上：驗證成功後更新 `curriculum/common/SETUP.md` 第 4 章（把「待驗證」改成實測結果）
			與 `curriculum/common/docker-compose.yml`（改回 `azure-sql-edge`、連接埠綁 `127.0.0.1`）
- [ ] 檢查工具限制：含暫存表（`#t`）、`sp_executesql` 與 `ALTER TABLE` 的批次目前跳過 DacFx 參考檢查，
			想辦法讓 Day 3 之後的 DDL／DML 也能驗證
- [ ] 檢查工具延伸：掃描 `lesson.md` 的 SQL 程式碼區塊（跳過標 ⚠️ 的新版語法示範），
			讓教材本文的範例也自動驗證
- [x] 本機實測 `SETUP.md` 第 1 章的 SQLEXPRESS 連線（go-sqlcmd v1.11.0 vs 舊版 ODBC sqlcmd）：
			確認服務/協定狀態（Browser 停用、TCP/IP 停用、Shared Memory 啟用）、記錄 `lpc:` + `-N disable`
			的試錯矩陣與原因，並回填 1.1/1.2/1.6/1.7（見 `curriculum/common/SETUP.md`）
- [ ] **到公司機器實測 `SETUP.md` 第 1 章剩餘項目**：公司那台的 sqlcmd 路徑/版本、
			伺服器名與帳號權限確認、`seed.sql` 在公司 SQL Server 2014 實跑，並回填驗證清單（1.6）
- [ ] 如有機會實測 `SETUP.md` 第 2 章（Windows 靜默安裝）——僅在有閒置 Windows 機器時
- [ ] 使用者回饋 Day 1/2 內容後修正
- [x] 全部完成後更新根目錄 `README.md`
