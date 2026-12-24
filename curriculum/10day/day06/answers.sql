-- ============================================================
-- Day 06 參考答案：聚合、GROUP BY 與 HAVING
-- ============================================================

USE learning_db;
GO

-- 1. 數 Products 有幾項
SELECT COUNT(*) AS product_count
FROM dbo.Products;
GO
-- 預期：12
-- 說明：COUNT(*) 數的是「列數」，不管欄位有沒有 NULL。

-- 2. OrderDetails 的總數量、平均/最低/最高成交單價
SELECT
	SUM(Quantity) AS total_quantity,
	AVG(UnitPrice) AS avg_unit_price,
	MIN(UnitPrice) AS min_unit_price,
	MAX(UnitPrice) AS max_unit_price
FROM dbo.OrderDetails;
GO
-- 預期：total_quantity = 179、avg_unit_price = 246.962962、min_unit_price = 12.00、max_unit_price = 1100.00
-- 說明：AVG 對 DECIMAL 欄會回傳 6 位小數（SQL Server 自動提升精確度）；此欄沒有 NULL。

-- 3. 各類別的項數與平均單價
SELECT Category, COUNT(*) AS product_count, AVG(UnitPrice) AS avg_price
FROM dbo.Products
GROUP BY Category
ORDER BY Category;
GO
-- 預期：文具 3 / 315.000000、飲料 3 / 225.000000、電子 3 / 643.333333、零食 3 / 71.666666
-- 說明：Category 沒被聚合，所以要放進 GROUP BY；四類各 3 項，中文排序依資料庫定序。

-- 4. 客戶總數、有聯絡人數、有電話數
SELECT
	COUNT(*) AS customer_count,
	COUNT(ContactName) AS has_contact_count,
	COUNT(Phone) AS has_phone_count
FROM dbo.Customers;
GO
-- 預期：12、10、10
-- 說明：COUNT(欄位) 忽略 NULL；ContactName 有 2 筆 NULL、Phone 也有 2 筆 NULL。

-- 5. 2014 年依接單員工統計訂單數
SELECT EmployeeID, COUNT(*) AS order_count
FROM dbo.Orders
WHERE OrderDate < '2015-01-01'
GROUP BY EmployeeID
ORDER BY EmployeeID;
GO
-- 預期：NULL → 2、1 → 5、2 → 5、8 → 4（共 16 張 2014 年訂單）
-- 說明：EmployeeID 為 NULL 的兩張訂單會自成一組；ASC 排序時 NULL 排最前（Day 02）。

-- 6. 至少有 3 項產品的類別
SELECT Category, COUNT(*) AS product_count
FROM dbo.Products
GROUP BY Category
HAVING COUNT(*) >= 3;
GO
-- 預期：文具 3、飲料 3、電子 3、零食 3
-- 說明：四類各有 3 項，所以全部符合；把 >= 3 改成 > 3 就會是 0 列。

-- 7.（挑戰）2014 年訂單數 >= 2 的客戶
SELECT CustomerID, COUNT(*) AS order_count
FROM dbo.Orders
WHERE OrderDate < '2015-01-01'
GROUP BY CustomerID
HAVING COUNT(*) >= 2
ORDER BY order_count DESC, CustomerID;
GO
-- 預期：CustomerID 1 → 3；3、4、5、8 → 各 2
-- 說明：邏輯順序 FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY；
--       ORDER BY 可以用 SELECT 的別名 order_count。
