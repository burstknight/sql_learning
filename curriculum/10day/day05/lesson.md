# Day 05：查詢順序、分頁（OFFSET/FETCH）與 T-SQL 差異

> 先備：Day 01-04。你已經會 `SELECT`、`WHERE`、`ORDER BY`、`TOP`、`NULL`、`LIKE`。
> 本課目標：看懂一個完整查詢的執行順序，學會分頁，並知道從 SQLite 到 T-SQL 常見的不同。

## 今天學完你會什麼

- 知道 SQL 撰寫順序和「邏輯執行順序」不一樣。
- 看懂並寫出 `OFFSET ... FETCH ...` 分頁查詢（含逐段拆解）。
- 知道 `TOP` 和 `OFFSET/FETCH` 的差別與適用情境。
- 認識常見 SQLite → T-SQL 差異，避免換環境時踩坑。

---

## 1. 一個查詢的邏輯執行順序

你寫 SQL 時通常是這個順序：

```sql
SELECT ...
FROM ...
WHERE ...
ORDER BY ...;
```

但 SQL Server 在「理解」它時，邏輯上大致是這樣：

```text
FROM  →  WHERE  →  SELECT  →  ORDER BY
```

白話：

1. **FROM**：先決定要從哪張表拿資料。
2. **WHERE**：先把不符合條件的列濾掉。
3. **SELECT**：再決定要顯示哪些欄位 / 要不要算欄位。
4. **ORDER BY**：最後才把結果排順序。

為什麼這很有用？

- 你會知道 `WHERE` 不能直接用 `SELECT` 裡才取的別名（因為 WHERE 比 SELECT 先發生）。
- 你會知道排序是最後做的，所以 `ORDER BY` 可以用 SELECT 的別名（在很多情況下可讀性更好）。

> 這是「邏輯」順序，方便你理解；實際上資料庫引擎可能用更快的方式執行，但結果要等同這個邏輯。

---

## 2. 你已經會的分頁前身：`TOP`

```sql
SELECT TOP 5 ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC;
GO
```

這句意思：先按單價由高到低排，取前 5 筆。

`TOP` 很適合「只要前 N 名」。但如果你要第 2 頁（第 6~10 名）呢？`TOP` 就不夠直接了。

這時候用 `OFFSET/FETCH`。

---

## 3. `OFFSET/FETCH`：分頁標準寫法（重點）

### 3.1 先看完整例子

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
GO
```

### 3.2 這句在做什麼（白話）

把產品依單價從高到低排好後，**跳過 0 筆**，再**拿接下來的 5 筆**。

因為跳過 0 筆，所以就是前 5 筆（第 1 名到第 5 名）。

### 3.3 逐段拆解

```sql
SELECT ProductName, UnitPrice          -- 1) 要顯示哪些欄位
FROM dbo.Products                      -- 2) 從哪張表拿資料
ORDER BY UnitPrice DESC                -- 3) 先按單價由高到低排好順序
OFFSET 0 ROWS                          -- 4) 從排好的結果跳過 0 列
FETCH NEXT 5 ROWS ONLY;                -- 5) 再往後拿 5 列
```

| 片段 | 意思 | 新手常見疑問 |
|---|---|---|
| `ORDER BY UnitPrice DESC` | 先定順序 | 為什麼一定要有？因為「跳過幾筆」必須先知道順序，沒順序就沒有穩定的第幾筆 |
| `OFFSET 0 ROWS` | 跳過 0 列 | `OFFSET` = 跳過；`ROWS` 也可寫 `ROW` |
| `FETCH NEXT 5 ROWS ONLY` | 取接下來 5 列 | `FETCH` = 取；`NEXT` 也可寫 `FIRST` |
| `ONLY` | 固定寫法 | 這裡就是語法的一部分，要寫 |

### 3.4 為什麼一定要有 `ORDER BY`

`OFFSET/FETCH` 前面**必須**有 `ORDER BY`，少了會直接語法錯誤。

原因很直覺：資料表本身沒有保證固定順序。你不先排好，就沒辦法定義「前 5 筆」或「跳過 5 筆」。

對照：

| 寫法 | 沒有 `ORDER BY` 會怎樣 |
|---|---|
| `TOP 5` | 語法可過，但拿到哪 5 筆不保證 |
| `OFFSET ... FETCH ...` | 直接語法錯誤 |

### 3.5 分頁怎麼算

假設每頁顯示 5 筆：

| 頁碼 | 要看到哪幾名 | SQL |
|---|---|---|
| 第 1 頁 | 第 1~5 名 | `OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY` |
| 第 2 頁 | 第 6~10 名 | `OFFSET 5 ROWS FETCH NEXT 5 ROWS ONLY` |
| 第 3 頁 | 第 11~15 名 | `OFFSET 10 ROWS FETCH NEXT 5 ROWS ONLY` |

規律：

```text
OFFSET (頁碼 - 1) * 每頁筆數 ROWS FETCH NEXT 每頁筆數 ROWS ONLY
```

例如第 2 頁、每頁 5 筆：

- 跳過 `(2 - 1) * 5 = 5` 筆
- 再拿 5 筆

### 3.6 完整分頁例子

第 1 頁（最貴的 1~5 名）：

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
GO
```

第 2 頁（最貴的 6~10 名）：

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC
OFFSET 5 ROWS FETCH NEXT 5 ROWS ONLY;
GO
```

### 3.7 常見錯誤

| 錯誤 | 會發生什麼 | 正確觀念 |
|---|---|---|
| 忘了 `ORDER BY` | 語法錯誤 | `OFFSET/FETCH` 一定要先排序 |
| 以為 `OFFSET 5` 是「拿到第 5 筆」 | 結果錯一頁 | `OFFSET 5` 是「跳過 5 筆」 |
| 以為只有 2016+ 才有 | 不敢用 | SQL Server 2012 起就有，2014 可用 |
| 排序欄位有重複值但沒加第二排序欄位 | 同值資料頁與頁之間順序可能不穩 | 需要穩定分頁時，加第二排序欄位（例如 `ORDER BY UnitPrice DESC, ProductID ASC`） |

最後一點很重要：如果單價相同，資料庫不保證哪一筆先出現。正式分頁常會加上唯一欄位當第二排序：

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC, ProductID ASC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
GO
```

---

## 4. `TOP` vs `OFFSET/FETCH`

| 需求 | 用什麼 | 例子 |
|---|---|---|
| 只要前 N 筆 | `TOP N` | 前 5 名產品 |
| 要分頁（第 N 頁） | `OFFSET/FETCH` | 第 2 頁，每頁 5 筆 |
| 要「含並列」 | `TOP N WITH TIES` | 前 3 名含同分 |

兩者都要搭配 `ORDER BY` 才有明確意義。

---

## 5. SQLite → T-SQL 常見差異（零基礎也要知道）

你之後可能會看到網路上 SQLite / MySQL / PostgreSQL 的範例。這張表幫你轉成 SQL Server（T-SQL）。

| 常見寫法（其他資料庫） | SQL Server（T-SQL） | 說明 |
|---|---|---|
| `LIMIT 5 OFFSET 0` | `ORDER BY ... OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY` | SQL Server 寫法比較長，但意思一樣 |
| `LIMIT 5` | `TOP 5`（簡單）或 `OFFSET/FETCH`（分頁） | SQL Server 沒有 `LIMIT` |
| 字串接起來用 `a \|\| b` | `a + b` | T-SQL 用 `+`；但有任一邊是 NULL 就整個 NULL（Day 04） |
| `IFNULL(x, y)` | `ISNULL(x, y)` 或 `COALESCE(x, y)` | `COALESCE` 是標準 SQL，建議優先學 |
| 日期函式各家不同 | `GETDATE()`、`DATEADD()`、`DATEDIFF()` | Day 03 用過 `GETDATE()` / `DATEADD()` |
| 資料庫是檔案 | SQL Server 是伺服器服務 | 所以需要連線、帳號、權限、交易觀念 |

本課程目標版本是 **SQL Server 2014**，所以教材會避開 2016+ 才有的語法；若出現會標 `⚠️`。

---

## 6. Week 1 複習：把 Day 01-05 串起來

看這個查詢，試著用今天的邏輯順序理解它：

```sql
SELECT TOP 3 ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'飲料'
ORDER BY UnitPrice DESC;
GO
```

白話：從產品表（FROM）先只留飲料類（WHERE），挑出名稱和單價（SELECT），按單價高到低排（ORDER BY），最後取前 3 筆（TOP）。

邏輯順序：`FROM` → `WHERE` → `SELECT` → `ORDER BY` → `TOP`（取前幾筆）。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| `OFFSET/FETCH` 沒寫 `ORDER BY` | 語法錯誤 | 先排序再分頁 |
| 把 `OFFSET` 當成「取到第幾筆」 | 頁數算錯 | `OFFSET` 是跳過幾筆 |
| 分頁沒加穩定排序欄位 | 同值資料順序飄動 | 加 `ProductID` 這類唯一欄位當第二排序 |
| 網路上看到 `LIMIT` 直接貼到 SQL Server | 語法錯誤 | 改用 `TOP` 或 `OFFSET/FETCH` |

---

## 自我檢查清單

- [ ] 我能說出 `FROM → WHERE → SELECT → ORDER BY` 的邏輯順序。
- [ ] 我知道 `OFFSET` 是跳過幾筆，`FETCH NEXT` 是再拿幾筆。
- [ ] 我知道 `OFFSET/FETCH` 一定要有 `ORDER BY`。
- [ ] 我會算分頁公式：`(頁碼 - 1) * 每頁筆數`。
- [ ] 我知道 `TOP` 和 `OFFSET/FETCH` 各自適合什麼情境。
- [ ] 我知道 SQL Server 沒有 `LIMIT`，字串串接用 `+`。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-6 題。先自己寫，再對 `answers.sql`。
