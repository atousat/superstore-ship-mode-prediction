/* =============================
   Superstore - Ship Mode analysis
   ============================= */
USE SuperstoreDB;
GO

/* ---------------- Create View: one row per order ---------------- */
CREATE OR ALTER VIEW dbo.vw_Orders AS
SELECT  o.Order_ID,
        o.Customer_ID,
        c.Segment,
        o.Market,
        g.Region,
        g.Country,
        d.Order_Date,
        s.Ship_Date,
        s.Ship_Mode,
        DATEDIFF(DAY, d.Order_Date, s.Ship_Date) AS Ship_Days,
        f.Items,
        f.Order_Sales,
        f.Order_Profit,
        f.Order_Shipping_Cost,
        CASE WHEN r.Order_ID IS NULL THEN 0 ELSE 1 END AS Is_Returned
FROM dbo.dim_order o
    JOIN dbo.dim_customer  c ON c.Customer_ID = o.Customer_ID
    JOIN dbo.dim_shipping  s ON s.Order_ID    = o.Order_ID
    JOIN dbo.dim_geography g ON g.Order_ID    = o.Order_ID
    JOIN (
        SELECT Order_ID,
               MIN(Order_Date_ID) AS Order_Date_ID,   -- one date per order
               COUNT(*)           AS Items,
               SUM(Sales)         AS Order_Sales,
               SUM(Profit)        AS Order_Profit,
               SUM(Shipping_Cost) AS Order_Shipping_Cost
        FROM dbo.fact_order_detail
        GROUP BY Order_ID
    ) f ON f.Order_ID = o.Order_ID
    JOIN dbo.dim_date d ON d.Date_ID = f.Order_Date_ID
    LEFT JOIN dbo.dim_returned r ON r.Order_ID = o.Order_ID;
GO

SELECT COUNT(*) AS rows_in_view FROM dbo.vw_Orders;      
GO

/* ---------------- Analysis queries ---------------- */

-- 1) Days between order and shipping, per ship mode
SELECT Ship_Mode,
       COUNT(*)                         AS Orders,
       MIN(Ship_Days)                   AS Min_Days,
       CAST(AVG(1.0 * Ship_Days) AS DECIMAL(5,2)) AS Avg_Days,
       MAX(Ship_Days)                   AS Max_Days
FROM dbo.vw_Orders
GROUP BY Ship_Mode
ORDER BY Avg_Days;

-- 2) Ship mode share inside each market
SELECT Market, Ship_Mode, COUNT(*) AS Orders,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY Market)
            AS DECIMAL(5,2)) AS Percentage_Within_Market
FROM dbo.vw_Orders
GROUP BY Market, Ship_Mode
ORDER BY Market, Orders DESC;

-- 3) Ship mode share inside each customer segment
SELECT Segment, Ship_Mode, COUNT(*) AS Orders,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY Segment)
            AS DECIMAL(5,2)) AS Percentage_Within_Segment
FROM dbo.vw_Orders
GROUP BY Segment, Ship_Mode
ORDER BY Segment, Orders DESC;

-- 4) Shipping cost per ship mode
SELECT Ship_Mode,
       CAST(AVG(Order_Shipping_Cost) AS DECIMAL(10,2))                          AS Avg_Shipping_Cost,
       CAST(100.0 * SUM(Order_Shipping_Cost) / NULLIF(SUM(Order_Sales), 0)
            AS DECIMAL(5,2))                                                    AS Percentage_Of_Sales
FROM dbo.vw_Orders
GROUP BY Ship_Mode
ORDER BY Avg_Shipping_Cost DESC;

-- 5) Return rate per ship mode
SELECT Ship_Mode,
       COUNT(*)                                                    AS Orders,
       SUM(Is_Returned)                                            AS Returned_Orders,
       CAST(100.0 * SUM(Is_Returned) / COUNT(*) AS DECIMAL(5,2))   AS Return_Rate_Percentage
FROM dbo.vw_Orders
GROUP BY Ship_Mode
ORDER BY Return_Rate_Percentage DESC;


-- 6) Each customer's favourite ship mode (ROW_NUMBER), then how many customers per mode
WITH Customer_Mode AS (
    SELECT Customer_ID, Ship_Mode, COUNT(*) AS Orders,
           ROW_NUMBER() OVER (PARTITION BY Customer_ID
                              ORDER BY COUNT(*) DESC, Ship_Mode) AS rn
    FROM dbo.vw_Orders
    GROUP BY Customer_ID, Ship_Mode
)
SELECT Ship_Mode AS Favourite_Mode, COUNT(*) AS Customers
FROM Customer_Mode
WHERE rn = 1
GROUP BY Ship_Mode
ORDER BY Customers DESC;

-- 7) Monthly sales with a running total inside each year
WITH Monthly AS (
    SELECT YEAR(Order_Date) AS Order_Year, MONTH(Order_Date) AS Order_Month,
           SUM(Order_Sales) AS Monthly_Sales
    FROM dbo.vw_Orders
    GROUP BY YEAR(Order_Date), MONTH(Order_Date)
)
SELECT Order_Year, Order_Month, ROUND(Monthly_Sales, 2) AS Monthly_Sales,
       ROUND(SUM(Monthly_Sales) OVER (PARTITION BY Order_Year
                                      ORDER BY Order_Month
                                      ROWS UNBOUNDED PRECEDING), 2) AS Year_To_Date_Sales
FROM Monthly
ORDER BY Order_Year, Order_Month;
GO
