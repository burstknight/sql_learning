-- ============================================================
-- Day 01 參考答案：資料庫與第一個查詢
-- ============================================================

USE learning_db;
GO

-- 1. 確認目前資料庫
SELECT DB_NAME() AS CurrentDatabase;
GO
-- 預期：learning_db
-- 說明：DB_NAME() 會回傳你目前連線中的資料庫名稱。
--       如果不是 learning_db，代表你還沒切換資料庫，後面的查詢會找不到資料表。

-- 2. 看 Customers 全部資料
SELECT *
FROM dbo.Customers;
GO
-- 預期：12 列資料（6 個欄位）
-- 說明：* 代表「所有欄位」。這在「先認識資料長什麼樣」時很好用，
--       但正式查詢建議只選需要的欄位，原因在第 3 題說明。

-- 3. 只列出公司名稱與城市
SELECT CompanyName, City
FROM dbo.Customers;
GO
-- 預期：12 列，每列 2 個欄位
-- 說明：
--   1) 只選需要的欄位，結果比較好讀，也比較省資源。
--   2) 欄位順序就是你寫的順序（先 CompanyName，再 City）。
--   3) 正式環境避免 SELECT *：若資料表之後新增欄位，SELECT * 會多回傳資料，
--      可能讓程式讀錯欄位或多傳不必要的資料。

-- 4. 列出所有產品名稱與單價
SELECT ProductName, UnitPrice
FROM dbo.Products;
GO
-- 預期：12 列（產品資料表共 12 項產品）
-- 說明：這是最典型的 SELECT 寫法：SELECT 欄位 FROM 資料表。

-- 5. 列出員工姓、名、到職日
SELECT LastName, FirstName, HireDate
FROM dbo.Employees;
GO
-- 預期：8 列（員工資料表共 8 位員工）
-- 說明：欄位名稱要照資料表定義的名字寫（大小寫在 SQL Server 預設通常不敏感，
--       但名字不能打錯）。
