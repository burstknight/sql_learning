# Day 09：安全地修改資料——INSERT / UPDATE / DELETE 與交易

> 先備：Day 01-08。你已經會 `SELECT`、`WHERE`、`NULL`/`IS NULL`、聚合、JOIN（Day 07）、子查詢與 CTE（Day 08）。
> 本課目標：從「只讀資料」跨到「改資料」，而且改錯能退回去。

## 今天學完你會什麼

- 用 `INSERT`、`UPDATE`、`DELETE` 新增、修改、刪除資料。
- 養成「**先 `SELECT` 看影響範圍 → 再改 → 核對**」的安全流程。
- 用 `@@ROWCOUNT` 與 `SCOPE_IDENTITY()` 確認改了幾筆、新編號是多少。
- 用 `BEGIN TRANSACTION` / `ROLLBACK` / `COMMIT` 包住每一段修改，改錯可以退回。

> **本課所有練習與答案都包在交易裡，並在最後 `ROLLBACK TRANSACTION`**，正常執行完資料會恢復原狀，不會把練習資料庫改壞。

---

## 1. 為什麼改資料要特別小心

第一週到 Day 08 都只在「讀」資料，讀錯頂多重新查一次。但 `INSERT`/`UPDATE`/`DELETE` 會**真的改掉資料庫裡的內容**，而且 `sqlcmd` 沒有 Ctrl+Z。

最危險的是漏掉 `WHERE`：

```sql
-- ❌ 千萬別直接執行：少了 WHERE，會把 Products 每一列都改掉
UPDATE dbo.Products SET UnitPrice = 0;
```

```sql
-- ❌ 同理：會把整張訂單明細清空
DELETE FROM dbo.OrderDetails;
```

所以本課把「安全流程」當成語法的一部分一起學：

```text
1) 先用相同的 WHERE 做一次 SELECT，看清楚「會動到哪些列、有幾列」
2) BEGIN TRANSACTION;（先暫存，還沒真正定案）
3) 執行 INSERT / UPDATE / DELETE
4) 看 @@ROWCOUNT（改了幾筆）、再 SELECT 核對結果
5) 不對 → ROLLBACK TRANSACTION;（退回）；確認無誤 → COMMIT TRANSACTION;（定案）
```

---

## 2. `INSERT`：新增一列

### 2.1 基本語法

```sql
INSERT INTO dbo.Customers (CompanyName, ContactName, Phone, City)
VALUES (N'測試客戶', N'陳小姐', N'02-1111-2222', N'台北');
GO
```

這句在做什麼：在客戶表新增 1 列，只填指定的 4 個欄位。

拆解：

| 片段 | 意思 |
|---|---|
| `INSERT INTO dbo.Customers (欄位清單)` | 要新增到哪張表、填哪些欄位 |
| `VALUES (...)` | 照**欄位清單的順序**填入對應的值 |
| `N'測試客戶'` | 中文字串前加 `N`（Day 03、Day 04 提醒過） |

其他沒列出的欄位：`CustomerID` 是 `IDENTITY(1,1)`（自動遞增編號），SQL Server 會自己產生；`seed.sql` 裡沒設預設值的欄位若沒填會報錯，所以**最好一律明確列出要填的欄位**，不要省略欄位清單。

### 2.2 取得剛新增的編號：`SCOPE_IDENTITY()`

新增客戶後，常常下一步要幫他建訂單，就需要剛才自動產生的 `CustomerID`：

```sql
BEGIN TRANSACTION;

INSERT INTO dbo.Customers (CompanyName, City)
VALUES (N'交易測試客戶', N'台北');

DECLARE @CustomerID INT = SCOPE_IDENTITY();

SELECT @CustomerID AS new_customer_id, CompanyName, City
FROM dbo.Customers
WHERE CustomerID = @CustomerID;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
```

拆解：

| 片段 | 意思 |
|---|---|
| `DECLARE @CustomerID INT = ...` | 宣告一個變數存編號（`@` 開頭是 T-SQL 變數的寫法；Day 10 會再整理變數觀念） |
| `SCOPE_IDENTITY()` | 取「目前這個範圍內，最後一次 `INSERT` 產生的 `IDENTITY` 值」 |
| `IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;` | 只要交易還開著就回滾；`@@TRANCOUNT` 是目前的交易層數 |

> **為什麼答案不寫死新編號？** 因為 `IDENTITY` 就算交易回滾了，編號仍會往前進（例如第一次是 13，再跑一次可能是 14）。寫死 13 隔一次就會錯，所以一律用 `SCOPE_IDENTITY()` 存進變數再帶著用。

---

## 3. `UPDATE`：修改已有的列（先選再改）

`UPDATE` 一定要有 `WHERE`，而且 **WHERE 先拿去 `SELECT` 一次**：

```sql
BEGIN TRANSACTION;

-- 1) 先選：確認要改的是這 3 筆
SELECT ProductID, ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'零食'
ORDER BY ProductID;

-- 2) 再改
UPDATE dbo.Products
SET UnitPrice = UnitPrice * 1.1
WHERE Category = N'零食';

-- 3) 核對：改了幾筆、改成什麼
SELECT @@ROWCOUNT AS affected_rows;

SELECT ProductID, ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'零食'
ORDER BY ProductID;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
```

拆解：

| 片段 | 意思 |
|---|---|
| `SET UnitPrice = UnitPrice * 1.1` | 右邊可以用原本的欄位值計算（`UnitPrice * 1.1` = 調漲 10%） |
| `WHERE Category = N'零食'` | **只改符合條件的列**；與前面 `SELECT` 用完全一樣的條件 |
| `@@ROWCOUNT` | 上一句 SQL 影響了幾列；這裡應為 `3`，若發生 `0` 或 `12` 就要停下來檢查 |

`UnitPrice` 是 `DECIMAL(10,2)`，乘完會自動四捨五入到小數 2 位（例如 35.00 → 38.50）。

### 3.1 搭配 JOIN 的 `UPDATE`（複習 Day 07）

有時候「要改的條件在另一張表」。例如「把台北客戶的 NULL 運費補成 100」：

```sql
BEGIN TRANSACTION;

-- 先選出會被改的訂單
SELECT o.OrderID, c.CompanyName, o.ShipFee
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE c.City = N'台北'
	AND o.ShipFee IS NULL
ORDER BY o.OrderID;

-- T-SQL 的 UPDATE + JOIN 寫法：UPDATE 後面接要改的表別名
UPDATE o
SET o.ShipFee = 100.00
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE c.City = N'台北'
	AND o.ShipFee IS NULL;

SELECT @@ROWCOUNT AS affected_rows;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
```

注意語法順序：`UPDATE o` → `SET o.欄位 = ...` → `FROM ... JOIN ...` → `WHERE ...`。先把上面那句 `SELECT` 跑過，確認只會動到 2 張訂單，再執行 `UPDATE`。

---

## 4. `DELETE`：刪除列（先選再刪）

```sql
DELETE FROM dbo.Orders
WHERE OrderID = 20;
GO
```

這句在做什麼：只刪掉 `OrderID = 20` 那一張訂單。

但本練習庫有**外鍵保護**（Day 07）：`OrderDetails.OrderID` 指向 `Orders.OrderID`。如果這張訂單底下還有明細，直接刪訂單會被 SQL Server 擋下來，這其實是好事——避免留下「找不到訂單的孤兒明細」。

安全流程一樣是「先 `SELECT` → 在交易裡 `DELETE` → 看 `@@ROWCOUNT` → 核對／回滾」：

```sql
BEGIN TRANSACTION;

SELECT OrderDetailID, OrderID, ProductID
FROM dbo.OrderDetails
WHERE OrderDetailID = 27;

DELETE FROM dbo.OrderDetails
WHERE OrderDetailID = 27;

SELECT @@ROWCOUNT AS affected_rows;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
```

> 想練「刪掉剛新增的資料」也很安全：在同一個交易裡先 `INSERT` 一筆測試資料、記下 `SCOPE_IDENTITY()`，再用該編號 `DELETE`，完全不會碰到既有資料。

---

## 5. 交易：改錯可以退回的保命機制

**交易（Transaction）** 是一組「要嘛全部成功、要嘛全部不算數」的操作。可以想成在文書處理器裡先「另存新檔預覽」，確認沒錯才按儲存；不滿意就還原。

| 指令 | 意思 |
|---|---|
| `BEGIN TRANSACTION;` | 開始一筆交易（接下來的修改先記下來，還沒定案） |
| `ROLLBACK TRANSACTION;` | **退回**：取消這筆交易裡所有修改，資料回到開始前 |
| `COMMIT TRANSACTION;` | **定案**：把這筆交易裡所有修改正式寫入 |
| `@@TRANCOUNT` | 目前開著幾層交易；`> 0` 代表還有交易沒結束 |

標準模板（本課每題都照這個寫）：

```sql
BEGIN TRANSACTION;

-- 先 SELECT 看影響範圍
-- INSERT / UPDATE / DELETE
-- 看 @@ROWCOUNT，再 SELECT 核對

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
```

**為什麼練習都寫 `ROLLBACK` 而不 `COMMIT`？** 因為這是共用的練習資料庫，回滾才能讓你（和下一位學員）每次都從同樣的 `seed.sql` 資料開始。到公司真正要改資料時，才在核對無誤後改成 `COMMIT TRANSACTION;`。

> 本課只學「包起來、能退回」這個保命觀念。更進階的 `TRY...CATCH`、多人同時改資料的隔離級別與鎖，留在後續進階課程（Day 10 會給你一張地圖）。

---

## 6. 正式環境的自我保護清單

改公司資料前，把這幾條當成檢查表：

1. **先 `SELECT` 再改**，而且 `SELECT` 和 `UPDATE`/`DELETE` 用**一模一樣的 `WHERE`**。
2. **一律包在 `BEGIN TRANSACTION` 裡**，先看 `@@ROWCOUNT` 和改後結果，確認正確才 `COMMIT`；不對就 `ROLLBACK`。
3. **不要直接在正式資料庫練習**；先用複製的測試庫或先在交易內演練並回滾。
4. 新增資料要拿回編號時用 `SCOPE_IDENTITY()`，不要猜、不要寫死。
5. 有外鍵關聯的表，注意刪除順序（先明細、後主表），或讓外鍵擋住不合法操作。

---

## 常見錯誤總整理

| 錯誤 | 後果 | 正確做 |
|---|---|---|
| `UPDATE` / `DELETE` 忘了 `WHERE` | 整張表被改掉或清空 | 先 `SELECT` 同條件核對，再執行修改 |
| 改完不看 `@@ROWCOUNT` | 條件寫錯、影響 0 筆或幾十筆卻沒發現 | 每次修改後立刻查 `@@ROWCOUNT` |
| 硬寫新的 `IDENTITY` 編號 | 回滾後編號仍遞增，下一次就對不上 | 用 `DECLARE @ID INT = SCOPE_IDENTITY()` |
| 忘記 `ROLLBACK` 或 `COMMIT` | 交易一直開著，可能鎖住資料 | 每段修改收尾都要有其一；練習統一 `IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;` |
| `UPDATE + JOIN` 寫成 `UPDATE 資料表 SET ... FROM ...` | 容易誤以為改的是別張表 | 寫 `UPDATE 別名 SET 別名.欄位 = ... FROM ... JOIN ...` |

---

## 自我檢查清單

- [ ] 我會用 `INSERT INTO ... (欄位) VALUES (...)` 新增資料，並知道中文前加 `N`。
- [ ] 我會用 `SCOPE_IDENTITY()` 取得剛新增的自動編號，不寫死 ID。
- [ ] 我會「先 `SELECT` → 再 `UPDATE`/`DELETE` → 看 `@@ROWCOUNT` 核對」。
- [ ] 我會用 `UPDATE 別名 SET ... FROM ... JOIN ... WHERE ...` 搭配另一張表設條件。
- [ ] 我知道 `BEGIN TRANSACTION`、`ROLLBACK`、`COMMIT` 各自做什麼。
- [ ] 我知道練習答案為什麼一律用 `ROLLBACK` 收尾。

---

## 本課對應練習

打開 `exercises.sql`，完成第 1-7 題。先自己寫，再對 `answers.sql`。
所有題目的答案都會包在交易中並回滾，放心執行。
