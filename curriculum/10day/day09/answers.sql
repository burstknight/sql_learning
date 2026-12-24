-- ============================================================
-- Day 09 參考答案：安全地修改資料與交易
-- ============================================================

USE learning_db;
GO

-- 1. 新增客戶並取回新編號
BEGIN TRANSACTION;

INSERT INTO dbo.Customers (CompanyName, City)
VALUES (N'交易測試客戶', N'台北');

DECLARE @NewCustomerID INT = SCOPE_IDENTITY();

SELECT @NewCustomerID AS new_customer_id, CompanyName, City
FROM dbo.Customers
WHERE CustomerID = @NewCustomerID;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
-- 預期：1 列，new_customer_id 為新產生的編號（不寫死，因回滾後 IDENTITY 仍會遞增）、
--       CompanyName = 交易測試客戶、City = 台北
-- 說明：SCOPE_IDENTITY() 拿同一範圍最後一次 INSERT 的 IDENTITY 值。

-- 2. 新增該客戶的訂單並驗證關聯
BEGIN TRANSACTION;

INSERT INTO dbo.Customers (CompanyName, City)
VALUES (N'交易測試客戶', N'台北');
DECLARE @CustomerID INT = SCOPE_IDENTITY();

INSERT INTO dbo.Orders (CustomerID, EmployeeID, OrderDate, ShipFee)
VALUES (@CustomerID, 1, '2014-06-01', 50.00);
DECLARE @OrderID INT = SCOPE_IDENTITY();

SELECT o.OrderID, c.CompanyName, o.OrderDate, o.ShipFee
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE o.OrderID = @OrderID;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
-- 預期：1 列，顯示新 OrderID、交易測試客戶、2014-06-01、50.00
-- 說明：用變數把兩次 INSERT 串起來；最後用 Day 07 的 JOIN 驗證外鍵關聯正確。

-- 3. 零食類單價調漲 10%
BEGIN TRANSACTION;

-- 先選：確認會動到 3 筆
SELECT ProductID, ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'零食'
ORDER BY ProductID;

UPDATE dbo.Products
SET UnitPrice = UnitPrice * 1.1
WHERE Category = N'零食';

SELECT @@ROWCOUNT AS affected_rows;

SELECT ProductID, ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'零食'
ORDER BY ProductID;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
-- 預期：affected_rows = 3；洋芋片 35.00→38.50、花生 60.00→66.00、巧克力 120.00→132.00；
--       ROLLBACK 後恢復原價
-- 說明：前後用相同的 WHERE，先選再改；DECIMAL(10,2) 自動四捨五入到小數 2 位。

-- 4. 台北客戶 NULL 運費補 100.00（UPDATE + JOIN）
BEGIN TRANSACTION;

SELECT o.OrderID, c.CompanyName, o.ShipFee
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE c.City = N'台北'
	AND o.ShipFee IS NULL
ORDER BY o.OrderID;

UPDATE o
SET o.ShipFee = 100.00
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE c.City = N'台北'
	AND o.ShipFee IS NULL;

SELECT @@ROWCOUNT AS affected_rows;

SELECT o.OrderID, c.CompanyName, o.ShipFee
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE c.City = N'台北'
	AND o.ShipFee IS NOT NULL
ORDER BY o.OrderID;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
-- 預期：先選出 2 筆（OrderID 16 大同工廠、19 台北咖啡坊，ShipFee 皆 NULL）；
--       affected_rows = 2；改後這兩筆變 100.00，ROLLBACK 後又變回 NULL
-- 說明：UPDATE o ... FROM ... JOIN ... 是 T-SQL 搭配 JOIN 修改的寫法；
--       先 SELECT 可確認只會動到這 2 筆，不會波及台北其他已有運費的訂單。

-- 5. 新增一筆測試客戶再刪掉
BEGIN TRANSACTION;

INSERT INTO dbo.Customers (CompanyName, City)
VALUES (N'待刪除客戶', N'台中');
DECLARE @TempCustomerID INT = SCOPE_IDENTITY();

DELETE FROM dbo.Customers
WHERE CustomerID = @TempCustomerID;

SELECT @@ROWCOUNT AS affected_rows;

SELECT COUNT(*) AS customer_count
FROM dbo.Customers;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
-- 預期：affected_rows = 1；customer_count = 12（原有客戶一筆都沒少）
-- 說明：在同一個交易裡新增再刪除同一個新編號，不會碰到既有資料；
--       若拿既有客戶來刪，還可能被 Orders 的外鍵擋下來。

-- 6. 觀察 ROLLBACK 把修改退回
BEGIN TRANSACTION;

UPDATE dbo.Products
SET UnitPrice = UnitPrice + 100
WHERE Category = N'飲料';

SELECT @@ROWCOUNT AS affected_rows;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;

SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'飲料'
ORDER BY ProductID;
GO
-- 預期：affected_rows = 3；回滾後恢復為柳橙汁 45.00、蜂蜜 280.00、鐵觀音茶葉 350.00
-- 說明：ROLLBACK 會取消 BEGIN TRANSACTION 之後的所有修改；
--       即使已經看到 @@ROWCOUNT = 3，資料其實沒有被定案寫入。

-- 7.（挑戰）一次新增客戶、訂單、明細，再回滾
BEGIN TRANSACTION;

INSERT INTO dbo.Customers (CompanyName, City)
VALUES (N'完整流程測試客戶', N'台北');
DECLARE @NewCust INT = SCOPE_IDENTITY();

INSERT INTO dbo.Orders (CustomerID, EmployeeID, OrderDate, ShipFee)
VALUES (@NewCust, 1, '2014-06-01', 60.00);
DECLARE @NewOrder INT = SCOPE_IDENTITY();

INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity, UnitPrice)
VALUES (@NewOrder, 1, 2, 320.00);

SELECT
	c.CompanyName,
	p.ProductName,
	od.Quantity,
	od.UnitPrice AS DealPrice,
	od.Quantity * od.UnitPrice AS LineTotal
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderDetails AS od
	ON o.OrderID = od.OrderID
INNER JOIN dbo.Products AS p
	ON od.ProductID = p.ProductID
WHERE o.OrderID = @NewOrder;

IF @@TRANCOUNT > 0
	ROLLBACK TRANSACTION;
GO
-- 預期：1 列，完整流程測試客戶、鐵觀音茶葉、2、320.00、640.00
-- 說明：三張表依「被參考者先插入」順序：Customers → Orders → OrderDetails；
--       每個新編號都用 SCOPE_IDENTITY() 接續，最後一次 ROLLBACK 全部退回。
