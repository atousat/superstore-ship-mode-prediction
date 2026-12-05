/* =======================
Superstore analysis queries
========================== */

USE SuperstoreDB;
GO

-- Query1: Total number of orders                        
SELECT COUNT(DISTINCT Order_ID) AS Total_Orders
FROM dbo.fact_order_detail;

-- Query2: Total Sales                                    
SELECT ROUND(SUM(Sales), 2) AS Total_Sales
FROM dbo.fact_order_detail;

-- Query3: Sales of each category
SELECT p.Category, ROUND(SUM(f.Sales), 2) AS Total_Sales
FROM dbo.fact_order_detail f
    JOIN dbo.dim_product p
        ON f.Product_ID = p.Product_ID
GROUP BY p.Category
ORDER BY Total_Sales DESC;

-- Query4: Sales per country
SELECT g.Country, ROUND(SUM(f.Sales), 2) AS Total_Sales
FROM dbo.fact_order_detail f
    JOIN dbo.dim_geography g
        ON f.Geography_ID = g.Geography_ID
GROUP BY g.Country
ORDER BY Total_Sales DESC;

-- Query5: Profit of each customer segment
SELECT c.Segment, ROUND(SUM(f.Profit), 2) AS Total_Profit
FROM dbo.fact_order_detail f
    JOIN dbo.dim_customer c
        ON f.Customer_ID = c.Customer_ID
GROUP BY c.Segment;

-- Query6: Average discount by category
SELECT p.Category, ROUND(AVG(f.Discount), 2) AS Avg_Discount
FROM dbo.fact_order_detail f
    JOIN dbo.dim_product p
        ON f.Product_ID = p.Product_ID
GROUP BY p.Category;

-- Query7: Top 10 products by sales 
SELECT TOP 10 p.Product_Name, SUM(f.Sales) AS Total_Sales
FROM dbo.fact_order_detail f
    JOIN dbo.dim_product p
        ON f.Product_ID = p.Product_ID
GROUP BY p.Product_Name
ORDER BY Total_Sales DESC;

-- Query8: Product ranking by sales 
WITH Product_Sales AS (
    SELECT p.Product_Name, SUM(f.Sales) AS Total_Sales
    FROM dbo.fact_order_detail f
        JOIN dbo.dim_product p
            ON f.Product_ID = p.Product_ID
    GROUP BY p.Product_Name
)
SELECT TOP 20 Product_Name, Total_Sales,
       RANK() OVER (ORDER BY Total_Sales DESC) AS Ranking
FROM Product_Sales
ORDER BY Ranking;

-- Query9: Top 10 customers by sales
SELECT TOP 10 c.Customer_ID, c.Customer_Name, SUM(f.Sales) AS Total_Sales
FROM dbo.fact_order_detail f
    JOIN dbo.dim_customer c
        ON f.Customer_ID = c.Customer_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Sales DESC;

-- Query10: Profit range classification (per order line)
SELECT Profit_Level, COUNT(*) AS Number_of_Order_Lines
FROM (
    SELECT CASE
               WHEN Profit < 0    THEN 'Loss'
               WHEN Profit < 1000 THEN 'Low Profit'
               WHEN Profit < 2000 THEN 'Medium Profit'
               ELSE 'High Profit'
           END AS Profit_Level
    FROM dbo.fact_order_detail
) AS x
GROUP BY Profit_Level;

-- Query11: Percentage of returned orders                 
SELECT ROUND(100.0 * COUNT(DISTINCT r.Order_ID) / COUNT(DISTINCT f.Order_ID), 2) AS Return_Rate
FROM dbo.fact_order_detail f
    LEFT JOIN dbo.dim_returned r
        ON f.Order_ID = r.Order_ID;

-- Query12: Number and percentage of orders by ship mode
WITH ShipModeOrders AS (
    SELECT s.Ship_Mode, COUNT(DISTINCT f.Order_ID) AS Total_Orders
    FROM dbo.fact_order_detail f
        JOIN dbo.dim_shipping s
            ON f.Ship_ID = s.Ship_ID
    GROUP BY s.Ship_Mode
)
SELECT Ship_Mode, Total_Orders,
       ROUND(Total_Orders * 100.0 / SUM(Total_Orders) OVER (), 2) AS Order_Percentage
FROM ShipModeOrders
ORDER BY Total_Orders DESC;
GO
