import sqlite3
import pandas as pd


# --------- Reading datasets -----------------
customer = pd.read_csv("dim_customer.csv")
product = pd.read_csv("dim_product.csv")
order = pd.read_csv("dim_order.csv")
shipping = pd.read_csv("dim_shipping.csv")
date = pd.read_csv("dim_date.csv")
geography = pd.read_csv("dim_geography.csv")
returned = pd.read_csv("dim_returned.csv")
fact = pd.read_excel("fact_order_detail.xlsx")


# ----------- Database (SQLlite) ------------
"""
Creating a database
Creating tables
insert data into a tables
"""

conn = sqlite3.connect("superstore.db")
cursor = conn.cursor()

cursor.execute("PRAGMA foreign_keys = ON;")

# To prevent the file from being re-executed
cursor.executescript("""
DROP TABLE IF EXISTS fact_order_detail;
DROP TABLE IF EXISTS dim_returned;
DROP TABLE IF EXISTS dim_geography;
DROP TABLE IF EXISTS dim_shipping;
DROP TABLE IF EXISTS dim_order;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_date;
""")

# -------- Customer ---------
cursor.execute("""
CREATE TABLE IF NOT EXISTS dim_customer(
    Customer_ID TEXT PRIMARY KEY,
    Customer_Name TEXT NOT NULL,
    Segment TEXT
    ); """)

cursor.executemany("""
INSERT INTO dim_customer(
    Customer_ID, Customer_Name, Segment)
VALUES (?, ?, ?)
""", customer.values.tolist())

print("dim_customer created and loaded.")

# -------- Product -----------
cursor.execute("""
CREATE TABLE IF NOT EXISTS dim_product(
    Product_ID TEXT PRIMARY KEY,
    Product_Name TEXT,
    Category TEXT,
    Sub_Category TEXT
    ); """)

cursor.executemany("""
INSERT INTO dim_product(
    Product_ID, Product_Name, Category, Sub_Category)
VALUES (?, ?, ?, ?)
""", product.values.tolist())

print("dim_product created and loaded.")

# ----------- Order ------------
cursor.execute("""
CREATE TABLE IF NOT EXISTS dim_order(
    Order_ID TEXT PRIMARY KEY,
    Customer_ID TEXT,
    Market TEXT,
    FOREIGN KEY (Customer_ID)
        REFERENCES dim_customer(Customer_ID)
    ); """)

cursor.executemany("""
INSERT INTO dim_order(
    Order_ID, Customer_ID, Market)
VALUES (?, ?, ?)
""", order.values.tolist())

print("dim_order created and loaded.")

# ----------- Shipping ------------
cursor.execute("""
CREATE TABLE IF NOT EXISTS dim_shipping(
    Ship_ID TEXT PRIMARY KEY,
    Order_ID TEXT UNIQUE,
    Ship_Mode TEXT,
    Ship_Date DATE,
    FOREIGN KEY (Order_ID)
        REFERENCES dim_order(Order_ID)
    ); """)

cursor.executemany("""
INSERT INTO dim_shipping(
        Ship_ID, Order_ID, Ship_Mode, Ship_Date)
VALUES (?, ?, ?, ?)
""", shipping.values.tolist())

print("dim_shipping created and loaded.")

# --------- Geography ----------
cursor.execute("""
CREATE TABLE IF NOT EXISTS dim_geography(
    Geography_ID TEXT PRIMARY KEY,
    Order_ID TEXT,
    State TEXT,
    Country TEXT,
    Region TEXT,
    City TEXT,
    Latitude REAL,
    Longitude REAL,
    FOREIGN KEY (Order_ID)
        REFERENCES dim_order(Order_ID)
    ); """)

cursor.executemany("""
INSERT INTO dim_geography(
    Geography_ID, Order_ID, State, Country, Region, City, Latitude, Longitude)
VALUES (?, ?, ?, ?, ?, ?, ?, ?)
""", geography.values.tolist())

print("dim_geography created and loaded.")

# ---------- Date ------------
cursor.execute("""
CREATE TABLE IF NOT EXISTS dim_date(
    Date_ID TEXT PRIMARY KEY,
    Order_Date DATE,
    Year INTEGER,
    Quarter INTEGER,
    Month INTEGER,
    Month_Name TEXT,
    Is_Weekend INTEGER,
    Day_of_Month INTEGER,
    Day_of_Week INTEGER           
    ); """)

cursor.executemany("""
INSERT INTO dim_date(
    Date_ID, Order_Date, Year, Quarter, Month, Month_Name, Is_Weekend, Day_of_Month, Day_of_Week)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
""", date.values.tolist())

print("dim_date created and loaded.")

# -------- Returned -----------
cursor.execute("""
CREATE TABLE IF NOT EXISTS dim_returned(       
    Order_ID TEXT PRIMARY KEY
    ); """)

cursor.executemany("""
INSERT INTO dim_returned(
    Order_ID)
VALUES (?)
""", returned.values.tolist())

print("dim_returned created and loaded.")

# -------- Fact ------------
cursor.execute("""
CREATE TABLE IF NOT EXISTS fact_order_detail(
    Row_ID INTEGER PRIMARY KEY,
    Order_ID TEXT NOT NULL,
    Product_ID TEXT NOT NULL,
    Customer_ID TEXT NOT NULL,
    Sales REAL NOT NULL,
    Quantity INTEGER NOT NULL,
    Discount REAL,
    Profit REAL,
    Geography_ID TEXT NOT NULL,
    Shipping_Cost REAL,
    Ship_ID TEXT NOT NULL,
    Order_Date_ID TEXT NOT NULL,
    FOREIGN KEY (Order_ID)
        REFERENCES dim_order(Order_ID),
    FOREIGN KEY (Product_ID)
        REFERENCES dim_product(Product_ID),
    FOREIGN KEY (Customer_ID)
        REFERENCES dim_customer(Customer_ID),
    FOREIGN KEY (Order_Date_ID)
        REFERENCES dim_date(Date_ID),
    FOREIGN KEY (Ship_ID)
        REFERENCES dim_shipping(Ship_ID),
    FOREIGN KEY (Geography_ID)
        REFERENCES dim_geography(Geography_ID)
    );""")

cursor.executemany("""
INSERT INTO fact_order_detail(
    Row_ID,
    Order_ID,
    Product_ID,
    Customer_ID,
    Sales,
    Quantity,
    Discount,
    Profit,
    Geography_ID,  
    Shipping_Cost,
    Ship_ID,
    Order_Date_ID
)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
""", fact.values.tolist())

print("fact_order_detail created and loaded.")

# -------------- Create Index -------------------
cursor.execute("CREATE INDEX IF NOT EXISTS idx_fact_customer ON fact_order_detail(Customer_ID);")
cursor.execute("CREATE INDEX IF NOT EXISTS idx_fact_product ON fact_order_detail(Product_ID);")
cursor.execute("CREATE INDEX IF NOT EXISTS idx_fact_order ON fact_order_detail(Order_ID);")
cursor.execute("CREATE INDEX IF NOT EXISTS idx_fact_date ON fact_order_detail(Order_Date_ID);")
cursor.execute("CREATE INDEX IF NOT EXISTS idx_fact_geo ON fact_order_detail(Geography_ID);")
cursor.execute("CREATE INDEX IF NOT EXISTS idx_fact_ship ON fact_order_detail(Ship_ID);")
print("Indexes created.")

# ----------- Commite and Close ---------------
conn.commit()
conn.close()
print("\n ✅ Superstore database created successfully.")
















