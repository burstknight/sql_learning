# Day 07：把多張表串起來——外鍵與 JOIN

> 先備：Day 01-06。你已經會 `SELECT`、`WHERE`、`NULL`/`IS NULL`、 Day 02 的別名與計算、Day 05 的邏輯順序、Day 06 的 `GROUP BY`/`HAVING`；Day 01 介紹過「主鍵」與 6 張練習表。
> 本課目標：一次從兩張（或三張）表取資料，並看懂為什麼要「串表」。

## 今天學完你會什麼

- 知道什麼是「外鍵」，以及它怎麼把兩張表連起來。
- 用 `INNER JOIN` 合併「兩邊都配得到」的資料。
- 用 `LEFT JOIN` 保留左邊全部資料，並找出「沒有對應資料」的列。
- 串起三張表，避開同名欄位、列數暴增與 `ON` / `WHERE` 混用等常見坑。

---

## 1. 為什麼不能永遠只查一張表

Day 01 看過練習資料庫的 6 張表：

| 資料表 | 裝什麼 |
|---|---|
| `dbo.Customers` | 客戶（公司名、聯絡人、城市…） |
| `dbo.Orders` | 訂單（誰買的、誰接的、哪天） |
| `dbo.OrderDetails` | 訂單明細（一張訂單買了哪些產品） |
| `dbo.Products` | 產品（名稱、類別、單價…） |
| `dbo.Employees` | 員工 |
| `dbo.Departments` | 部門 |

打開 `Orders` 會發現：它只有 `CustomerID`（客戶編號），**沒有公司名稱**；公司名稱放在 `Customers`。這是資料庫常見的設計：同一份客戶資料只存一次，訂單裡只記「是哪一位客戶」，避免每下一張訂單就重複寫一次公司名。

所以當你想看「每張訂單＋客戶公司名稱」，就必須把 `Orders` 和 `Customers` **串起來**。這個動作就是 **JOIN（合併／關聯）**。

### 先補一個 Day 01 沒講的名詞：外鍵

| 名詞 | 白話意思 | 本練習庫的例子 |
|---|---|---|
| 主鍵（Primary Key） | 一張表裡用來唯一辨識每一列的編號（Day 01） | `Customers.CustomerID`、`Orders.OrderID` |
| **外鍵（Foreign Key）** | 一個欄位，存的是「**另一張表的主鍵**」，用來指向那一列的資料 | `Orders.CustomerID` 指向 `Customers.CustomerID`；`OrderDetails.ProductID` 指向 `Products.ProductID` |

看 `seed.sql` 的定義就更清楚：

```sql
CustomerID INT NOT NULL REFERENCES dbo.Customers(CustomerID)
```

`REFERENCES dbo.Customers(CustomerID)` 的意思是：`Orders.CustomerID` 的值必須能在 `Customers.CustomerID` 裡找到對應。這就像訂單上寫「客戶編號 1」，翻一下客戶名冊就知道是「阿里巴巴貿易」。

> 複習 Day 01：`dbo.Customers`、`dbo.Orders` 前面的 `dbo` 是 schema（命名空間），不是資料表名字的一部分。

---

## 2. `INNER JOIN`：兩邊都配得到才留下

### 2.1 先看完整例子

```sql
SELECT
	o.OrderID,
	c.CompanyName,
	o.OrderDate
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE o.OrderDate < '2015-01-01'
ORDER BY o.OrderID;
GO
```

### 2.2 這句在做什麼（白話）

拿每一張 2014 年的訂單，用訂單上的 `CustomerID` 去 `Customers` 找到同一編號的客戶，把「訂單編號、公司名稱、訂單日期」排在一起顯示。

### 2.3 逐段拆解

| 片段 | 意思 |
|---|---|
| `FROM dbo.Orders AS o` | 先決定主表是訂單；`AS o` 是表的別名，後面用 `o.` 代表這張表（Day 02 學過 `AS`，只是現在加在表上） |
| `INNER JOIN dbo.Customers AS c` | 要再合進客戶表，簡稱 `c` |
| `ON o.CustomerID = c.CustomerID` | **配對規則**：訂單的 `CustomerID` 等於客戶的 `CustomerID` 時，才算同一組 |
| `WHERE o.OrderDate < '2015-01-01'` | 只留 2014 年訂單（Day 03 的左閉右開寫法，避免動態日期干擾預期值） |
| `o.OrderID`、`c.CompanyName` | 用 `別名.欄位` 明確說是哪張表的欄位 |

結果（前幾列示意）：

| OrderID | CompanyName | OrderDate |
|---:|---|---|
| 1 | 阿里巴巴貿易 | 2014-01-15 |
| 2 | 貝塔科技 | 2014-02-20 |
| 3 | 藍鵡食品 | 2014-03-08 |

### 2.4 `INNER` 的關鍵：配不到就消失

`INNER JOIN` 只保留**兩邊都找得到對應**的組合。

例如把 `Orders` 和 `Employees` 用 `ON o.EmployeeID = e.EmployeeID` 串起來：2014 年 16 張訂單裡，有 2 張的 `EmployeeID` 是 `NULL`（接單員工已離職），這兩張在 `Employees` 找不到對應，結果只會剩 **14 列**。

> 教室裡最常聽到的錯誤：「我的訂單怎麼變少了？」——八成是用了 `INNER JOIN`，把配不到的列默默丟掉了。

### 2.5 常見錯誤

| 錯誤 | 會發生什麼 | 正確做 |
|---|---|---|
| 忘了寫 `ON` | 兩張表每一列互相配對，列數暴增（例如 16 × 12 = 192 列） | 一定要寫配對規則 `ON 左表.鍵 = 右表.鍵` |
| `ON` 的欄位寫錯（例如拿 `OrderID` 配 `CustomerID`） | 配不到，結果 0 列或亂配 | 對照 `seed.sql`，用「外鍵 = 對方主鍵」 |
| 兩張表都有同名欄位卻只寫 `OrderID` | 報錯「不明確的資料行名稱」 | 一律加表別名：`o.OrderID`、`od.OrderID` |

---

## 3. `LEFT JOIN`：左邊全部留，右邊配不到補 `NULL`

### 3.1 這句在做什麼

`INNER JOIN` 會把配不到的列丟掉。但我們常常反而想找「**沒有對應資料**」的那一邊，例如「哪些客戶從來沒下過單？」

這時把 `INNER` 換成 `LEFT`：

```sql
SELECT
	c.CustomerID,
	c.CompanyName,
	o.OrderID
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
	ON c.CustomerID = o.CustomerID
ORDER BY c.CustomerID, o.OrderID;
GO
```

白話：**左邊（`Customers`）全部保留**；右邊（`Orders`）找得到就填上 `OrderID`，找不到就補 `NULL`。

拆開看：

- `LEFT` 指的是「**保留左表**」（`FROM` 後面那一張），不是「左邊的欄位」。
- 配不到時，右表的所有欄位都是 `NULL`，不是 0、不是空白（複習 Day 04）。

### 3.2 找出「沒有對應資料」的標準寫法

接續上面結果：沒下過單的客戶，他的 `o.OrderID` 會是 `NULL`。所以：

```sql
SELECT c.CompanyName, c.City
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
	ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL
ORDER BY c.CustomerID;
GO
```

結果：`新竹生技`、`高雄運通`（`seed.sql` 刻意留的兩家未下單客戶）。

拆解：

| 片段 | 意思 |
|---|---|
| `LEFT JOIN ... ON ...` | 先保留全部客戶，能配到訂單就配 |
| `WHERE o.OrderID IS NULL` | 只留「右邊完全沒配到」的客戶；用 Day 04 的 `IS NULL`，不能寫 `= NULL` |

> 這是實務上非常常用的句型：**`LEFT JOIN` + 右表主鍵 `IS NULL` = 找「沒有…的」**（沒下單的客戶、沒有部門的員工、沒被買過的產品…）。

### 3.3 最常踩的坑：把右表的條件放進 `WHERE`

想找「2014 年沒下單的客戶」，很多人會直覺這樣寫：

```sql
-- ❌ 錯誤示範：想找 2014 年沒下單的客戶
SELECT c.CompanyName
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
	ON c.CustomerID = o.CustomerID
WHERE o.OrderDate < '2015-01-01'
	AND o.OrderID IS NULL;
GO
```

結果是 **0 列**！為什麼？

`WHERE o.OrderDate < '2015-01-01'` 是在 JOIN **之後**對每一列檢查；沒配到訂單的客戶，`o.OrderDate` 是 `NULL`，`NULL < '2015-01-01'` 的結果是 UNKNOWN（Day 04），所以被濾掉了。等不到 `o.OrderID IS NULL` 判斷，列就已經不見了。

要把「只配 2014 年的訂單」寫在 `ON` 裡：

```sql
-- ✅ 正確：先限定要配對的右表資料，再保留沒配到的左表
SELECT c.CompanyName
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
	ON c.CustomerID = o.CustomerID
	AND o.OrderDate < '2015-01-01'
WHERE o.OrderID IS NULL
ORDER BY c.CustomerID;
GO
```

對照記法：

| 條件放哪 | 意思 |
|---|---|
| 放 `ON` | 「要拿什麼去跟左表配對」；配不到的左表列仍會保留 |
| 放 `WHERE` | 「JOIN 完之後，哪些列要留下」；可能把 `NULL` 補的列濾掉 |

---

## 4. 串三張表：明細 → 訂單 → 產品

現實問題常需要三張以上。例如「列出每筆訂單明細買了什麼產品、數量多少、成交金額多少」：

```sql
SELECT
	o.OrderID,
	p.ProductName,
	od.Quantity,
	od.UnitPrice AS DealPrice,
	od.Quantity * od.UnitPrice AS LineTotal
FROM dbo.Orders AS o
INNER JOIN dbo.OrderDetails AS od
	ON o.OrderID = od.OrderID
INNER JOIN dbo.Products AS p
	ON od.ProductID = p.ProductID
WHERE o.OrderDate < '2015-01-01'
ORDER BY o.OrderID, od.OrderDetailID;
GO
```

逐段拆解：

1. 從 `Orders`（`o`）出發，用 `o.OrderID = od.OrderID` 找到這張訂單的所有明細（`od`）。
2. 再用 `od.ProductID = p.ProductID` 找到每筆明細對應的產品名稱（`p`）。
3. `od.Quantity * od.UnitPrice` 是 Day 02 學過的計算，取名 `LineTotal`。

**重要提醒**：`OrderDetails.UnitPrice` 是**當時的成交價**，刻意不同於 `Products.UnitPrice`（目前定價，`seed.sql:70` 有註解）。算訂單金額一定要用明細上的 `od.UnitPrice`，不能用 `p.UnitPrice`。

> 一個提醒：一張訂單可以有多筆明細，所以 JOIN 之後，同一個 `OrderID` 會出現好幾列——這是正常的「一對多」，不是資料重複。也因為列數會變多，Day 06 的 `COUNT(*)` 在 JOIN 後數的是「合併後列的筆數」，不一定是「訂單張數」，要看清楚你數的是哪一層。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| 只寫 `JOIN` 沒想清楚是 `INNER` 還是 `LEFT` | 配不到的資料被丟掉或莫名多出 NULL 列 | `JOIN` 等同 `INNER JOIN`；要保留左表就明寫 `LEFT JOIN` |
| `LEFT JOIN` 的右表條件放在 `WHERE` | 等於把沒配到的列刪掉，變回 `INNER JOIN` 效果 | 右表篩選放 `ON`，左表篩選才放 `WHERE` |
| 忘了 `ON` | 兩表列數相乘，結果暴增 | 每次 JOIN 立刻寫 `ON` |
| 多用一張表卻沒加表別名 | 同名欄位報「不明確的資料行名稱」 | `FROM ... AS o`、`JOIN ... AS c`，欄位一律 `o.`/`c.` |
| 用 `Products.UnitPrice` 算歷史訂單金額 | 金額與當時成交價不符 | 用 `OrderDetails.UnitPrice` |

---

## 自我檢查清單

- [ ] 我能說出主鍵和外鍵的差別，並指出 `Orders.CustomerID` 指向哪裡。
- [ ] 我會用 `INNER JOIN ... ON ...` 合併兩張表。
- [ ] 我知道 `LEFT JOIN` 保留哪一邊，以及配不到時會補 `NULL`。
- [ ] 我會用 `LEFT JOIN ... WHERE 右表主鍵 IS NULL` 找「沒有對應資料」的列。
- [ ] 我知道 `LEFT JOIN` 的右表條件要放 `ON`，不是 `WHERE`。
- [ ] 我會串三張表，並知道算訂單金額要用 `OrderDetails.UnitPrice`。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-7 題。先自己寫，再對 `answers.sql`。
