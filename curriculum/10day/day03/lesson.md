# Day 03：只挑你要的資料——WHERE 條件篩選

> 先備：Day 01-02。你已經會 `SELECT 欄位 FROM 資料表`、排序和 `TOP`。
> 本課目標：用條件把不要的列濾掉，只留下你想看的資料。

## 今天學完你會什麼

- 用比較運算子（`<`、`>`、`=`、`>=`、`<=`、`<>`）篩選數值與文字。
- 用 `AND` / `OR` / `NOT` 組合條件，並知道括號有多重要。
- 用 `IN`、`BETWEEN` 寫更簡潔的條件。
- 正確寫日期範圍（用 `>=` 起日、`<` 次日）。

---

## 1. WHERE 是什麼、放在哪

`WHERE` 放在 `FROM` 後面，用來對**每一列**檢查條件，只留下條件成立的列。

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice >= 300;
GO
```

這句在做什麼：從產品表拿出名稱與單價，但只留單價大於等於 300 的產品。

拆解：

| 片段 | 意思 |
|---|---|
| `FROM dbo.Products` | 先決定從哪一張表拿資料 |
| `WHERE UnitPrice >= 300` | 對每一列檢查：單價是否 ≥ 300？ |
| `SELECT ProductName, UnitPrice` | 通過檢查的列，才拿出這兩欄 |

> 提醒：SQL 的**撰寫順序**是 `SELECT ... FROM ... WHERE ... ORDER BY`，
> 但**邏輯執行順序**是先 `FROM` → `WHERE` → `SELECT` → `ORDER BY`（Day 05 會完整整理）。

---

## 2. 比較運算子

### 2.1 數值比較

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice > 300;
GO
```

- `>` 大於、`<` 小於
- `>=` 大於等於、`<=` 小於等於
- `=` 等於
- `<>` 不等於（也可以寫 `!=`，但 `<>` 是標準寫法）

### 2.2 文字比較

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'飲料';
GO
```

這句在做什麼：找類別是「飲料」的產品。

拆解：

| 片段 | 意思 |
|---|---|
| `Category = N'飲料'` | 比較文字是否相等 |
| `N'飲料'` | `N` 代表 Unicode 字串；中文前置 `N` 是 T-SQL 的好習慣 |

常見錯誤：

- 忘了引號：`WHERE Category = 飲料` 會把「飲料」當成欄位名，報錯。
- 字串大小寫：SQL Server 的比較是否分大小寫，取決於資料庫定序；本課程的中文資料不用擔心，但不要假設所有環境都不分。

---

## 3. `AND` / `OR` / `NOT`

### 3.1 `AND`：兩個條件都要成立

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'文具' AND UnitPrice < 100;
GO
```

白話：找「文具類」**而且**「單價小於 100」的產品。

### 3.2 `OR`：任一個條件成立就好

```sql
SELECT CompanyName, City
FROM dbo.Customers
WHERE City = N'台北' OR City = N'高雄';
GO
```

白話：找城市是台北或高雄的客戶。

### 3.3 `NOT`：條件不成立

```sql
SELECT ProductName, Category
FROM dbo.Products
WHERE NOT (Category = N'飲料');
GO
```

白話：找類別不是飲料的產品。等同 `WHERE Category <> N'飲料'`。

### 3.4 括號：一定要養成習慣

`AND` 的優先權比 `OR` 高（數學裡乘法比加法先算，概念類似）。看這個例子：

```sql
-- 想找：台北的客戶，以及高雄的客戶
WHERE City = N'台北' OR City = N'高雄' AND CompanyName LIKE N'%科技%'
```

SQL 會把它理解成：

```sql
WHERE City = N'台北' OR (City = N'高雄' AND CompanyName LIKE N'%科技%')
```

也就是「台北全部 + 高雄且名字含科技」。如果你原意是「（台北或高雄）且名字含科技」，要明確寫括號：

```sql
WHERE (City = N'台北' OR City = N'高雄') AND CompanyName LIKE N'%科技%'
```

建議：**只要混用 `AND` 和 `OR`，就加括號**，就算不加也對。

---

## 4. `IN`：多值比對

```sql
SELECT CompanyName, City
FROM dbo.Customers
WHERE City IN (N'台北', N'新竹', N'高雄');
GO
```

這句在做什麼：找城市是台北、新竹或高雄的客戶。

拆解：

| 寫法 | 意思 |
|---|---|
| `City IN (...)` | `City` 等於括號裡任何一個值就成立 |
| 括號內的值 | 用逗號分開；文字要加引號，中文加 `N` |

它等同於：

```sql
WHERE City = N'台北' OR City = N'新竹' OR City = N'高雄'
```

`IN` 的好處是比較好讀，值多的時候特別明顯。

---

## 5. `BETWEEN`：範圍（含兩端）

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice BETWEEN 100 AND 300;
GO
```

白話：找單價 100 到 300 的產品，**含 100 也含 300**。

等同於：

```sql
WHERE UnitPrice >= 100 AND UnitPrice <= 300
```

常見錯誤：以為 `BETWEEN` 不含端點。它**含頭含尾**。

---

## 6. 日期範圍：用 `>=` 起日、`<` 次日

日期是新手最容易寫錯的地方。

### 6.1 推薦寫法（左閉右開）

```sql
SELECT OrderID, CustomerID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= '2014-07-01' AND OrderDate < '2015-01-01'
ORDER BY OrderDate;
GO
```

這句在做什麼：找 2014 年下半年的訂單（7/1 到 12/31）。

拆解：

| 片段 | 意思 |
|---|---|
| `>= '2014-07-01'` | 從 7 月 1 日開始（含當天） |
| `< '2015-01-01'` | 到 2015 年 1 月 1 日之前（不含） |

### 6.2 為什麼不要用 `BETWEEN '2014-07-01' AND '2014-12-31'`

看起來好像一樣，但如果欄位是 `DATETIME`（含時間），`'2014-12-31'` 代表 `2014-12-31 00:00:00`，當天下午的資料會被漏掉。

用「`< 次日`」就沒有這個問題：

```sql
WHERE OrderDate >= '2014-07-01' AND OrderDate < '2015-01-01'
```

> 本練習庫的 `OrderDate` 是 `DATE`（沒有時間），所以 `BETWEEN` 也能用。
> 但請養成「`>=` 起日、`<` 次日」的習慣，換到正式資料庫就不會踩坑。

### 6.3 不要寫死「最近 30 天」的日期

```sql
SELECT OrderID, CustomerID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= DATEADD(DAY, -30, GETDATE())
ORDER BY OrderDate;
GO
```

拆解：

| 片段 | 意思 |
|---|---|
| `GETDATE()` | 現在時間 |
| `DATEADD(DAY, -30, ...)` | 往前推 30 天 |

- 寫死 `WHERE OrderDate >= '2026-11-17'` 隔天就錯了。
- `seed.sql` 有幾筆用 `GETDATE()` 動態產生的近期訂單，就是給這類題目用的。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| `WHERE Category = 飲料` | 報錯（當成欄位名） | `WHERE Category = N'飲料'` |
| 混用 AND/OR 不加括號 | 結果和你想的不一樣 | 加括號明確分組 |
| `BETWEEN` 日期到月底 | 可能漏掉月底當天下午的資料 | 用 `< 次日` |
| 寫死「最近 N 天」 | 隔天資料就錯 | 用 `DATEADD(DAY, -N, GETDATE())` |

---

## 自我檢查清單

- [ ] 我會用比較運算子篩選數值與文字。
- [ ] 我知道中文字面值前加 `N` 的習慣。
- [ ] 我會用 `AND` / `OR` / `NOT`，並知道要加括號。
- [ ] 我會用 `IN` 和 `BETWEEN`。
- [ ] 我知道日期範圍要用 `>=` 起日、`<` 次日。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-6 題。先自己寫，再對 `answers.sql`。
