-- ============================================================
-- Day 10 參考答案：進階入門地圖（選讀）
-- ============================================================

USE learning_db;
GO

-- 1. 幫每位客戶的 2014 年訂單依日期由新到舊編號
SELECT
	o.CustomerID,
	o.OrderID,
	o.OrderDate,
	ROW_NUMBER() OVER (
		PARTITION BY o.CustomerID
		ORDER BY o.OrderDate DESC, o.OrderID DESC
	) AS rn
FROM dbo.Orders AS o
WHERE o.OrderDate < '2015-01-01'
ORDER BY o.CustomerID, rn;
GO
-- 預期：16 列；每位客戶各自從 rn = 1 開始編（例如 CustomerID 1 有 3 張：14、4、1，rn 為 1、2、3）
-- 說明：PARTITION BY 讓編號在每位客戶內重新開始；ORDER BY 決定誰是 1 號。

-- 2. 每位客戶最近的一張 2014 年訂單
WITH RankedOrders AS (
	SELECT
		o.CustomerID,
		o.OrderID,
		o.OrderDate,
		ROW_NUMBER() OVER (
			PARTITION BY o.CustomerID
			ORDER BY o.OrderDate DESC, o.OrderID DESC
		) AS rn
	FROM dbo.Orders AS o
	WHERE o.OrderDate < '2015-01-01'
)
SELECT CustomerID, OrderID, OrderDate
FROM RankedOrders
WHERE rn = 1
ORDER BY CustomerID;
GO
-- 預期：10 列，CustomerID 1～10 各 1 列（最新 OrderID 依序為 14、2、12、16、13、7、8、15、10、11）
-- 說明：ROW_NUMBER() 不能寫在 WHERE，所以用 CTE 先算 rn，外層再挑 rn = 1。

-- 3. 用變數當條件
DECLARE @MinPrice DECIMAL(10,2) = 300;

SELECT ProductName, UnitPrice
FROM dbo.Products
WHERE UnitPrice >= @MinPrice
ORDER BY UnitPrice DESC;
GO
-- 預期：進口耳機 1200.00、印表機耗材 890.00、鍵盤 480.00、鐵觀音茶葉 350.00
-- 說明：改 @MinPrice 的值就能重複使用同一句查詢，不用一直改條件字面值。

-- 4. 第二週總複習：CTE + JOIN + GROUP BY + HAVING
WITH OrderCounts AS (
	SELECT CustomerID, COUNT(*) AS order_count
	FROM dbo.Orders
	WHERE OrderDate < '2015-01-01'
	GROUP BY CustomerID
	HAVING COUNT(*) >= 2
)
SELECT c.CompanyName, x.order_count
FROM OrderCounts AS x
INNER JOIN dbo.Customers AS c
	ON x.CustomerID = c.CustomerID
ORDER BY x.order_count DESC, c.CompanyName;
GO
-- 預期：阿里巴巴貿易 3；大同工廠、星河電子、飛鷹物流、藍鵡食品各 2
-- 說明：HAVING 放進 CTE 先濾掉不足 2 張的客戶，外層再 JOIN 取名；
--       也可把 HAVING 留到外層改寫 WHERE x.order_count >= 2，結果相同。

-- 5. 認識 TRY...CATCH 的結構
BEGIN TRY
	SELECT COUNT(*) AS product_count
	FROM dbo.Products;
END TRY
BEGIN CATCH
	SELECT ERROR_MESSAGE() AS err_msg;
END CATCH;
GO
-- 預期：product_count = 12（沒有錯誤，所以不會進 CATCH）
-- 說明：TRY 裡若發生執行階段錯誤，控制權會跳到 CATCH；在 Day 09 的 DML 中，
--       CATCH 裡會先 ROLLBACK TRANSACTION 再回傳 ERROR_MESSAGE()。

-- 6.（挑戰）金額最高的前 3 張 2014 年訂單
WITH OrderTotals AS (
	SELECT o.OrderID, SUM(od.Quantity * od.UnitPrice) AS order_total
	FROM dbo.Orders AS o
	INNER JOIN dbo.OrderDetails AS od
		ON o.OrderID = od.OrderID
	WHERE o.OrderDate < '2015-01-01'
	GROUP BY o.OrderID
),
Ranked AS (
	SELECT
		OrderID,
		order_total,
		ROW_NUMBER() OVER (ORDER BY order_total DESC, OrderID) AS rn
	FROM OrderTotals
)
SELECT OrderID, order_total, rn
FROM Ranked
WHERE rn <= 3
ORDER BY rn;
GO
-- 預期：1) OrderID 13 / 1740.00；2) OrderID 9 / 1580.00；3) OrderID 4 / 1090.00
-- 說明：第一個 CTE 用 OrderDetails.UnitPrice（歷史成交價）算每張訂單金額，
--       第二個 CTE 用 ROW_NUMBER() 排名（不加 PARTITION BY 就是全體排名），
--       外層取前 3；同金額時以 OrderID 當第二排序，名次穩定。
