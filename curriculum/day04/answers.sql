-- ============================================================
-- Day 04 參考答案：NULL 與文字比對
-- ============================================================

USE learning_db;
GO

-- 1. 沒留電話的客戶
SELECT CompanyName, ContactName, Phone
FROM dbo.Customers
WHERE Phone IS NULL;
GO
-- 預期：晨光文具、新竹生技（2 列）
-- 說明：NULL 代表未知，不能用 = NULL 判斷。

-- 2. 有留電話的客戶
SELECT CompanyName, Phone
FROM dbo.Customers
WHERE Phone IS NOT NULL;
GO
-- 預期：10 列

-- 3. 客戶分佈的不同城市
SELECT DISTINCT City
FROM dbo.Customers;
GO
-- 預期：台北、新竹、高雄、台中（4 列）
-- 說明：DISTINCT 會去掉重複值。

-- 4. 名稱開頭是「進口」的產品
SELECT ProductName
FROM dbo.Products
WHERE ProductName LIKE N'進口%';
GO
-- 預期：進口耳機
-- 說明：% 代表後面任意長度。

-- 5. 名稱包含「耳機」的產品
SELECT ProductName
FROM dbo.Products
WHERE ProductName LIKE N'%耳機%';
GO
-- 預期：進口耳機

-- 6. 出現過的產品編號（去重）
SELECT DISTINCT ProductID
FROM dbo.OrderDetails;
GO
-- 預期：1,2,3,4,5,6,7,8,9,10,11,12（共 12 個產品都有被買過）
-- 說明：DISTINCT 用來回答「有哪些不同的值」。

-- 7.（挑戰）公司名（電話），沒電話顯示未提供
SELECT CompanyName + N'（' + COALESCE(Phone, N'未提供') + N'）' AS info
FROM dbo.Customers;
GO
-- 說明：
--   1) COALESCE(Phone, N'未提供')：Phone 是 NULL 時改用「未提供」。
--   2) 若不處理 NULL，整個字串串接結果會變 NULL。
--   3) AS info 給結果欄位一個名字。
