-- ============================================================
-- Day 05 參考答案：查詢順序、分頁（OFFSET/FETCH）
-- ============================================================

USE learning_db;
GO

-- 1. 用 OFFSET/FETCH 取單價最高的 5 個產品
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
GO
-- 預期：進口耳機(1200.00)、印表機耗材(890.00)、鍵盤(480.00)、鐵觀音茶葉(350.00)、蜂蜜(280.00)
-- 說明：OFFSET 0 ROWS 代表不跳過；效果等同 TOP 5。

-- 2. 第 2 頁（每頁 5 筆）
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC
OFFSET 5 ROWS FETCH NEXT 5 ROWS ONLY;
GO
-- 預期：滑鼠(250.00)、巧克力(120.00)、花生(60.00)、柳橙汁(45.00)、筆記本(40.00)
-- 說明：第 2 頁 = 跳過 (2-1)*5 = 5 筆。

-- 3. 第 3 頁（每頁 5 筆）
SELECT ProductName, UnitPrice
FROM dbo.Products
ORDER BY UnitPrice DESC
OFFSET 10 ROWS FETCH NEXT 5 ROWS ONLY;
GO
-- 預期：洋芋片(35.00)、圓珠筆(15.00)（只有 2 筆，因為總共 12 筆）
-- 說明：最後一頁不足每頁筆數時，只會回傳剩下的資料，不會報錯。

-- 4. 飲料類單價最低的 2 個（TOP 寫法）
SELECT TOP 2 ProductName, Category, UnitPrice
FROM dbo.Products
WHERE Category = N'飲料'
ORDER BY UnitPrice ASC;
GO
-- 預期：柳橙汁(45.00)、蜂蜜(280.00)
-- 說明：邏輯順序可理解為 FROM -> WHERE -> SELECT -> ORDER BY -> TOP。

-- 5. 飲料類單價最低的 2 個（OFFSET/FETCH 寫法）
SELECT ProductName, Category, UnitPrice
FROM dbo.Products
WHERE Category = N'飲料'
ORDER BY UnitPrice ASC
OFFSET 0 ROWS FETCH NEXT 2 ROWS ONLY;
GO
-- 預期：同第 4 題
-- 說明：WHERE 放在 FROM 後；OFFSET/FETCH 放在 ORDER BY 後。

-- 6.（挑戰）依 ProductID 排序，每頁 4 筆，取第 2 頁
SELECT ProductID, ProductName, UnitPrice
FROM dbo.Products
ORDER BY ProductID ASC
OFFSET 4 ROWS FETCH NEXT 4 ROWS ONLY;
GO
-- 預期：ProductID 5~8（花生、巧克力、圓珠筆、筆記本）
-- 說明：用唯一欄位排序，分頁結果最穩定。
