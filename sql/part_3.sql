--שאילתות

--שאילתה ראשונה
SELECT s.Email, s.StoreName, s.PhoneNumber, s.Address_City, s.Address_Country
into FailedStores
FROM STORES  AS s
LEFT JOIN MADE_BY AS mb ON s.Email = mb.Email
LEFT JOIN ORDERS  AS o ON mb.OrderNumber = o.OrderNumber
WHERE o.OrderNumber IS NULL
ORDER BY s.StoreName

--שאילתה שניה
SELECT r.IPAdress, r.NickName, r.ProductRank, p.Product_Name, p.Category, COUNT(*) AS Total_Reviews
INTO REVIEWSBestSeller
FROM REVIEWS AS r
JOIN PRODUCTS AS p ON r.Barcode_SKU = p.Barcode_SKU
JOIN SEARCHES_OF AS so ON p.Barcode_SKU = so.Barcode_SKU
JOIN SEARCHES AS s ON so.IPAddress = s.IPAddress AND so.searchDT = s.searchDT
WHERE p.Category LIKE 'Best seller'
GROUP BY r.IPAdress, r.Nickname, r.ProductRank, p.Product_Name, p.Category
ORDER BY r.ProductRank DESC

--שאילתה שלישית
SELECT TOP 10 s.Email, s.StoreName, s.PhoneNumber, s.Address_City, s.Address_Country,
       ( SELECT MAX(o.DateOrder)
        FROM ORDERS AS o
        JOIN MADE_BY AS mb ON o.OrderNumber = mb.OrderNumber
        WHERE mb.Email = s.Email) AS Last_Order_Date
FROM STORES AS s
ORDER BY Last_Order_Date DESC

--שאילתה רביעית
SELECT r.Barcode_SKU, p.product_name, p.Category, COUNT(*) AS Total_Reviews
FROM REVIEWS  AS r
JOIN PRODUCTS AS p ON r.Barcode_SKU = p.Barcode_SKU
WHERE p.Barcode_SKU IN (
    SELECT r2.Barcode_SKU
    FROM REVIEWS  AS r2
    JOIN PRODUCTS AS p2 ON r2.Barcode_SKU = p2.Barcode_SKU
    WHERE p2.Category like 'BirthDay'
    GROUP BY r2.Barcode_SKU
    HAVING COUNT(*) > 1
)
GROUP BY r.Barcode_SKU, p.product_name, p.Category
ORDER BY Total_Reviews DESC

--שאילתה חמישית
DELETE FROM REVIEWS
WHERE IPAdress NOT IN(
    SELECT DISTINCT s.IPAddress
    FROM SEARCHES  AS s
    JOIN SEARCHES_OF AS so ON s.IPAddress = so.IPAddress AND s.searchDT = so.searchDT
    JOIN INCLUDES AS i ON so.Barcode_SKU = i.Barcode_SKU
    JOIN ORDERS AS o ON i.OrderNumber = o.OrderNumber
    JOIN SENDER_CUSTOMERS sc ON o.PhoneNumber = sc.PhoneNumber
)

--שאילתה שישית
SELECT DISTINCT p.Barcode_SKU, p.product_name, p.Category
INTO NOTSELLYET
FROM PRODUCTS AS p
WHERE p.Barcode_SKU IN (
    SELECT r.Barcode_SKU
    FROM REVIEWS AS r
    JOIN PRODUCTS AS p2 ON r.Barcode_SKU = p2.Barcode_SKU
    WHERE p2.Category like 'Best Seller'
)
EXCEPT
SELECT DISTINCT p.Barcode_SKU, p.product_name, p.Category
FROM PRODUCTS  AS p
JOIN INCLUDES AS i ON p.Barcode_SKU = i.Barcode_SKU
JOIN ORDERS AS o ON i.OrderNumber = o.OrderNumber

--שאילתה שביעית
SELECT s.StoreName, s.Email, s.PhoneNumber, o.OrderNumber, o.DateOrder, p.Price * i.Amount AS Order_Amount,
    RANK() OVER (PARTITION BY s.Email ORDER BY p.Price * i.Amount DESC) AS Order_Rank,
    DENSE_RANK() OVER (PARTITION BY s.Email ORDER BY p.Price * i.Amount DESC) AS Dense_Order_Rank,
    ROW_NUMBER() OVER (PARTITION BY s.Email ORDER BY p.Price * i.Amount DESC) AS Row_Num

FROM   STORES AS s JOIN MADE_BY AS mb ON s.Email = mb.Email JOIN ORDERS AS o ON mb.OrderNumber = o.OrderNumber
	JOIN  INCLUDES AS i ON o.OrderNumber = i.OrderNumber JOIN  PRODUCTS AS p ON i.Barcode_SKU = p.Barcode_SKU
ORDER BY    s.StoreName,  o.DateOrder;


--שאילתה שמינית
SELECT    p.Category,    p.Barcode_SKU,    p.product_Name,
    SUM(i.Amount) AS Total_Amount_Sold,
    RANK() OVER (PARTITION BY p.Category ORDER BY SUM(i.Amount) DESC) AS Category_Rank
FROM   PRODUCTS AS p JOIN  INCLUDES AS i ON p.Barcode_SKU = i.Barcode_SKU
GROUP BY  p.Category, p.Barcode_SKU, p.product_Name
ORDER BY     p.Category, Category_Rank


--דו"ח
WITH 
OrderTotals AS 
                      (
    SELECT  o.OrderNumber, mb.Email AS StoreEmail, 
            SUM(p.Price * i.Amount) AS TotalOrderAmount
    FROM  ORDERS AS o JOIN MADE_BY AS mb ON o.OrderNumber = mb.OrderNumber
    JOIN INCLUDES AS i ON o.OrderNumber = i.OrderNumber
    JOIN  PRODUCTS AS p ON i.Barcode_SKU = p.Barcode_SKU
    GROUP BY  o.OrderNumber, mb.Email
                     ), 
      StoreOrderSummary AS (
    SELECT StoreEmail, COUNT(DISTINCT OrderNumber) AS TotalOrders,
        SUM(TotalOrderAmount) AS TotalSales
    FROM  OrderTotals
    GROUP BY  StoreEmail
                           ),
 ProductSales AS (
    SELECT p.Barcode_SKU, mb.Email AS StoreEmail,
        SUM(i.Amount) AS TotalQuantitySold
    FROM  PRODUCTS AS p JOIN INCLUDES AS i ON p.Barcode_SKU = i.Barcode_SKU
    JOIN ORDERS AS o ON i.OrderNumber = o.OrderNumber
    JOIN  MADE_BY AS mb ON o.OrderNumber = mb.OrderNumber
    GROUP BY p.Barcode_SKU, mb.Email
                 ), 
TopProducts AS (
    SELECT StoreEmail, Barcode_SKU, TotalQuantitySold, 
      RANK() OVER (PARTITION BY StoreEmail 
      ORDER BY TotalQuantitySold DESC) AS ProductRank
    FROM ProductSales
                ), 
CustomerActivity AS (
    SELECT  sc.Email AS CustomerEmail, mb.Email AS StoreEmail,
        COUNT(o.OrderNumber) AS TotalOrders
    FROM  SENDER_CUSTOMERS AS sc JOIN ORDERS AS o ON sc.PhoneNumber = o.PhoneNumber JOIN MADE_BY AS mb ON o.OrderNumber = mb.OrderNumber
    GROUP BY 
        sc.Email, mb.Email
)
SELECT s.StoreName, s.Email AS StoreEmail, sos.TotalOrders, sos.TotalSales,
    tp.Barcode_SKU AS TopProductSKU, tp.TotalQuantitySold AS TopProductQuantitySold,  ca.CustomerEmail AS TopCustomerEmail,
    ca.TotalOrders AS TopCustomerOrders
FROM STORES AS s JOIN  StoreOrderSummary AS sos ON s.Email = sos.StoreEmail
LEFT JOIN  TopProducts AS tp ON s.Email = tp.StoreEmail AND tp.ProductRank = 1
LEFT JOIN CustomerActivity AS ca ON s.Email = ca.StoreEmail
ORDER BY s.StoreName;















