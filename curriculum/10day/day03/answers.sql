-- ============================================================
-- Day 03 參考答案：WHERE 條件篩選
-- ============================================================

USE learning_db;
GO

-- 1. 單價高於 300 的產品
SELECT ProductName, Category, UnitPrice
FROM dbo.Products
WHERE UnitPrice > 300
ORDER BY UnitPrice DESC;
GO
-- 預期：進口耳機(1200.00)、印表機耗材(890.00)、鍵盤(480.00)、鐵觀音茶葉(350.00)
-- 說明：WHERE 先篩選，再由 ORDER BY 排序。

-- 2. 文具類且單價小於 100
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE Category = N'文具' AND UnitPrice < 100;
GO
-- 預期：圓珠筆(15.00)、筆記本(40.00)
-- 說明：AND 表示兩個條件都要成立。

-- 3. 台北與高雄的客戶
SELECT CompanyName, City
FROM dbo.Customers
WHERE City IN (N'台北', N'高雄');
GO
-- 預期：6 列（台北 3 家、高雄 3 家）
-- 說明：IN 是多個 OR 的簡寫，較好讀。

-- 4. 單價 100～300 的產品
SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice BETWEEN 100 AND 300;
GO
-- 預期：蜂蜜(280.00)、巧克力(120.00)、滑鼠(250.00)
-- 說明：BETWEEN 含頭含尾，等價於 >= 100 AND <= 300。

-- 5. 2014 年下半年的訂單
SELECT OrderID, CustomerID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= '2014-07-01' AND OrderDate < '2015-01-01'
ORDER BY OrderDate;
GO
-- 預期：OrderID 7~16，共 10 筆
-- 說明：用 >= 起日、< 次日是日期範圍的安全寫法。

-- 6. 最近 30 天的訂單
SELECT OrderID, CustomerID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= DATEADD(DAY, -30, GETDATE())
ORDER BY OrderDate;
GO
-- 預期：至少包含 seed.sql 動態產生的近期訂單（OrderID 17,18,19）
-- 說明：GETDATE() 是執行當下時間；不要把日期寫死。

-- 7.（挑戰）台北或新竹且有電話
SELECT CompanyName, City, Phone
FROM dbo.Customers
WHERE (City = N'台北' OR City = N'新竹') AND Phone IS NOT NULL;
GO
-- 預期：阿里巴巴貿易、貝塔科技、大同工廠、星河電子、台北咖啡坊（共 5 列）
-- 說明：
--   1) 括號先把「台北或新竹」包起來，再和「有電話」做 AND。
--   2) NULL 的判斷要用 IS NOT NULL，不能寫 <> NULL（Day 04 會詳講）。
