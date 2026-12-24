-- ============================================================
-- Day 07 參考答案：外鍵與 JOIN
-- ============================================================

USE learning_db;
GO

-- 1. 2014 年訂單 + 客戶公司名
SELECT o.OrderID, c.CompanyName, o.OrderDate
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
	ON o.CustomerID = c.CustomerID
WHERE o.OrderDate < '2015-01-01'
ORDER BY o.OrderID;
GO
-- 預期：共 16 列，OrderID 1~16 各自對應所屬客戶（例如 1 = 阿里巴巴貿易、2 = 貝塔科技）；
--       因 Orders.CustomerID 是 NOT NULL 且都有對應客戶，所以 16 張全數留下。
-- 說明：ON 寫「怎麼配對」，WHERE 寫「只要 2014 年」。

-- 2. 2014 年訂單 + 接單員工（INNER JOIN）
SELECT o.OrderID, o.EmployeeID, e.LastName, e.FirstName
FROM dbo.Orders AS o
INNER JOIN dbo.Employees AS e
	ON o.EmployeeID = e.EmployeeID
WHERE o.OrderDate < '2015-01-01'
ORDER BY o.OrderID;
GO
-- 預期：14 列（不含 OrderID 6、15，這兩張的 EmployeeID 是 NULL，配不到員工）
-- 說明：INNER JOIN 會把配不到的列丟掉；看到 16 張變 14 張就是這個原因。

-- 3. 2014 年訂單 + 接單員工（LEFT JOIN）
SELECT o.OrderID, o.EmployeeID, e.LastName, e.FirstName
FROM dbo.Orders AS o
LEFT JOIN dbo.Employees AS e
	ON o.EmployeeID = e.EmployeeID
WHERE o.OrderDate < '2015-01-01'
ORDER BY o.OrderID;
GO
-- 預期：16 列；OrderID 6、15 的 LastName、FirstName 為 NULL
-- 說明：LEFT JOIN 保留左表（Orders）全部列，右表配不到就補 NULL。

-- 4. 從未下過單的客戶
SELECT c.CompanyName, c.City
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
	ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL
ORDER BY c.CustomerID;
GO
-- 預期：新竹生技（新竹）、高雄運通（高雄）
-- 說明：LEFT JOIN + 右表主鍵 IS NULL 是找「沒有對應資料」的標準寫法。

-- 5. 2014 年訂單明細 + 產品名稱 + 小計（三表）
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
-- 預期：共 21 列；例如 OrderID 1 有「鐵觀音茶葉 2 × 320.00 = 640.00」與「洋芋片 10 × 30.00 = 300.00」
-- 說明：DealPrice 用 OrderDetails.UnitPrice（歷史成交價），不是 Products.UnitPrice（目前定價）。

-- 6. 2014 年訂單數 >= 2 的客戶
SELECT c.CompanyName, COUNT(*) AS order_count
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
	ON c.CustomerID = o.CustomerID
WHERE o.OrderDate < '2015-01-01'
GROUP BY c.CustomerID, c.CompanyName
HAVING COUNT(*) >= 2
ORDER BY order_count DESC, c.CompanyName;
GO
-- 預期：阿里巴巴貿易 3；大同工廠、星河電子、飛鷹物流、藍鵡食品各 2
-- 說明：把 Day 06 的 WHERE → GROUP BY → HAVING → ORDER BY 套在 JOIN 後的結果上；
--       分組放 c.CustomerID, c.CompanyName 是為了避免兩家同名公司被合併。

-- 7.（挑戰）2014 年買過飲料類產品的客戶
SELECT DISTINCT c.CompanyName
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
	ON c.CustomerID = o.CustomerID
INNER JOIN dbo.OrderDetails AS od
	ON o.OrderID = od.OrderID
INNER JOIN dbo.Products AS p
	ON od.ProductID = p.ProductID
WHERE o.OrderDate < '2015-01-01'
	AND p.Category = N'飲料'
ORDER BY c.CompanyName;
GO
-- 預期：大同工廠、台北咖啡坊、阿里巴巴貿易、藍鵡食品
-- 說明：四張表依「外鍵 = 主鍵」依序串接；同一客戶可能買多次飲料，用 DISTINCT 只留一次。
