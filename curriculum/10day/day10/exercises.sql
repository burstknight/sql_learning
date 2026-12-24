-- ============================================================
-- Day 10 練習：進階入門地圖（選讀，全部只讀資料）
-- 資料庫：learning_db（先完成 common/seed.sql 的載入）
-- ============================================================

USE learning_db;
GO

-- ------------------------------------------------------------
-- 1. 用 ROW_NUMBER() 幫 2014 年每位客戶的訂單編號（由新到舊）：
--    顯示 CustomerID、OrderID、OrderDate、rn，
--    依 CustomerID、rn 排序
-- 提示：OVER (PARTITION BY o.CustomerID ORDER BY o.OrderDate DESC, o.OrderID DESC)
-- ------------------------------------------------------------

-- 你的答案寫在這裡：

GO

-- ------------------------------------------------------------
-- 2. 接續第 1 題：用 CTE 包起來，只取每位客戶「最近一張」2014 年訂單
--    （rn = 1），顯示 CustomerID、OrderID、OrderDate，依 CustomerID 排序
-- 提示：ROW_NUMBER() 不能寫在 WHERE，要先放進 CTE
-- ------------------------------------------------------------

-- 你的答案寫在這裡：

GO

-- ------------------------------------------------------------
-- 3. 用變數 @MinPrice DECIMAL(10,2) = 300，
--    列出單價 >= @MinPrice 的 ProductName、UnitPrice，依 UnitPrice 降冪
-- 提示：DECLARE @MinPrice DECIMAL(10,2) = 300;
-- ------------------------------------------------------------

-- 你的答案寫在這裡：

GO

-- ------------------------------------------------------------
-- 4.（第二週總複習）用 CTE + JOIN + GROUP BY + HAVING：
--    先算 2014 年每位客戶的訂單數，再顯示訂單數 >= 2 的
--    CompanyName、order_count，依 order_count 降冪、CompanyName 排序
-- 提示：CTE 裡算 CustomerID 的訂單數，外層 JOIN Customers 取公司名
-- ------------------------------------------------------------

-- 你的答案寫在這裡：

GO

-- ------------------------------------------------------------
-- 5. 把下面這句只讀查詢放進 BEGIN TRY ... END TRY
--     BEGIN CATCH SELECT ERROR_MESSAGE() AS err_msg; END CATCH，
--    認識 TRY...CATCH 的結構（不需要製造錯誤）
--    SELECT COUNT(*) AS product_count FROM dbo.Products;
-- ------------------------------------------------------------

-- 你的答案寫在這裡：

GO

-- ------------------------------------------------------------
-- 6.（挑戰）用 CTE 先算 2014 年每張訂單的金額
--    （SUM(Quantity * UnitPrice)），再用 ROW_NUMBER() 依金額由高到低
--    編全體名次 rn，最後取前 3 名：OrderID、order_total、rn，依 rn 排序
-- 提示：第一個 CTE 算金額；外層加 ROW_NUMBER() OVER (ORDER BY order_total DESC, OrderID)
--       再包一層 SELECT ... WHERE rn <= 3
-- ------------------------------------------------------------

-- 你的答案寫在這裡：

GO
