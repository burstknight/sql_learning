-- 測試用：這些全部是 SQL Server 2014 可用的語法，檢查工具不該報錯
USE learning_db;
GO

SELECT ProductName, LTRIM(RTRIM(ProductName)) AS trimmed_name,
	   IIF(UnitPrice > 300, N'高價', N'一般') AS level,
	   CONVERT(NVARCHAR(10), GETDATE(), 120) AS date_text,
	   FORMAT(UnitPrice, 'N2') AS formatted_price
FROM dbo.Products;
GO

SELECT * FROM dbo.Products WHERE ProductName LIKE N'%茶%' ESCAPE '\';
GO

WITH customer_orders AS (
	SELECT c.CustomerID, c.CompanyName, COUNT(o.OrderID) AS order_count
	FROM dbo.Customers AS c
	LEFT JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
	GROUP BY c.CustomerID, c.CompanyName
)
SELECT CompanyName, order_count
FROM customer_orders
ORDER BY order_count DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
GO

SELECT EmployeeID, MONTH(OrderDate) AS month_no, SUM(ShipFee) AS amount,
	   LAG(SUM(ShipFee)) OVER (PARTITION BY EmployeeID ORDER BY MONTH(OrderDate)) AS prev_month
FROM dbo.Orders
GROUP BY EmployeeID, MONTH(OrderDate);
GO

DECLARE @sum TABLE (id INT PRIMARY KEY, amount DECIMAL(10,2));
INSERT INTO @sum (id, amount) VALUES (1, 100.00);
SELECT * FROM @sum;
GO

BEGIN TRY
	SELECT 1 / 0;
END TRY
BEGIN CATCH
	THROW;
END CATCH;
GO

MERGE dbo.Products AS target
USING (SELECT ProductID, UnitPrice FROM dbo.Products WHERE ProductID = 1) AS source
	ON target.ProductID = source.ProductID
WHEN MATCHED THEN UPDATE SET target.UnitPrice = source.UnitPrice;
GO
