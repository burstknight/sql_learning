# Day 04：NULL 與文字比對

> 先備：Day 01-03。你已經會 `SELECT`、`WHERE`、`ORDER BY`。
> 本課目標：看懂「空值」NULL，避免最常見的查詢錯誤；會用 LIKE 做文字模糊比對。

## 今天學完你會什麼

- 知道 `NULL` 是「未知/沒有值」，不是 0、不是空字串。
- 會用 `IS NULL` / `IS NOT NULL` 正確判斷空值。
- 會用 `COALESCE` 把 `NULL` 換成替代文字。
- 會用 `LIKE` 做模糊比對（`%`、`_`）。
- 會用 `DISTINCT` 去掉重複結果。

---

## 1. NULL 是什麼

`NULL` 代表「不知道」或「沒有填」。
它**不是**：

- 不是 `0`
- 不是空字串 `''`
- 不是 `N'未提供'`

在我們的練習資料裡：

- `Customers.Phone` 有些是 `NULL`（沒留電話）
- `Customers.ContactName` 有些是 `NULL`
- `Orders.ShipFee` 有些是 `NULL`

---

## 2. 為什麼 `= NULL` 查不到

這是 SQL 新手第一名常見錯誤。

### 錯誤寫法

```sql
SELECT CompanyName, Phone
FROM dbo.Customers
WHERE Phone = NULL;
GO
```

結果：0 列（但資料裡明明有沒電話的客戶）。

### 為什麼

`NULL` 代表「未知」。拿「未知」去跟「未知」比，SQL 不會說 TRUE，也不會說 FALSE，而是說 **UNKNOWN（未知）**。

`WHERE` 只會留下結果是 **TRUE** 的列；UNKNOWN 會被濾掉。

### 正確寫法

```sql
SELECT CompanyName, ContactName, Phone
FROM dbo.Customers
WHERE Phone IS NULL;
GO
```

這句在做什麼：找 `Phone` 是 NULL（沒留電話）的客戶。

```sql
SELECT CompanyName, ContactName, Phone
FROM dbo.Customers
WHERE Phone IS NOT NULL;
GO
```

這句在做什麼：找有留電話的客戶。

規則：

| 寫法 | 可不可以 |
|---|---|
| `Phone IS NULL` | 可以 |
| `Phone IS NOT NULL` | 可以 |
| `Phone = NULL` | 不行（永遠查不到） |
| `Phone <> NULL` | 不行（也查不到） |

---

## 3. NULL 會「吃掉」計算結果

### 3.1 字串串接

```sql
SELECT CompanyName + N'（' + Phone + N'）' AS info
FROM dbo.Customers;
GO
```

這句想做：把公司名和電話合成一欄。

實際結果：沒電話的客戶，`info` 會變成 `NULL`。

原因：`Phone` 是 `NULL` 時，`N'（' + NULL + N'）'` 整段變成 `NULL`。在 T-SQL 裡，字串用 `+` 串接時，只要其中一段是 `NULL`，整個結果就是 `NULL`。

### 3.2 用 `COALESCE` 補救

```sql
SELECT CompanyName + N'（' + COALESCE(Phone, N'未提供') + N'）' AS info
FROM dbo.Customers;
GO
```

拆解：

| 片段 | 意思 |
|---|---|
| `COALESCE(Phone, N'未提供')` | 如果 `Phone` 不是 NULL，就用 `Phone`；如果是 NULL，就用 `N'未提供'` |
| 外面的 `+` | 把公司名、括號、電話/替代文字接起來 |

結果（示意）：

```text
info
------------------------
阿里巴巴貿易（02-2345-6789）
晨光文具（未提供）
新竹生技（未提供）
...
```

`COALESCE` 可以放多個值：`COALESCE(a, b, c)` 會回傳第一個不是 NULL 的值。

---

## 4. `LIKE`：文字模糊比對

當你不知道完整文字，只知道「開頭是…」「裡面有…」時，用 `LIKE`。

### 4.1 `%`：任意長度（含 0 個字）

```sql
SELECT ProductName
FROM dbo.Products
WHERE ProductName LIKE N'進口%';
GO
```

這句在做什麼：找產品名稱「開頭是 進口」的產品。

- `'進口%'`：`進口` 後面可以接任何文字（也可以沒有）。
- 結果：`進口耳機`。

再看一個：

```sql
SELECT ProductName
FROM dbo.Products
WHERE ProductName LIKE N'%耳機%';
GO
```

- `'%耳機%'`：耳機前後都可以有任何文字。
- 意思是「名稱裡面有 耳機 就算」。

對照：

| 模式 | 意思 | 會配到 | 不會配到 |
|---|---|---|---|
| `N'進口%'` | 以「進口」開頭 | 進口耳機 | 國產進口貨 |
| `N'%耳機%'` | 任何位置包含「耳機」 | 進口耳機、耳機線 | 鍵盤 |
| `N'%筆'` | 以「筆」結尾 | 圓珠筆 | 筆記本 |

### 4.2 `_`：剛好一個字元

```sql
SELECT ProductName
FROM dbo.Products
WHERE ProductName LIKE N'__筆';
GO
```

- `_` 代表「剛好 1 個字元」。
- `__筆` 代表「兩個任意字 + 筆」= 總共 3 個字，最後一個是筆。
- 會配到：`圓珠筆`（3 個字）。

### 4.3 常見錯誤

- `%` 放最前面（`'%耳機%'`）雖然方便，但資料很多時會比較慢（Day 10 會提到索引概念）。
- 想找字面上的 `%` 或 `_` 字元本身，需要 `ESCAPE`（本課先知道有這件事即可）。

---

## 5. `DISTINCT`：去掉重複列

```sql
SELECT DISTINCT City
FROM dbo.Customers;
GO
```

這句在做什麼：列出客戶所在城市，每個城市只出現一次。

沒有 `DISTINCT` 時，同一個城市會重複出現（因為有多個客戶在同城市）。

```sql
SELECT DISTINCT ProductID
FROM dbo.OrderDetails;
GO
```

白話：訂單明細裡「曾經被買過的產品編號」有哪些（同一產品可能出現在很多訂單，不重複列）。

注意：

- `DISTINCT` 作用在「整個 SELECT 出來的欄位組合」。
- 如果寫 `SELECT DISTINCT City, CompanyName`，只有城市和公司名都一樣才算重複。

---

## 6. `N'...'` 再提醒一次

中文字串前面加 `N`：

```sql
WHERE City = N'台北'
WHERE ProductName LIKE N'%耳機%'
```

`N` 代表 Unicode（National）。`NVARCHAR` / `NCHAR` 欄位搭配 `N'...'` 最安全，避免中文亂碼或比對問題。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| `WHERE Phone = NULL` | 永遠查不到 | `WHERE Phone IS NULL` |
| `Phone + '...'` 遇到 NULL | 整欄變 NULL | 用 `COALESCE(Phone, N'...')` |
| `LIKE '進口'`（沒 `%`） | 只配到完全等於「進口」的值 | 要模糊比對就加 `%` |
| 把 NULL 當成空字串 | 漏資料 | 用 `IS NULL` 判斷 |

---

## 自我檢查清單

- [ ] 我知道 NULL 代表未知，不是 0 也不是空字串。
- [ ] 我會用 `IS NULL` / `IS NOT NULL`。
- [ ] 我知道為什麼 `= NULL` 查不到。
- [ ] 我會用 `COALESCE` 處理 NULL。
- [ ] 我會用 `LIKE` 的 `%` 和 `_`。
- [ ] 我會用 `DISTINCT` 去掉重複結果。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-7 題。先自己寫，再對 `answers.sql`。
