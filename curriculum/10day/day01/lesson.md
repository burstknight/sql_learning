# Day 01：資料庫是什麼、怎麼連線、第一個 SELECT

> 本課對象：SQL 零基礎。你不需要先學過 SQLite 或任何資料庫。
> 本課目標：連上練習資料庫，知道資料表長什麼樣，寫出第一個查詢。

## 今天學完你會什麼

- 知道資料庫、資料表、列、欄、主鍵這些名詞在講什麼。
- 能用 `sqlcmd` 連上 SQL Server，載入本課程的練習資料庫 `learning_db`。
- 知道 `sqlcmd` 的 `1>` / `2>` / `GO` 是怎麼回事（為什麼按 Enter 沒有執行）。
- 能寫出 `SELECT ... FROM ...` 查詢，並知道什麼時候不該用 `SELECT *`。

---

## 1. 先搞懂幾個名詞

學 SQL 之前，先知道資料放在哪裡。

| 名詞 | 白話意思 | 本課程的例子 |
|---|---|---|
| 資料庫（Database） | 一個裝很多資料表的「容器」 | `learning_db` |
| 資料表（Table） | 一張有行有列的表格，存同一類資料 | `dbo.Customers`（客戶） |
| 欄（Column） | 表格的一個欄位/屬性 | `CompanyName`（公司名稱） |
| 列（Row） | 表格的一筆資料 | 某一家客戶的完整資料 |
| 主鍵（Primary Key） | 用來辨識每一列的唯一編號 | `CustomerID` |
| `dbo` | SQL Server 的預設 schema（命名空間） | `dbo.Customers` |

可以把它想成 Excel：

- 一個 Excel 檔案 ≈ 一個資料庫
- 一個工作表 ≈ 一張資料表
- 欄位標題 ≈ 欄（Column）
- 一列資料 ≈ 一筆資料（Row）

但資料庫比 Excel 更嚴格：每個欄位有固定型別（數字、文字、日期），也能設定規則（例如主鍵不能重複）。

### 本課程的練習資料庫

我們會一直用 `learning_db`，它模擬一個小型訂單系統，有 6 張表：

| 資料表 | 裝什麼 |
|---|---|
| `dbo.Departments` | 部門 |
| `dbo.Employees` | 員工 |
| `dbo.Customers` | 客戶 |
| `dbo.Products` | 產品 |
| `dbo.Orders` | 訂單（誰買的、誰接的、哪天） |
| `dbo.OrderDetails` | 訂單明細（一張訂單買了哪些產品） |

---

## 2. 連上 SQL Server

### 2.1 你要先準備好什麼

- SQL Server 已安裝（公司環境通常是 SQL Server 2014 Express，實例名 `localhost\SQLEXPRESS`）。
- `sqlcmd` 可用（公司機器通常已附帶）。
- 已載入範例資料庫 `learning_db`。

安裝、連線問題、Docker 備用環境，請看：[`../common/SETUP.md`](../common/SETUP.md)。

### 2.2 載入練習資料庫（第一次要做）

在 repo 的 `curriculum/common/` 目錄執行：

```bat
sqlcmd -S localhost\SQLEXPRESS -E -i seed.sql
```

這句在做什麼：

| 片段 | 意思 |
|---|---|
| `sqlcmd` | 啟動 SQL Server 的命令列工具 |
| `-S localhost\SQLEXPRESS` | 連到哪台伺服器（`S` = Server） |
| `-E` | 用 Windows 驗證登入（不需要另外打資料庫密碼） |
| `-i seed.sql` | 執行 `seed.sql` 這個檔案（`i` = input file） |

看到最後有類似 `seed 完成：learning_db 六張資料表已建立並填入資料。` 就代表成功。

### 2.3 確認環境真的好了

```bat
sqlcmd -S localhost\SQLEXPRESS -E -Q "SELECT @@VERSION;"
sqlcmd -S localhost\SQLEXPRESS -E -d learning_db -Q "SELECT COUNT(*) FROM dbo.Customers;"
```

第二句的意思是：連到 `learning_db`，數一下 `Customers` 有幾列。正常會看到 `12`。

如果你用的是 Docker 備用環境（x86_64），連線參數會不同：

```bash
sqlcmd -S localhost,1433 -U sa
```

- `-U sa`：用 SQL 帳號 `sa` 登入
- 不加 `-P` 會提示你輸入密碼（密碼不會顯示在畫面上，這是好事）
- Docker 練習環境密碼見 `../common/SETUP.md`

> 也可以用 DbGate 之類 GUI 工具連線看資料，這對零基礎很有幫助。
> 但本課程仍建議你學會 `sqlcmd`，因為練習檔與後面的批次觀念都會用到它。

---

## 3. sqlcmd 互動模式：像聊天室一樣送出 SQL

### 3.1 進入互動模式

```bat
sqlcmd -S localhost\SQLEXPRESS -E -d learning_db
```

`-d learning_db` 表示一連上去就先選用 `learning_db` 資料庫。

成功後你會看到提示符號：

```text
1>
```

### 3.2 最重要的規則：按 Enter 不會執行，要打 `GO`

這是新手最常卡住的地方。

請照下面輸入（每行輸入完按 Enter）：

```sql
1> SELECT DB_NAME();
2> GO
```

你會看到類似：

```text
----------------------------------------------------------------
learning_db

(1 rows affected)
1>
```

逐步解釋：

| 你看到/輸入的 | 意思 |
|---|---|
| `1>` | sqlcmd 在等你輸入第 1 行 SQL |
| `SELECT DB_NAME();` | 你輸入的 SQL（這時候還沒送出） |
| `2>` | 按 Enter 後，sqlcmd 把剛剛那行先放進「緩衝區」，等你輸入第 2 行 |
| `GO` | 告訴 sqlcmd：「把緩衝區裡累積的 SQL 送去伺服器執行」 |
| `(1 rows affected)` | 伺服器回報：這次結果影響/回傳了 1 列 |

重點：

- **Enter 只是換行，不是執行。**
- **`GO` 才是送出。** `GO` 要自己打一行。
- `GO` 不是 SQL 語法，是 `sqlcmd` / SSMS 這類工具的「批次分隔指令」。
- 離開 sqlcmd：輸入 `:quit` 然後 Enter。

### 3.3 常見卡關

- 輸入完 SQL 按 Enter 沒反應，只是變成 `2>`：正常，你還沒打 `GO`。
- 打了 `GO` 但報錯：看錯誤訊息，通常是資料庫名/資料表名打錯，或還沒 `USE learning_db`。
- 想重打：在還沒 `GO` 前，可以輸入 `RESET`（清掉目前緩衝區）。

---

## 4. 第一個 SELECT：把資料查出來

`SELECT` 的用途：**從資料表拿資料出來看**。

### 4.1 最基本寫法

```sql
SELECT 欄位名稱
FROM 資料表名稱;
```

先看一個真實例子：

```sql
SELECT CompanyName
FROM dbo.Customers;
GO
```

逐段拆解：

| 片段 | 意思 |
|---|---|
| `SELECT` | 我要查資料 |
| `CompanyName` | 我要看 `CompanyName` 這一欄 |
| `FROM` | 從哪裡查 |
| `dbo.Customers` | 從 `dbo` schema 的 `Customers` 資料表 |
| `;` | SQL 語句結尾（建議養成習慣加上） |
| `GO` | sqlcmd 把這句送去執行 |

結果會是一張只有一欄的清單，列出所有客戶公司名稱。

### 4.2 一次查多個欄位

欄位之間用逗號 `,` 分開：

```sql
SELECT CompanyName, City
FROM dbo.Customers;
GO
```

這句在做什麼：從客戶表拿出「公司名稱」和「城市」兩欄。

結果長相（示意）：

```text
CompanyName      City
---------------  ----
阿里巴巴貿易     台北
貝塔科技         新竹
...
```

注意：結果的欄位順序會照你寫的順序（先 `CompanyName`，再 `City`）。

### 4.3 `SELECT *`：先看全貌可以，但不要養成習慣

```sql
SELECT *
FROM dbo.Customers;
GO
```

`*` 代表「全部欄位」。

什麼時候可以用：

- 你剛接觸一張表，想先看它有哪些欄、資料長什麼樣。

為什麼正式查詢不要常用：

- 你可能只需要 2 欄，卻把 20 欄都拉出來，浪費資源。
- 資料表未來新增欄位時，`SELECT *` 回傳的欄位會變多，可能讓程式壞掉。
- 你自己也比較難一眼看出這次查詢真正關心的是什麼。

建議習慣：**練習時可以用 `*` 探索，寫正式查詢時明確列出欄位。**

### 4.4 SQL 不分大小寫，但可讀性很重要

下面兩句效果一樣：

```sql
select companyname from dbo.customers;
SELECT CompanyName FROM dbo.Customers;
```

SQL Server 對關鍵字和欄位名稱通常不分大小寫（依環境設定而定，但本課程環境可視為不分大小寫）。
但我們會用這種風格，讓人比較好讀：

- 關鍵字大寫：`SELECT`、`FROM`
- 資料表/欄位用實際名稱：`dbo.Customers`、`CompanyName`

---

## 5. 跟著做：認識練習資料表

請在 `sqlcmd` 裡依序試試看（每段後面記得打 `GO`）：

```sql
SELECT * FROM dbo.Products;
GO
```

觀察：

- 有哪些欄位？（`ProductID`, `ProductName`, `Category`, `UnitPrice`, `Discontinued`）
- 有幾筆資料？（12 筆）

再試一個：

```sql
SELECT ProductName, UnitPrice
FROM dbo.Products;
GO
```

觀察：這次只剩兩欄，結果比較聚焦。

---

## 常見錯誤

| 錯誤 | 發生了什麼 | 怎麼辦 |
|---|---|---|
| 按 Enter 沒執行 | sqlcmd 在等你繼續輸入或等 `GO` | 補打一行 `GO` |
| `Invalid object name 'Customers'` | 找不到資料表 | 確認有 `USE learning_db;`，或寫成 `dbo.Customers` |
| `Invalid column name 'xxx'` | 欄位名打錯 | 用 `SELECT *` 先看欄位名，或對照 `seed.sql` |
| 忘了逗號 | `SELECT CompanyName City FROM ...` 會把 `City` 當別名處理（Day 02 會講別名） | 欄位之間加逗號 |

---

## 自我檢查清單

- [ ] 我知道資料庫、資料表、列、欄、主鍵各是什麼。
- [ ] 我能用 `sqlcmd` 連上 `learning_db`。
- [ ] 我知道為什麼按 Enter 後沒執行，以及 `GO` 的作用。
- [ ] 我能寫出 `SELECT 欄位 FROM dbo.資料表;`。
- [ ] 我知道 `SELECT *` 適合探索，但正式查詢應明確列欄位。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-5 題。先自己寫，再對 `answers.sql`。
