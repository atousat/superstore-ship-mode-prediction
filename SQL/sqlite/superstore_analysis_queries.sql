-- Query1: Total number of orders
SELECT COUNT(DISTINCT Order_ID) AS Total_Orders
FROM fact_order_detail;

-- Query2: Total Sales
SELECT ROUND(SUM(Sales),2) AS Total_Sales
FROM fact_order_detail;

-- Query3: Sales of each category
SELECT p.Category, ROUND(SUM(f.Sales),2) AS Total_Sales
FROM fact_order_detail f
    JOIN dim_product p
        ON f.Product_ID = p.Product_ID
GROUP BY p.Category
ORDER BY Total_Sales DESC;

-- Query4: Sales per country
SELECT g.Country, ROUND(SUM(f.Sales),2) AS Total_Sales
FROM fact_order_detail f
    JOIN dim_geography g
        ON f.Geography_ID=g.Geography_ID
GROUP BY g.Country
ORDER BY Total_Sales DESC;

-- Query5: Profits of each customer segment
SELECT c.Segment, ROUND(SUM(f.Profit),2) AS Total_Profit
FROM fact_order_detail f
    JOIN dim_customer c
        ON f.Customer_ID=c.Customer_ID
GROUP BY c.Segment;

-- Query6: Average Discount by Category
SELECT p.Category, ROUND(AVG(f.Discount),2) Avg_Discount
FROM fact_order_detail f
    JOIN dim_product p
        ON f.Product_ID=p.Product_ID
GROUP BY p.Category;

-- Query7: Top 10 Products
SELECT p.Product_Name, SUM(f.Sales) Total_Sales
FROM fact_order_detail f
    JOIN dim_product p
        ON f.Product_ID=p.Product_ID
GROUP BY p.Product_Name
ORDER BY Total_Sales DESC
LIMIT 10;

-- Query8: Top Rated Products
SELECT Product_Name, Total_Sales,
       RANK() OVER(ORDER BY Total_Sales DESC) Ranking
FROM(
    SELECT p.Product_Name, SUM(f.Sales) Total_Sales
    FROM fact_order_detail f
        JOIN dim_product p
            ON f.Product_ID=p.Product_ID
    GROUP BY p.Product_Name
);

-- Query9: Top 10 Customers
SELECT c.Customer_Name, SUM(f.Sales) Total_Sales
FROM fact_order_detail f
    JOIN dim_customer c
        ON f.Customer_ID=c.Customer_ID
GROUP BY c.Customer_Name
ORDER BY Total_Sales DESC
LIMIT 10;

-- Query10: Profit range classification
SELECT
    CASE
        WHEN Profit<0 THEN 'Loss'
        WHEN Profit<1000 THEN 'Low Profit'
        WHEN Profit<2000 THEN 'Medium Profit'
        ELSE 'High Profit'
    END Profit_Level,
COUNT(*) Number_of_Orders
FROM fact_order_detail
GROUP BY Profit_Level;

-- Query11: Percentage of returned orders
SELECT
    ROUND(100.0 * COUNT(DISTINCT r.Order_ID) /COUNT(DISTINCT f.Order_ID),2)
        Return_Rate
FROM fact_order_detail f
    LEFT JOIN dim_returned r
    ON f.Order_ID=r.Order_ID;

--  Query12: Number and Percentage of Orders by Ship Mode
WITH ShipModeOrders AS (
    SELECT s.Ship_Mode, COUNT(DISTINCT f.Order_ID) AS Total_Orders
    FROM fact_order_detail f
        JOIN dim_shipping s
            ON f.Ship_ID = s.Ship_ID
    GROUP BY s.Ship_Mode
)

SELECT Ship_Mode, Total_Orders,
    ROUND(Total_Orders * 100.0 / SUM(Total_Orders) OVER (),2)
        AS Order_Percentage
FROM ShipModeOrders
ORDER BY Total_Orders DESC;


