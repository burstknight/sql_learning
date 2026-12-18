-- ============================================================
-- Day 02 參考答案：欄位、別名、排序、TOP
-- ============================================================

USE learning_db;
GO

-- 1. 列出產品名稱與單價，並改欄位標題
SELECT ProductName AS product_name, UnitPrice AS unit_price
FROM dbo.Products;
GO
-- 說明：AS 只改查詢結果的欄位標題，不會改資料表本身。

-- 2. 訂單明細小計
SELECT OrderID, Quantity, UnitPrice,
	Quantity * UnitPrice AS LineTotal
FROM dbo.OrderDetails;
GO
-- 預期：27 列（訂單明細共 27 筆）
-- 說明：計算欄位最好給別名，否則結果欄會顯示成 (No column name)。

-- 3. 單價最高的 5 個產品
SELECT TOP 5 ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC;
GO
-- 預期：進口耳機(1200.00)、印表機耗材(890.00)、鍵盤(480.00)、鐵觀音茶葉(350.00)、蜂蜜(280.00)
-- 說明：TOP 要搭配 ORDER BY 才有「最高 5 個」的意義。

-- 4. 客戶依城市、公司名稱排序
SELECT CompanyName, City
FROM dbo.Customers
ORDER BY City, CompanyName;
GO
-- 說明：多欄排序從左到右比較；City 相同時才比較 CompanyName。

-- 5. 產品依類別升冪、同類依單價降冪
SELECT ProductName, Category, UnitPrice
FROM dbo.Products
ORDER BY Category ASC, UnitPrice DESC;
GO
-- 說明：每個欄位都可以有自己的排序方向。

-- 6. 前 50% 產品
SELECT TOP 50 PERCENT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC;
GO
-- 預期：6 列（12 筆產品的前 50%）

-- 7.（挑戰）最便宜的 3 個產品
-- 這段 SQL 的目的：找出單價最低的 3 個產品
SELECT TOP 3 ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice ASC;
GO
-- 預期：圓珠筆(15.00)、洋芋片(35.00)、筆記本(40.00)
-- 說明：ASC 可省略，但寫出來有時更清楚。
