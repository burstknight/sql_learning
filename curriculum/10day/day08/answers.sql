-- ============================================================
-- Day 08 參考答案：子查詢與 CTE 入門
-- ============================================================

USE learning_db;
GO

-- 1. 比全體平均單價貴的產品
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM dbo.Products)
ORDER BY UnitPrice DESC;
GO
-- 預期：進口耳機 1200.00、印表機耗材 890.00、鍵盤 480.00、鐵觀音茶葉 350.00
-- 說明：內層只回傳一個平均數（313.75），外層拿它逐列比較；這是純量子查詢。

-- 2. 2014 年有下過訂單的客戶
SELECT DISTINCT c.CompanyName, c.City
FROM dbo.Customers AS c
WHERE c.CustomerID IN (
	SELECT o.CustomerID
	FROM dbo.Orders AS o
	WHERE o.OrderDate < '2015-01-01'
)
ORDER BY c.CompanyName;
GO
-- 預期：10 家（12 家扣除從未下單的新竹生技、高雄運通）
-- 說明：IN 不在意內層清單有沒有重複；外層用 DISTINCT 避免同一客戶出現多次。

-- 3. 從未接過訂單的員工
SELECT e.LastName, e.FirstName
FROM dbo.Employees AS e
WHERE NOT EXISTS (
	SELECT 1
	FROM dbo.Orders AS o
	WHERE o.EmployeeID = e.EmployeeID
)
ORDER BY e.EmployeeID;
GO
-- 預期：黃志強、吳雅婷、張俊傑、劉美玲、王建國（共 5 人）
-- 說明：Orders.EmployeeID 含 NULL，若改用 NOT IN 會因三值邏輯得到 0 列；
--       NOT EXISTS 只問「有沒有符合的訂單列」，不受 NULL 影響。

-- 4. 單價最高的產品
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice = (SELECT MAX(UnitPrice) FROM dbo.Products);
GO
-- 預期：進口耳機 1200.00
-- 說明：MAX 回傳單一值；若有兩項並列最高，兩項都會顯示。

-- 5. FROM 裡的子查詢（衍生資料表）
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
-- 預期：CustomerID 1 → 3；3、4、5、8 → 各 2
-- 說明：FROM 裡的子查詢一定要有別名（此處 AS t）；外層不能再直接用 HAVING，
--       因為分組已經在內層做完，外層是對「算好的結果表」設 WHERE 條件。

-- 6. 用 CTE 改寫第 5 題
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
-- 預期：同第 5 題
-- 說明：CTE 只是替內層那段查詢取名字，與第 5 題邏輯相同但更好讀；不是暫存表。

-- 7.（挑戰）2014 年金額最高的前 3 張訂單
WITH OrderTotals AS (
	SELECT o.OrderID, SUM(od.Quantity * od.UnitPrice) AS order_total
	FROM dbo.Orders AS o
	INNER JOIN dbo.OrderDetails AS od
		ON o.OrderID = od.OrderID
	WHERE o.OrderDate < '2015-01-01'
	GROUP BY o.OrderID
)
SELECT TOP 3 OrderID, order_total
FROM OrderTotals
ORDER BY order_total DESC, OrderID;
GO
-- 預期：OrderID 13 → 1740.00；9 → 1580.00；4 → 1090.00
-- 說明：先用 CTE 算「每張訂單的金額」（用 OrderDetails.UnitPrice 成交價），
--       外層再排序取前 3；加 OrderID 當第二排序，讓同金額時結果穩定。
