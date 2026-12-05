/* =============================
Superstore database 
star shema, 8 tables
================================ */

IF DB_ID(N'SuperstoreDB') IS NULL
    CREATE DATABASE SuperstoreDB;
GO

USE SuperstoreDB;
GO

/* ---- drop table if exists ---- */
DROP TABLE IF EXISTS dbo.fact_order_detail;
DROP TABLE IF EXISTS dbo.dim_returned;
DROP TABLE IF EXISTS dbo.dim_geography;
DROP TABLE IF EXISTS dbo.dim_shipping;
DROP TABLE IF EXISTS dbo.dim_order;
DROP TABLE IF EXISTS dbo.dim_product;
DROP TABLE IF EXISTS dbo.dim_customer;
DROP TABLE IF EXISTS dbo.dim_date;
GO

/* ============= create Dimensions ========== */
CREATE TABLE dbo.dim_customer (
    Customer_ID    VARCHAR(10)   NOT NULL,
    Customer_Name  NVARCHAR(50)  NOT NULL,
    Segment        VARCHAR(20)   NULL,
    CONSTRAINT PK_dim_customer PRIMARY KEY (Customer_ID)
);

/* ----- dim product ----- */
CREATE TABLE dbo.dim_product (
    Product_ID     VARCHAR(20)   NOT NULL,
    Product_Name   NVARCHAR(200) NULL,
    Category       VARCHAR(30)   NULL,
    Sub_Category   VARCHAR(30)   NULL,
    CONSTRAINT PK_dim_product PRIMARY KEY (Product_ID)
);

/* ----- dim date ----- */
CREATE TABLE dbo.dim_date (
    Date_ID        VARCHAR(10)   NOT NULL,
    Order_Date     DATE          NOT NULL,
    [Year]         SMALLINT      NOT NULL,
    [Quarter]      TINYINT       NOT NULL,
    [Month]        TINYINT       NOT NULL,
    Month_Name     VARCHAR(12)   NOT NULL,
    Is_Weekend     BIT           NOT NULL,
    Day_of_Month   TINYINT       NOT NULL,
    Day_of_Week    TINYINT       NOT NULL,   -- 0 = Sunday ... 6 = Saturday
    CONSTRAINT PK_dim_date PRIMARY KEY (Date_ID)
);

/* ----- dim order ----- */
CREATE TABLE dbo.dim_order (
    Order_ID       VARCHAR(20)   NOT NULL,
    Customer_ID    VARCHAR(10)   NULL,
    Market         VARCHAR(20)   NULL,
    CONSTRAINT PK_dim_order PRIMARY KEY (Order_ID),
    CONSTRAINT FK_order_customer FOREIGN KEY (Customer_ID)
        REFERENCES dbo.dim_customer (Customer_ID)
);

/* ----- dim shiping ----- */
CREATE TABLE dbo.dim_shipping (
    Ship_ID        VARCHAR(10)   NOT NULL,
    Order_ID       VARCHAR(20)   NOT NULL,
    Ship_Mode      VARCHAR(20)   NOT NULL,
    Ship_Date      DATE          NOT NULL,
    CONSTRAINT PK_dim_shipping PRIMARY KEY (Ship_ID),
    CONSTRAINT UQ_shipping_order UNIQUE (Order_ID),
    CONSTRAINT FK_shipping_order FOREIGN KEY (Order_ID)
        REFERENCES dbo.dim_order (Order_ID)
);

/* ----- dim geography ----- */
CREATE TABLE dbo.dim_geography (
    Geography_ID   VARCHAR(10)   NOT NULL,
    Order_ID       VARCHAR(20)   NOT NULL,
    [State]        NVARCHAR(60)  NULL,
    Country        NVARCHAR(60)  NULL,
    Region         VARCHAR(30)   NULL,
    City           NVARCHAR(60)  NULL,
    Latitude       DECIMAL(10,7) NULL,
    Longitude      DECIMAL(10,7) NULL,
    CONSTRAINT PK_dim_geography PRIMARY KEY (Geography_ID),
    CONSTRAINT FK_geography_order FOREIGN KEY (Order_ID)
        REFERENCES dbo.dim_order (Order_ID)
);

/* ----- dim returned ----- */
CREATE TABLE dbo.dim_returned (
    Order_ID       VARCHAR(20)   NOT NULL,
    CONSTRAINT PK_dim_returned PRIMARY KEY (Order_ID),
    CONSTRAINT FK_returned_order FOREIGN KEY (Order_ID)
        REFERENCES dbo.dim_order (Order_ID)
);

/* ----- create fact ----- */
CREATE TABLE dbo.fact_order_detail (
    Row_ID         INT           NOT NULL,
    Order_ID       VARCHAR(20)   NOT NULL,
    Product_ID     VARCHAR(20)   NOT NULL,
    Customer_ID    VARCHAR(10)   NOT NULL,
    Sales          DECIMAL(12,3) NOT NULL,
    Quantity       SMALLINT      NOT NULL,
    Discount       DECIMAL(4,2)  NULL,
    Profit         DECIMAL(12,3) NULL,
    Geography_ID   VARCHAR(10)   NOT NULL,
    Shipping_Cost  DECIMAL(12,3) NULL,
    Ship_ID        VARCHAR(10)   NOT NULL,
    Order_Date_ID  VARCHAR(10)   NOT NULL,
    CONSTRAINT PK_fact_order_detail PRIMARY KEY (Row_ID),
    CONSTRAINT FK_fact_order    FOREIGN KEY (Order_ID)      REFERENCES dbo.dim_order (Order_ID),
    CONSTRAINT FK_fact_product  FOREIGN KEY (Product_ID)    REFERENCES dbo.dim_product (Product_ID),
    CONSTRAINT FK_fact_customer FOREIGN KEY (Customer_ID)   REFERENCES dbo.dim_customer (Customer_ID),
    CONSTRAINT FK_fact_geo      FOREIGN KEY (Geography_ID)  REFERENCES dbo.dim_geography (Geography_ID),
    CONSTRAINT FK_fact_ship     FOREIGN KEY (Ship_ID)       REFERENCES dbo.dim_shipping (Ship_ID),
    CONSTRAINT FK_fact_date     FOREIGN KEY (Order_Date_ID) REFERENCES dbo.dim_date (Date_ID)
);
GO

CREATE INDEX IX_fact_order    ON dbo.fact_order_detail (Order_ID);
CREATE INDEX IX_fact_product  ON dbo.fact_order_detail (Product_ID);
CREATE INDEX IX_fact_customer ON dbo.fact_order_detail (Customer_ID);
CREATE INDEX IX_fact_geo      ON dbo.fact_order_detail (Geography_ID);
CREATE INDEX IX_fact_ship     ON dbo.fact_order_detail (Ship_ID);
CREATE INDEX IX_fact_date     ON dbo.fact_order_detail (Order_Date_ID);
GO

PRINT 'SuperstoreDB schema created.'
GO
