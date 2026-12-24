# Day 10：進階入門地圖（選讀）

> 先備：Day 01-09。你已經會單表查詢、聚合與分組、JOIN、子查詢與 CTE、安全 DML 與交易。
> 本課定位：**地圖，不是考試**。前面九天讓你「能自己查、敢安全改」；今天帶你認識業界還會聽到哪些東西、它們大概在做什麼、往哪個方向學，不要求熟練。

## 今天學完你會什麼

- 看懂 `ROW_NUMBER()` 怎麼「替每一組編號」，並知道「每組前 N 筆」的入門寫法。
- 對「索引」與 SARGable 有直覺，知道為什麼 `LIKE '%耳機%'` 會慢（兌現 Day 04 的預告）。
- 認識 `DECLARE` 變數與 `TRY...CATCH` 的樣子。
- 知道 C# 裡該用**參數化查詢**而不是拼字串，並看懂 Day 02 提到的「照別名抓欄位」。
- 把第二週（Day 06-09）串起來複習，並拿到一張後續學習地圖。

---

## 1. `ROW_NUMBER()`：替每一組排編號

Day 06 的 `GROUP BY` 會把多列「摺」成一列；但有時你想要**每一列都還在，只是多一欄「在本組裡排第幾」**。例如「每位客戶 2014 年的訂單，依日期由新到舊排第幾」。

這時用視窗函數 `ROW_NUMBER()`：

```sql
SELECT
	o.CustomerID,
	o.OrderID,
	o.OrderDate,
	ROW_NUMBER() OVER (
		PARTITION BY o.CustomerID
		ORDER BY o.OrderDate DESC, o.OrderID DESC
	) AS rn
FROM dbo.Orders AS o
WHERE o.OrderDate < '2015-01-01'
ORDER BY o.CustomerID, rn;
GO
```

這句在做什麼：先只留 2014 年訂單，再**以客戶分開**，在每位客戶內部依訂單日由新到舊幫每一筆編 1、2、3…

逐段拆解：

| 片段 | 意思 |
|---|---|
| `ROW_NUMBER()` | 替每一列給一個流水號（從 1 開始） |
| `OVER (...)` | 「在什麼範圍、按什麼順序」編號；有 `OVER` 才叫視窗函數 |
| `PARTITION BY o.CustomerID` | **分區**：每位客戶各自從 1 重新編，不會一路編到 16 |
| `ORDER BY o.OrderDate DESC, o.OrderID DESC` | 區內的排序依據；加 `OrderID` 讓同日訂單順序穩定 |
| `AS rn` | 把編號取名 `rn`（row number 的常見縮寫） |

### 1.1 常見用途：每組最新一筆

`ROW_NUMBER()` 不能寫在 `WHERE` 裡（Day 05 的邏輯順序：`WHERE` 比 `SELECT` 早，那時編號還沒算出來）。標準做法是**包一層 `SELECT`**：

```sql
WITH RankedOrders AS (
	SELECT
		o.CustomerID,
		o.OrderID,
		o.OrderDate,
		ROW_NUMBER() OVER (
			PARTITION BY o.CustomerID
			ORDER BY o.OrderDate DESC, o.OrderID DESC
		) AS rn
	FROM dbo.Orders AS o
	WHERE o.OrderDate < '2015-01-01'
)
SELECT CustomerID, OrderID, OrderDate
FROM RankedOrders
WHERE rn = 1
ORDER BY CustomerID;
GO
```

白話：先在 CTE 裡幫每位客戶的訂單編號，外層只挑 `rn = 1` 的那一筆（每位客戶最近的一張訂單）。

> 這是「Top N per group（每組前 N 筆）」的標準雛形：把 `rn = 1` 改成 `rn <= 3` 就是每組前 3 筆。進階還有 `RANK()`、`DENSE_RANK()` 等處理並列的函數，日後再學。

---

## 2. 索引與 SARGable 直覺（兌現 Day 04 的預告）

Day 04 說過：`LIKE N'%耳機%'` 雖然方便，但資料多時會比較慢。為什麼？

把資料表想成一本電話簿：

- **沒有索引**：要找某個人，得從第一頁一頁一頁翻到最後（全表掃描）。
- **有索引**：像書前面的索引，按姓氏排好，直接翻到「陳」那一頁。

SQL Server 的索引也是類似概念：把某些欄位另外存成方便查找的結構。當你的 `WHERE` 條件能直接用上這個排序結構時，就找得快。

| 條件寫法 | 能不能好好用上索引 | 白話 |
|---|---|---|
| `WHERE OrderDate >= '2014-01-01' AND OrderDate < '2015-01-01'` | 可以 | 直接在日期範圍裡找（Day 03 教過的左閉右開） |
| `WHERE ProductName LIKE N'進口%'` | 可以 | 開頭固定，像查「進…」開頭的索引 |
| `WHERE ProductName LIKE N'%耳機%'` | 不容易 | 開頭不知道是什麼，等於每個字都得翻一遍 |
| `WHERE YEAR(OrderDate) = 2014` | 不容易 | 把欄位包在函式裡，索引排好的順序被破壞了 |

這種「讓 `WHERE` 條件能被索引拿來搜尋」的觀念，業界叫 **SARGable**。

本課**不建立索引、不改資料庫**，只要建立這個直覺就夠了。日後想看實際差異，可以學 `SET STATISTICS IO ON` 與「執行計畫（Execution Plan）」，比較邏輯讀取次數。

---

## 3. 變數與 `TRY...CATCH`：認得樣子就好

### 3.1 變數 `DECLARE` / `SET`

Day 09 已經用過 `DECLARE @CustomerID INT = SCOPE_IDENTITY()`。把常用數字提出來當變數，改一次就好：

```sql
DECLARE @MinPrice DECIMAL(10,2) = 300;

SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice >= @MinPrice
ORDER BY UnitPrice DESC;
GO
```

`@` 開頭是 T-SQL 變數；`SET @MinPrice = 500;` 可以再改值。

### 3.2 `TRY...CATCH`：出錯時自動處理

Day 09 我們自己寫 `IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;`。在正式程式碼裡，常把「萬一中間出錯」的反應放進 `CATCH`：

```sql
BEGIN TRY
	BEGIN TRANSACTION;
	-- 這裡放一組 INSERT / UPDATE / DELETE
	-- 若一切順利：
	COMMIT TRANSACTION;
END TRY
BEGIN CATCH
	IF @@TRANCOUNT > 0
		ROLLBACK TRANSACTION;
	SELECT ERROR_MESSAGE() AS err_msg;
END CATCH;
GO
```

白話：TRY 裡的語句如果執行失敗，控制權會跳到 CATCH，先回滾交易、再把錯誤訊息回傳，不讓交易一直開著。

> 本課只要**看得懂這段在幹嘛**即可；Day 09 的「先 SELECT → 改 → 核對 → ROLLBACK」才是你現在該熟練的流程。

---

## 4. C# 安全查詢入門（純說明與片段，不建專案）

學 SQL 最後通常會從 C# 程式去呼叫。Day 02 提過「日後用 C# 讀取結果時，可以照別名抓欄位」，這裡把它補上。

> **範圍提醒**：本 repo 沒有 C# 專案、也不做編譯；以下是給你日後寫 C# 時參考的可複製片段。資料庫仍是 **SQL Server 2014**，語法以 2014 為準。

### 4.1 為什麼絕對不要拼字串

假設畫面上讓使用者輸入城市，再查客戶：

```csharp
// ❌ 錯誤示範：把使用者輸入直接拼進 SQL（SQL injection 風險）
string sql = "SELECT CompanyName FROM dbo.Customers WHERE City = N'" + userInput + "'";
```

如果有人輸入 `' OR 1=1 --`，拼出來的條件就會變成「列出所有客戶」，更糟的還可能刪表。這叫 **SQL injection（SQL 注入）**。

正確做法是把使用者輸入當成**參數**傳給 SQL Server，讓它永遠只被當成「一個值」，不會被當成 SQL 語法：

```csharp
// ✅ 參數化查詢：SQL 語法固定，使用者輸入只當參數值
string sql = @"
	SELECT CompanyName AS company_name, City AS city
	FROM dbo.Customers
	WHERE City = @City;";

using (var conn = new SqlConnection(connectionString))
using (var cmd = new SqlCommand(sql, conn))
{
	cmd.Parameters.AddWithValue("@City", userInput);
	conn.Open();
	using (var reader = cmd.ExecuteReader())
	{
		while (reader.Read())
		{
			// 照 Day 02 的別名抓欄位
			Console.WriteLine(reader["company_name"]);
		}
	}
}
```

拆解：

| 片段 | 意思 |
|---|---|
| `@City` | SQL 裡的**參數佔位符**，不是字串拼接 |
| `cmd.Parameters.AddWithValue("@City", userInput)` | 把值安全綁到參數上，不管輸入什麼都只會被當成一個值 |
| `SELECT CompanyName AS company_name` | Day 02 的別名；C# 用 `reader["company_name"]` 照名字讀，查詢改排序或加欄比較不容易壞 |
| `using (...)` | 用完自動關閉連線、釋放資源；連線是稀缺資源，不能漏關 |

實務上還會用 `try { ... } catch (SqlException ex) { ... }` 處理連線失敗、逾時、權限不足等資料庫錯誤，並把連線字串放在設定檔而非寫死在程式裡。

---

## 5. Week 2 總複習：把 Day 06-09 串起來

看這句，試著指出它用到了哪幾天：

```sql
WITH Customer2014 AS (
	SELECT o.CustomerID, COUNT(*) AS order_count
	FROM dbo.Orders AS o
	WHERE o.OrderDate < '2015-01-01'
	GROUP BY o.CustomerID
)
SELECT c.CompanyName, x.order_count
FROM Customer2014 AS x
INNER JOIN dbo.Customers AS c
	ON x.CustomerID = c.CustomerID
WHERE x.order_count >= 2
ORDER BY x.order_count DESC, c.CompanyName;
GO
```

| 片段 | 來自哪一天 |
|---|---|
| `WITH ... AS (...)` | Day 08（CTE） |
| `WHERE o.OrderDate < '2015-01-01'` | Day 03（日期左閉右開） |
| `COUNT(*)` / `GROUP BY` | Day 06（聚合與分組） |
| `INNER JOIN ... ON ...` | Day 07（JOIN 與外鍵） |
| 外層 `WHERE x.order_count >= 2` | Day 06 `HAVING` 搬到 CTE 外的等價寫法 |
| `ORDER BY` | Day 02 |

第一天你只會 `SELECT CompanyName FROM dbo.Customers;`，現在已經能寫出這種多階段查詢，而且（Day 09）還知道改資料時怎麼不把自己踩進坑裡。

---

## 6. 接下來學什麼（地圖）

| 方向 | 會碰到什麼 | 什麼時候學 |
|---|---|---|
| 視窗函數進階 | `RANK`/`DENSE_RANK`、`LAG`/`LEAD`、累計與移動平均 | 需要「每組排名」「和上個月比」時 |
| 索引與執行計畫 |  clustered/nonclustered 索引、`STATISTICS IO`、執行計畫解讀 | 查詢變慢時 |
| 交易隔離級別與鎖 | `READ COMMITTED`、`SERIALIZABLE`、死結 | 多人同時改同一筆資料時 |
| T-SQL 程式 | 預存程序、函数、`sp_executesql` 動態 SQL 參數化 | 要把邏輯交給資料庫時 |
| C# 資料存取 | `Microsoft.Data.SqlClient`、Dapper、EF Core、非同步 | 開始寫存取資料庫的程式時 |
| 資料建模與正規化 | 主鍵/外鍵設計、資料表的一對多／多對多 | 要自己設計資料表時 |

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| 把 `ROW_NUMBER()` 直接寫在 `WHERE` | 語法錯誤 | 用 CTE 或子查詢先算 `rn`，外層再 `WHERE rn = 1` |
| `PARTITION BY` 忘了加 `ORDER BY` | 編號順序不固定 | `OVER` 裡一定要有 `ORDER BY` |
| 把使用者輸入直接拼進 SQL 字串 | SQL injection | 一律用參數化查詢 |
| 以為 `LIKE '%字%'` 跟 `LIKE '字%'` 效能一樣 | 資料一多就變慢 | 開頭不確定時先想有沒有別的條件可縮小範圍 |
| 因為是「選讀」就跳過 Day 09 的交易習慣 | 日後改資料容易出事 | 交易保命流程是第二週最該帶走的主軸 |

---

## 自我檢查清單

- [ ] 我能說出 `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)` 每一段在做什麼。
- [ ] 我知道「每組最新一筆」要包一層 `SELECT` 再 `WHERE rn = 1`。
- [ ] 我知道 `LIKE '%...%'` 與對欄位包函式會讓索引難以派上用場。
- [ ] 我認得 `DECLARE`、`BEGIN TRY ... END TRY BEGIN CATCH ... END CATCH`。
- [ ] 我知道 C# 要用參數化查詢，不能拼字串，並能照 `AS` 別名讀欄位。
- [ ] 我能把 Day 06-09 的觀念對照到總複習查詢裡，並說出下一步想學什麼。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-6 題。全部只讀資料、不修改資料庫，放鬆地看懂並模仿即可。
