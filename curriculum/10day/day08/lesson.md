# Day 08：用一個查詢回答另一個查詢——子查詢與 CTE 入門

> 先備：Day 01-07。你已經會 `SELECT`、`WHERE`、`NULL`/`IS NULL`、`GROUP BY`/`HAVING`（Day 06）與 `INNER`/`LEFT JOIN`（Day 07）。
> 本課目標：把「先查出一個答案，再拿這個答案去問」寫成 SQL，並用 CTE 讓複雜查詢好讀。

## 今天學完你會什麼

- 知道什麼是「子查詢」，以及內層會先執行。
- 用純量子查詢（`= (SELECT ...)`）拿單一數字當條件。
- 用 `IN`/`NOT IN` 搭配子查詢處理「在不在這份清單裡」。
- 避開 `NOT IN` 遇到 `NULL` 時「整句查不到」的經典地雷，會用 `NOT EXISTS` 替代。
- 用 `FROM (子查詢)` 與 `WITH ... AS (...)` 把查詢分段，看懂 CTE。

---

## 1. 子查詢是什麼：把一個問題放進另一個問題裡

Day 03 學過 `WHERE UnitPrice > 300`，條件是你手動寫的數字。
Day 07 學過 JOIN，把兩張表的欄位「橫向」排在一起。

但有些問題是**兩階段**的，例如：

> 「哪些產品比**全部產品的平均單價**還貴？」

你不知道平均是多少，得先問一次資料庫，再拿那個答案去比。這時就把第二個 `SELECT` 放進第一個 `SELECT` 的條件裡：

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM dbo.Products)
ORDER BY UnitPrice DESC;
GO
```

- 括號裡的 `SELECT AVG(UnitPrice) FROM dbo.Products` 就是**子查詢（Subquery）**，也叫「內層查詢」。
- 外面那一句叫「外層查詢」。
- 觀念上：**先算內層，再把結果交給外層用**（就像先算好平均，再拿平均去比）。

拆解：

| 片段 | 意思 |
|---|---|
| `(SELECT AVG(UnitPrice) FROM dbo.Products)` | 先算出全部產品的平均單價，只回傳 **1 列 1 欄**（一個數字） |
| `WHERE UnitPrice > (...)` | 外層再拿每一筆的單價跟這個數字比 |

> 這種「只回傳 1 列 1 欄」的子查詢叫**純量子查詢**。如果內層回傳很多列，放在 `>` 後面會直接報錯；要配多列，請用下一節的 `IN`。

---

## 2. `IN` 搭配子查詢：拿一份清單當條件

Day 03 的 `IN` 是手寫清單：`WHERE City IN (N'台北', N'新竹')`。
如果清單本身要查出來呢？例如：

> 「列出 **2014 年有下過訂單** 的客戶，每家只出現一次。」

可以分兩步想：

1. 先問：2014 年的訂單裡有哪些 `CustomerID`？
2. 再問：這些編號對應的客戶是誰？

```sql
SELECT DISTINCT c.CompanyName, c.City
FROM dbo.Customers AS c
WHERE c.CustomerID IN (
	SELECT o.CustomerID
	FROM dbo.Orders AS o
	WHERE o.OrderDate < '2015-01-01'
)
ORDER BY c.CompanyName;
GO
```

拆解：

| 片段 | 意思 |
|---|---|
| `SELECT o.CustomerID FROM dbo.Orders WHERE ...` | 內層查出 2014 年出現過的客戶編號（可能重複，但 `IN` 不在意重複） |
| `WHERE c.CustomerID IN (...)` | 外層只留編號出現在這份清單裡的客戶 |
| `DISTINCT` | 同一客戶可能下過好幾張單，用 Day 04 的 `DISTINCT` 去重 |

> 這題也能用 Day 07 的 `INNER JOIN` + `DISTINCT` 寫出來。差別是：JOIN 是「把兩張表欄位排在一起」，子查詢是「先問出一份清單，再拿來當條件」。

---

## 3. ⚠️ `NOT IN` 遇到 `NULL` 的地雷（必看）

看起來很直覺的寫法，卻可能給你 **0 列**：

```sql
-- ❌ 想找「從未接過任何訂單的員工」
SELECT e.LastName, e.FirstName
FROM dbo.Employees AS e
WHERE e.EmployeeID NOT IN (
	SELECT o.EmployeeID
	FROM dbo.Orders AS o
);
GO
```

結果是 **0 列**，但 `Employees` 明明有 8 人，`Orders` 只出現過 1、2、8，其他人根本沒接過單，為什麼查不到？

原因在 Day 04 學過的 `NULL`：

- `Orders.EmployeeID` 有 2 筆是 `NULL`（接單員工已離職），所以內層清單是 `1, 2, 8, NULL`。
- `NOT IN` 相等於「跟我清單裡**每一個值都不一樣**」。
- 當清單裡有 `NULL` 時，SQL 要檢查「不等於未知（UNKNOWN）」，結果既不是 TRUE 也不是 FALSE，而是 UNKNOWN（Day 04 的三值邏輯）。
- `WHERE` 只留 TRUE，所以**全部列都被濾掉**。

> 這不是 SQL Server 的 bug，是 SQL 標準對 `NULL` 的定義。只要 `NOT IN` 的清單可能出現 `NULL`，結果就可能是空的。

### 解法一：`NOT EXISTS`（建議先學這個）

```sql
-- ✅ 找出「沒有任何訂單」的員工
SELECT e.LastName, e.FirstName
FROM dbo.Employees AS e
WHERE NOT EXISTS (
	SELECT 1
	FROM dbo.Orders AS o
	WHERE o.EmployeeID = e.EmployeeID
)
ORDER BY e.EmployeeID;
GO
```

白話：對每一位員工（`e`），去問「有沒有他的訂單？」；**沒有**就留下。

拆解：

| 片段 | 意思 |
|---|---|
| `EXISTS (SELECT ...)` | 只問「有沒有至少 1 列」，有就 TRUE、沒有就 FALSE；**不看內層回傳什麼值**，所以寫 `SELECT 1` 是常見習慣 |
| `WHERE o.EmployeeID = e.EmployeeID` | 內層會用到外層目前的 `e.EmployeeID`，這種叫「相關子查詢」（先有外層某一列，再去內層比對） |
| `NOT EXISTS` | 反過來：一筆都找不到才留下 |

`NOT EXISTS` 不怕 `NULL`，因為它問的是「存不存在符合的資料列」，不是逐值比對。

### 解法二：Day 07 的 `LEFT JOIN` + `IS NULL`

```sql
SELECT e.LastName, e.FirstName
FROM dbo.Employees AS e
LEFT JOIN dbo.Orders AS o
	ON e.EmployeeID = o.EmployeeID
WHERE o.OrderID IS NULL
ORDER BY e.EmployeeID;
GO
```

三種寫法都能解決「找沒有…的」，面試和實務上都很常看到：

| 寫法 | 適合什麼 |
|---|---|
| `LEFT JOIN ... WHERE 右表主鍵 IS NULL` | 順便要顯示右表其他欄位時（Day 07） |
| `NOT EXISTS` | 只問「有沒有」，最安全、不怕 `NULL` |
| `NOT IN` | 只在**確定清單沒有 `NULL`** 時才用 |

---

## 4. `FROM` 裡的子查詢：把結果當成一張表

子查詢不只可以放 `WHERE`，也可以放 `FROM`。例如想「先算 2014 年每位客戶的訂單數，再挑出至少 2 張的」：

```sql
SELECT t.CustomerID, t.order_count
FROM (
	SELECT CustomerID, COUNT(*) AS order_count
	FROM dbo.Orders
	WHERE OrderDate < '2015-01-01'
	GROUP BY CustomerID
) AS t
WHERE t.order_count >= 2
ORDER BY t.order_count DESC, t.CustomerID;
GO
```

拆解：

1. 括號裡先做出一張「每個客戶的 2014 年訂單數」的**衍生資料表（Derived Table）**，欄名是 `CustomerID`、`order_count`。
2. `AS t` 替這張臨時結果取名 `t`（`FROM` 裡的子查詢**一定要有別名**，這是 T-SQL 的語法規定）。
3. 外層再對 `t` 下 `WHERE t.order_count >= 2`。

回顧一下：Day 06 可以用 `HAVING COUNT(*) >= 2` 一次做完；差別是當計算更長、要分好幾步時，分層寫會比全部塞進一句清楚得多。

---

## 5. CTE：替一段查詢取名字

`FROM (...) AS t` 的括號越長越難讀。SQL Server 提供更好讀的寫法：**CTE（Common Table Expression，通用資料表運算式）**。

把剛才那題改寫成 CTE：

```sql
WITH CustomerOrders AS (
	SELECT CustomerID, COUNT(*) AS order_count
	FROM dbo.Orders
	WHERE OrderDate < '2015-01-01'
	GROUP BY CustomerID
)
SELECT CustomerID, order_count
FROM CustomerOrders
WHERE order_count >= 2
ORDER BY order_count DESC, CustomerID;
GO
```

### 5.1 逐段拆解

| 片段 | 意思 |
|---|---|
| `WITH CustomerOrders AS (...)` | 先定義一個「具名查詢」叫 `CustomerOrders`；`WITH` 是 CTE 的開頭 |
| `(SELECT ... GROUP BY CustomerID)` | CTE 的內容：先算每位客戶的 2014 年訂單數 |
| `SELECT ... FROM CustomerOrders` | 緊接著的一句，可以像查資料表一樣查 `CustomerOrders` |

### 5.2 為什麼要用 CTE

- **可讀性**：先算什麼、再篩選什麼，分開寫得清清楚楚，不用讀層層括號。
- **可以接續**：`WITH A AS (...), B AS (...)` 可以定義多個 CTE，後面的可以引用前面的（本課先會用一個就夠）。

### 5.3 兩個新手常見誤解

1. **CTE 不是暫存表**：它沒有被存到資料庫裡，也不會一直存在；**只緊接在後面的那一句 `SELECT`/`INSERT`/`UPDATE`/`DELETE` 有效**，下一句就想用 `FROM CustomerOrders` 會報「找不到物件」。
2. **CTE 不一定比較快**：它主要是讓人好讀，不代表效能一定比子查詢或 JOIN 好。

---

## 6. 子查詢、JOIN、CTE 怎麼選

| 需求 | 建議寫法 | 例子 |
|---|---|---|
| 要顯示**另一張表的欄位** | `JOIN`（Day 07） | 每張訂單＋客戶公司名稱 |
| 只要拿「一個數字」當條件 | 純量子查詢 | 比平均單價貴的產品 |
| 只要問「在不在這份清單／有沒有」 | `IN` / `EXISTS` / `NOT EXISTS` | 有下過 2014 年訂單的客戶 |
| 查詢要分好幾步算，想好讀 | CTE（或 `FROM` 子查詢） | 先算每人訂單數，再挑 ≥ 2 |

不用硬記「只能選一種」。實務上常常是 **CTE 裡用 JOIN，外層再用子查詢或 `WHERE`**，只要每段都看得懂就好。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| 純量子查詢回傳很多列 | 語法可過但執行時報錯（子查詢回傳超過 1 個值） | 多列用 `IN`/`EXISTS`，或先 `GROUP BY` 壓成單一值 |
| `NOT IN` 的清單可能含 `NULL` | 結果變成 0 列（Day 04 三值邏輯） | 改用 `NOT EXISTS` 或 `LEFT JOIN ... IS NULL` |
| `FROM (子查詢)` 忘了加別名 | 語法錯誤 | 補 `AS t` |
| 以為 CTE 建立了一張表，隔了 `GO` 還能查 | 找不到物件 | CTE 只緊接在下一句有效；要跨批次就重複定義 |
| `EXISTS` 裡糾結要 `SELECT` 哪個欄位 | 多餘困擾 | `SELECT 1` 即可，它只問「有沒有」 |

---

## 自我檢查清單

- [ ] 我知道子查詢是先算內層，再把結果交給外層。
- [ ] 我會用 `= (SELECT MAX(...))` 這類純量子查詢。
- [ ] 我會用 `IN (SELECT ...)` 拿子查詢結果當清單。
- [ ] 我知道 `NOT IN` 遇到 `NULL` 會查不到，並會用 `NOT EXISTS` 避開。
- [ ] 我知道 `FROM` 子查詢要加別名。
- [ ] 我會用 `WITH 名字 AS (...)` 寫單一 CTE，並知道它不是暫存表。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-7 題。先自己寫，再對 `answers.sql`。
