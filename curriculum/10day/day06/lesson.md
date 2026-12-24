# Day 06：把很多列整理成數字——聚合、GROUP BY 與 HAVING

> 先備：Day 01-05。你已經會 `SELECT`、`WHERE`、`ORDER BY`、`NULL`、`IS NULL`，以及 Day 05 的邏輯順序 `FROM → WHERE → SELECT → ORDER BY`。
> 本課目標：從「一列一列看資料」升級到「算總數／平均數」，再學會「分組統計」。

## 今天學完你會什麼

- 用 `COUNT`、`SUM`、`AVG`、`MIN`、`MAX` 把很多列整理成一個數字。
- 分辨 `COUNT(*)` 和 `COUNT(欄位)` 差在哪（延續 Day 04 的 `NULL`）。
- 用 `GROUP BY` 把資料先分組，再對每一組算數字。
- 用 `HAVING` 對「分組後的結果」設條件，並分辨它和 `WHERE` 的不同。
- 把 Day 05 的邏輯順序補完整。

---

## 1. 為什麼需要「聚合」：從一列一列到一個數字

第一週（Day 01-05）所有的查詢都是**列層級**：查出一筆一筆的產品、客戶、訂單，再排序或挑前幾筆。

但現場常問的是這種問題：

- 「產品總共有幾項？」
- 「這張訂單明細的總數量是多少？」
- 「每一類產品各有幾項？」

這時候不是把每一列列出來，而是**把很多列「倂」成一個（或幾個）數字**。這種動作叫**聚合（Aggregate）**，SQL 提供五個常用聚合函式：

| 函式 | 這句在做什麼 | 例子 |
|---|---|---|
| `COUNT(*)` | 數「有幾列」 | 有幾項產品 |
| `COUNT(欄位)` | 數「這個欄位不是 NULL 的有幾列」 | 有幾位客戶留了電話 |
| `SUM(欄位)` | 加總數值 | 訂單明細的總數量 |
| `AVG(欄位)` | 算平均數值 | 產品的平均單價 |
| `MIN(欄位)` / `MAX(欄位)` | 找最小 / 最大值 | 最便宜、最貴的單價 |

> 「聚合」的意思就是把多筆資料整理成一個摘要數字；日後聽到「統計」「彙總」多半也是指這類查詢。

---

## 2. 五個聚合函式，一個一個看

### 2.1 `COUNT(*)`：數有幾列

```sql
SELECT COUNT(*) AS product_count
FROM dbo.Products;
GO
```

這句在做什麼：從產品表數出「總共有幾列」，結果只有 1 列、1 欄，值為 `12`。

拆解：

| 片段 | 意思 |
|---|---|
| `COUNT(*)` | `*` 在這裡是「整列」，所以每一列都算 1 次 |
| `AS product_count` | 給算出來的數字一個名字（Day 02 學過別名，算出來的欄一定要取名比較好讀） |

### 2.2 `COUNT(*)` vs `COUNT(欄位)`：`NULL` 的陷阱

還記得 Day 04 嗎？`NULL` 代表「沒填／未知」。`COUNT(欄位)` **不會把 NULL 算進去**。

```sql
SELECT
	COUNT(*) AS customer_count,
	COUNT(ContactName) AS has_contact_count
FROM dbo.Customers;
GO
```

這句在做什麼：同時數「客戶總數」和「有填聯絡人的客戶數」。

結果：

```text
customer_count  has_contact_count
--------------  -----------------
12              10
```

拆解：

- `COUNT(*)`：12 位客戶，全部算。
- `COUNT(ContactName)`：`seed.sql` 裡有 2 位客戶的 `ContactName` 是 `NULL`（新竹生技、高雄五金），所以只算到 10。
- 想「數沒填的」，可以寫 `COUNT(*) - COUNT(ContactName)`，或搭配 Day 04 的 `WHERE Phone IS NULL`。

> 常見誤解：以為 `COUNT(ContactName)` 和 `COUNT(*)` 一樣。只要欄位可能有 `NULL`，兩者就會不同。

### 2.3 `SUM`、`AVG`、`MIN`、`MAX`

```sql
SELECT
	SUM(Quantity) AS total_quantity,
	AVG(UnitPrice) AS avg_unit_price,
	MIN(UnitPrice) AS min_unit_price,
	MAX(UnitPrice) AS max_unit_price
FROM dbo.OrderDetails;
GO
```

這句在做什麼：把「訂單明細」所有列加起來看：總數量、平均成交單價、最低成交單價、最高成交單價。

拆解：

| 片段 | 意思 |
|---|---|
| `SUM(Quantity)` | 把每一列的 `Quantity` 相加 |
| `AVG(UnitPrice)` | 把每一列的 `UnitPrice` 相加再除以筆數 |
| `MIN` / `MAX` | 取最小 / 最大值（文字與日期也可以，不限數字） |

兩個要注意的地方：

1. **`AVG` 和 `SUM` 也忽略 `NULL`**。例如 `SELECT AVG(ShipFee) FROM dbo.Orders;` 只會拿有填運費的訂單來算，不會把 `NULL` 當成 0。
2. **`AVG` 遇到整數欄位會捨去小數**：`AVG(Quantity)` 的結果仍是整數，小數會被截掉。本課的 `UnitPrice` 是 `DECIMAL(10,2)`，所以算平均沒有這個問題；日後學會型別轉換再處理整數平均。

---

## 3. `GROUP BY`：先分組，再對每一組算數字

### 3.1 這句在做什麼

如果不要「全部產品」一個總數，而是「**每一類**產品各有幾項」，就要先分組：

```sql
SELECT Category, COUNT(*) AS product_count
FROM dbo.Products
GROUP BY Category
ORDER BY Category;
GO
```

白話：先把產品依 `Category`（類別）分成幾堆，每一堆各自數有幾項。

結果（依 `seed.sql`）：

| Category | product_count |
|---|---:|
| 文具 | 3 |
| 飲料 | 3 |
| 零食 | 3 |
| 電子 | 3 |

拆解：

| 片段 | 意思 |
|---|---|
| `GROUP BY Category` | 把 `Category` 值相同的列倂成一組；「文具」一組、「飲料」一組… |
| `SELECT Category, COUNT(*)` | 每一組回傳一列：顯示組名（類別），以及該組的列數 |
| `ORDER BY Category` | 把分組後的結果排序 |

### 3.2 一條一定要記住的規則

**`SELECT` 裡沒有被聚合的欄位，必須出現在 `GROUP BY` 裡。**

例如你想同時看「類別」和「平均單價」：

```sql
SELECT Category, COUNT(*) AS product_count, AVG(UnitPrice) AS avg_price
FROM dbo.Products
GROUP BY Category;
GO
```

- `Category` 沒有被 `COUNT`/`AVG` 包起來 → 要寫進 `GROUP BY`。
- `COUNT(*)`、`AVG(UnitPrice)` 是聚合結果 → 不用（也不能）放進 `GROUP BY`。

如果寫成 `SELECT Category, ProductName, COUNT(*) ... GROUP BY Category`，SQL Server 會直接報錯，因為「每一組有好幾個不同的 `ProductName`」，它不知道該顯示哪一個。

> 白話理解：`GROUP BY` 把很多列壓成一列，所以「組名」可以顯示，其餘欄位必須用聚合函式壓成一個數字。

### 3.3 `NULL` 也會自成一組

```sql
SELECT EmployeeID, COUNT(*) AS order_count
FROM dbo.Orders
WHERE OrderDate < '2015-01-01'
GROUP BY EmployeeID
ORDER BY EmployeeID;
GO
```

`seed.sql` 的 2014 年訂單裡，有兩筆的 `EmployeeID` 是 `NULL`（接單員工已離職）。`GROUP BY` 會把它們倂成「`EmployeeID` 是 NULL」這一組，不會消失。這和 Day 04 的 `IS NULL` 是同一個觀念：`NULL` 不是 0，也不是空字串，它就是一組「沒填」。

---

## 4. `HAVING`：對「分組」設條件

### 4.1 先有問題，再有解法

接續上一節：如果我只想看「**至少有 3 項產品**的類別」呢？

- `WHERE` 是對**每一列**設條件，在分組**之前**發生（Day 03、Day 05）。
- 現在要擋的是「分組**之後**算出的數字」，這時要用 `HAVING`。

```sql
SELECT Category, COUNT(*) AS product_count
FROM dbo.Products
GROUP BY Category
HAVING COUNT(*) >= 3;
GO
```

這句在做什麼：先依類別分組、算出每組項數，只留下 `COUNT(*) >= 3` 的組。

拆解：

| 片段 | 意思 |
|---|---|
| `GROUP BY Category` | 先分組 |
| `HAVING COUNT(*) >= 3` | 再對「每一組的結果」設條件；不滿足的組整組不顯示 |
| `COUNT(*) >= 3` | 這裡可以寫聚合函式，是 `HAVING` 和 `WHERE` 最大的差別 |

### 4.2 `WHERE` vs `HAVING`（最常搞混的地方）

看這兩句，差一個字，意思差很大：

```sql
-- A：先只留 2014 年訂單，再依客戶分組算訂單數
SELECT CustomerID, COUNT(*) AS order_count
FROM dbo.Orders
WHERE OrderDate >= '2014-01-01' AND OrderDate < '2015-01-01'
GROUP BY CustomerID;
GO

-- B：先算「所有」訂單（含最近的），再只留訂單數 >= 2 的客戶
SELECT CustomerID, COUNT(*) AS order_count
FROM dbo.Orders
GROUP BY CustomerID
HAVING COUNT(*) >= 2;
GO
```

對照：

| | `WHERE` | `HAVING` |
|---|---|---|
| 過濾對象 | **列**（分組前） | **組**（分組後） |
| 可以寫聚合函式嗎 | 不行（`WHERE COUNT(*) >= 2` 是錯的） | 可以 |
| 白話 | 「先挑出哪些列要拿來算」 | 「算完之後，哪些組要留下」 |

兩者可以一起用：

```sql
SELECT CustomerID, COUNT(*) AS order_count
FROM dbo.Orders
WHERE OrderDate >= '2014-01-01' AND OrderDate < '2015-01-01'
GROUP BY CustomerID
HAVING COUNT(*) >= 2
ORDER BY order_count DESC, CustomerID;
GO
```

白話：先只留 2014 年的訂單（WHERE），依客戶分組（GROUP BY），只留訂單數至少 2 張的客戶（HAVING），最後依訂單數由多到少排（ORDER BY）。

---

## 5. 把 Day 05 的邏輯順序補完整

Day 05 學過單表的邏輯順序：`FROM → WHERE → SELECT → ORDER BY`。今天加入 `GROUP BY` 與 `HAVING` 後，完整順序是：

```text
FROM  →  WHERE  →  GROUP BY  →  HAVING  →  SELECT  →  ORDER BY
```

| 步驟 | 這一步在做什麼 | 本課對應 |
|---|---|---|
| 1. `FROM` | 決定從哪張表拿資料 | `dbo.Orders` |
| 2. `WHERE` | 先濾掉不要的**列** | 只要 2014 年 |
| 3. `GROUP BY` | 把剩下的列**分組** | 依 `CustomerID` |
| 4. `HAVING` | 濾掉不要的**組** | `COUNT(*) >= 2` |
| 5. `SELECT` | 決定每組顯示哪些欄／算出什麼數字 | `CustomerID, COUNT(*)` |
| 6. `ORDER BY` | 最後排序 | 依訂單數排 |

這也解釋了兩件事：

- 為什麼 `WHERE` 裡不能寫 `COUNT(*)`：`WHERE` 比分組早發生，那時還沒算出來。
- 為什麼 `HAVING` 裡可以寫 `COUNT(*)`：`HAVING` 在分組之後，已經有每組的數字了。

> 提醒：這是幫助理解的「邏輯」順序；資料庫引擎實際上可能用更有效率的方式執行，但結果等同這個順序。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| 以為 `COUNT(欄位)` 等於 `COUNT(*)` | 欄位有 `NULL` 時數字變少 | 數「列數」用 `COUNT(*)`；數「有填值的列」才用 `COUNT(欄位)` |
| `SELECT` 寫了沒聚合的欄位卻沒放進 `GROUP BY` | 直接語法錯誤 | 非聚合欄位放進 `GROUP BY`，或用聚合函式包起來 |
| 在 `WHERE` 裡寫 `COUNT(*) >= 2` | 語法錯誤 | 分組後的條件放 `HAVING` |
| 搞混 `HAVING` 和 `WHERE` 的對象 | 以為 `HAVING` 能過濾個別列 | 列層級條件用 `WHERE`，組層級條件用 `HAVING` |
| `AVG` 用在我想要「含 NULL 當 0」的欄位 | 平均值偏高（只算有值的列） | 先想清楚 NULL 的意義；需要時用 `COALESCE(欄, 0)`（Day 04） |

---

## 自我檢查清單

- [ ] 我會用 `COUNT(*)` 數列數，並知道 `COUNT(欄位)` 會忽略 `NULL`。
- [ ] 我會用 `SUM`、`AVG`、`MIN`、`MAX` 做簡單統計。
- [ ] 我知道 `GROUP BY` 是「先分組、再對每組聚合」。
- [ ] 我知道 `SELECT` 裡沒被聚合的欄位要放進 `GROUP BY`。
- [ ] 我能分辨 `WHERE`（濾列）和 `HAVING`（濾組）。
- [ ] 我能背出 `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY`。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-7 題。先自己寫，再對 `answers.sql`。
