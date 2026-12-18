# Day 02：把查詢結果整理好——欄位、別名、排序、TOP

> 先備：Day 01。你已經會 `SELECT 欄位 FROM 資料表;` 並知道 `GO` 是什麼。
> 本課目標：讓查詢結果「好讀、好懂、有順序」，並會取前幾筆。

## 今天學完你會什麼

- 用別名把結果欄位改成好懂的名字。
- 在 `SELECT` 裡做簡單計算（例如小計）。
- 用註解說明你的 SQL，或暫時停用某一行。
- 用 `ORDER BY` 排序，用 `TOP` 取前幾筆。

---

## 1. 選欄位：只拿你需要的

Day 01 說過，正式查詢不要輕易 `SELECT *`。本課全部用明確欄位。

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products;
GO
```

拆解：

| 片段 | 意思 |
|---|---|
| `SELECT ProductName, UnitPrice` | 只拿這兩欄；順序照寫的順序 |
| `FROM dbo.Products` | 從產品表拿 |

---

## 2. 別名 `AS`：改結果的欄位標題

### 2.1 這句在做什麼

原本欄位名是英文（`ProductName`），你想讓結果看起來是 `product_name`。這只改「結果的標題」，**不會改資料表本身的欄位名**。

```sql
SELECT ProductName AS product_name, UnitPrice AS unit_price
FROM dbo.Products;
GO
```

拆解：

| 片段 | 意思 |
|---|---|
| `ProductName AS product_name` | 把結果中的 `ProductName` 欄位標題改成 `product_name` |
| `UnitPrice AS unit_price` | 同理 |
| `AS` | 可以省略（`ProductName product_name` 也可以），但寫出來比較清楚 |

結果（示意）：

```text
product_name   unit_price
------------   ----------
鐵觀音茶葉      350.00
柳橙汁           45.00
...
```

### 2.2 為什麼需要別名

- 計算出來的欄位（`Quantity * UnitPrice`）本來沒有名字，一定要給它一個。
- 欄位名太長或不易懂時，改短一點。
- 日後用 C# 讀取結果時，可以照別名抓欄位（Day 10 會提到）。

常見錯誤：

- 以為 `AS` 會改到資料表：**不會**。它只影響這一次查詢的結果。
- 別名含空格或中文時要加中括號或引號：`AS [產品名稱]`（本課程先用英文別名，簡單為主）。

---

## 3. 在 `SELECT` 裡做計算

`SELECT` 不只是「搬欄位」，也可以做加減乘除。

### 3.1 算小計

```sql
SELECT OrderID, Quantity, UnitPrice,
	Quantity * UnitPrice AS LineTotal
FROM dbo.OrderDetails;
GO
```

這句在做什麼：把每一筆明細的「數量 × 單價」算出來，命名為 `LineTotal`。

拆解：

| 片段 | 意思 |
|---|---|
| `OrderID, Quantity, UnitPrice` | 先列出原本的三個欄位 |
| `Quantity * UnitPrice` | 乘法運算 |
| `AS LineTotal` | 給計算結果一個名字；沒有名字的欄位很難讀 |

結果（示意）：

```text
OrderID  Quantity  UnitPrice  LineTotal
-------  --------  ---------  ---------
1        2         320.00     640.00
1        10        30.00      300.00
...
```

### 3.2 加、減、除也一樣

```sql
SELECT ProductName, UnitPrice, UnitPrice + 100 AS PriceAfterRaise
FROM dbo.Products;
GO
```

白話：把每個產品單價加 100，當成「調價後價格」顯示。

### 3.3 先埋一個坑：字串串接遇到 `NULL`

```sql
SELECT CompanyName + N'（' + Phone + N'）' AS info
FROM dbo.Customers;
GO
```

白話：把公司名和電話合成「公司名（電話）」。

但有些客戶沒留電話（`Phone` 是 `NULL`）。在 T-SQL 裡，**任何東西和 `NULL` 用 `+` 相加，結果都是 `NULL`**，所以那些列會整欄變成空白（`NULL`）。

- 這是 SQL 新手最常踩的坑之一。
- Day 04 會用 `COALESCE` 解決它；今天先知道有這個現象。

---

## 4. 註解：寫給人看的說明

### 4.1 單行註解 `--`

```sql
-- 列出產品名稱與單價
SELECT ProductName, UnitPrice
FROM dbo.Products;
GO
```

- `--` 後面到行尾都是註解，伺服器不會執行。
- 常用在 SQL 上方寫「這段在做什麼」。

也可以寫在行尾：

```sql
SELECT ProductName, -- 只要名稱
	UnitPrice       -- 與單價
FROM dbo.Products;
GO
```

### 4.2 多行註解 `/* ... */`

```sql
/* 這是一段比較長的說明：
	 開始與結束都要有符號 */
SELECT ProductName
FROM dbo.Products;
GO
```

### 4.3 常見用途

- 說明這段 SQL 的目的。
- 暫時停用某一行（在前面加 `--`），除錯時很好用。

---

## 5. `ORDER BY`：排序

### 5.1 基本用法

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC;
GO
```

這句在做什麼：列出產品，依單價由高到低排序。

拆解：

| 片段 | 意思 |
|---|---|
| `ORDER BY UnitPrice` | 依 `UnitPrice` 排序 |
| `DESC` | 由大到小（降冪） |
| `ASC` | 由小到大（升冪），是預設值，可省略 |

如果寫 `ORDER BY UnitPrice`，等同 `ORDER BY UnitPrice ASC`。

### 5.2 多欄排序：同價時再比第二個欄位

```sql
SELECT ProductName, Category, UnitPrice
FROM dbo.Products
ORDER BY Category ASC, UnitPrice DESC;
GO
```

白話：先依類別 alphabetical 排（升冪），同一類裡再依單價由高到低排。

拆解：

- `ORDER BY` 後可以接多欄，用逗號分開。
- 排序優先順序從左到右：`Category` 先，同值才比 `UnitPrice`。

### 5.3 排序可以用沒出現在 `SELECT` 的欄位

```sql
SELECT ProductName
FROM dbo.Products
ORDER BY UnitPrice DESC;
GO
```

- 結果只顯示 `ProductName`，但排序依據是 `UnitPrice`。
- T-SQL 允許這樣做：`ORDER BY` 可以使用資料表裡的欄位，即使沒被選出來。

### 5.4 NULL 的排序位置（先記結論）

- `ASC` 時，`NULL` 排最前面。
- `DESC` 時，`NULL` 排最後面。

Day 04 會把 `NULL` 的觀念完整講清楚。

### 5.5 常見錯誤

- 以為 `ORDER BY` 會改資料表順序：**不會**，它只改這一次結果的呈現順序。
- 忘了寫排序就以為有順序：沒有 `ORDER BY`，SQL Server 不保證回傳順序。

---

## 6. `TOP`：取前幾筆

### 6.1 基本用法

```sql
SELECT TOP 5 ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC;
GO
```

這句在做什麼：依單價由高到低排，取前 5 名。

拆解：

| 片段 | 意思 |
|---|---|
| `TOP 5` | 取前 5 列 |
| `ORDER BY UnitPrice DESC` | 先排序，才有「前 5 名」的意義 |

**重要**：`TOP` 沒有搭配 `ORDER BY` 時，「取到哪 5 筆」是不保證的。想要「最貴的 5 個」一定要寫 `ORDER BY`。

### 6.2 取前百分比

```sql
SELECT TOP 50 PERCENT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC;
GO
```

產品共 12 筆，取前 50% 就是前 6 筆。

### 6.3 `TOP` 的 sibling：`WITH TIES`

`WITH TIES` 的重點是：**不要在「並列」的地方硬切斷**。

先看一般的 `TOP`：

- `TOP N` 會先依 `ORDER BY` 排好，再只拿前 `N` 筆，拿滿就停。

加上 `WITH TIES` 後：

- `TOP N WITH TIES` 也是先拿前 `N` 筆。
- 但拿到第 `N` 筆之後，會再往下看：後面的資料如果在 `ORDER BY` 欄位上的值，跟第 `N` 筆**一樣**（並列 / tie），就一起帶上。
- 一直到值不一樣才停，所以結果可能會**超過 N 筆**。

> 判斷「並列」的依據是 `ORDER BY` 的欄位值，不是整列內容都相同。  
> `WITH TIES` 要搭配 `ORDER BY` 才有意義（SQL Server 使用 `WITH TIES` 時需要 `ORDER BY`）。

用一個最直覺的例子（依分數由高到低）：

| Name  | Score |
|-------|------:|
| Alice | 90    |
| Bob   | 90    |
| Carol | 80    |

```sql
SELECT TOP 1 Name, Score
FROM dbo.Scores
ORDER BY Score DESC;
-- 結果：Alice（只有 1 筆）

SELECT TOP 1 WITH TIES Name, Score
FROM dbo.Scores
ORDER BY Score DESC;
-- 結果：Alice、Bob（2 筆，因為 Bob 的 90 和第 1 名並列）
-- Carol 是 80，不並列，不會被帶進來
```

回到課文的例子：

```sql
SELECT TOP 1 WITH TIES ProductName, Category
FROM dbo.Products
ORDER BY Category;
GO
```

這裡排序依據是 `Category`（類別）：

- `TOP 1`：只拿排序後的第 1 筆產品。
- `TOP 1 WITH TIES`：拿到第 1 筆後，繼續把 `Category` 跟第 1 筆相同的產品都帶上。

因為同一個類別的產品，`Category` 值都一樣，所以會把**第一個類別的整組產品**都拿出來。這就是「與第 1 名同組」的意思——這裡的「同組」指的是 `ORDER BY` 的值相同（同一個 Category）。

（`seed.sql` 裡每個類別各有 3 筆產品，所以這個查詢會回傳 3 筆，而不是 1 筆。）

> 這是 SQL Server 既有語法（2014 可用），不是新功能。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| `SELECT ProductName product_name` 少了逗號 | `product_name` 被當成別名，不是第二個欄位 | 欄位間加逗號 |
| `TOP 5` 沒寫 `ORDER BY` | 取到哪 5 筆不保證 | 補 `ORDER BY` |
| 以為 `AS` 改了資料表 | 下次查詢還是原欄名 | 記得別名只影響結果 |
| `+` 串接遇到 `NULL` | 整欄變 `NULL` | Day 04 用 `COALESCE` |

---

## 自我檢查清單

- [ ] 我會用 `AS` 改結果欄位標題。
- [ ] 我會在 `SELECT` 做簡單計算並給結果一個別名。
- [ ] 我會用 `--` 和 `/* ... */` 寫註解。
- [ ] 我會用 `ORDER BY` 做單欄/多欄排序，並知道 `ASC` 是預設。
- [ ] 我知道 `TOP` 要搭配 `ORDER BY` 才有「前幾名」的意義。
- [ ] 我知道 `+` 遇到 `NULL` 會讓整欄變 `NULL`。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-6 題。先自己寫，再對 `answers.sql`。
