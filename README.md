# Superstore Ship Mode Prediction

An end-to-end data analytics and machine learning project built on the Global Superstore dataset. It covers relational database design (SQL Server and SQLite), SQL analytics, supervised machine learning, and a Power BI dashboard, with the goal of predicting the shipping mode of customer orders.

---

## Dashboard Preview

### Dashboard Overview
![superstore dashboard Overview](images/overview.png)

### Ship Mode Prediction
![prediction](images/predictions.png)

---

## Key Findings

- Standard Class is 59.96% of all orders, followed by Second Class (19.95%), First Class (14.85%) and Same Day (5.24%).
- Shipping time almost determines the ship mode: Same Day ships in 0-1 days, First Class in 1-3, Second Class in 2-5 and Standard Class in 4-7 days.
- Shipping cost depends on the ship mode: about 39 per order for Standard Class vs about 84 for Same Day (8.1% vs 17.4% of sales).
- Ship mode is hard to predict from order attributes. The best models reach about 61% accuracy, only slightly above the 60.1% of always predicting "Standard Class" (see Results).

---
## Project Overview

The main objective is to predict the shipping mode (Ship Mode) of each order based on customer, product order, and geographic features.

The project follows a complete data workflow:

- data loading and preprocessing
- exploratory data analysis (EDA)
- relational database design (star schema) in SQL Server and SQLite
- SQL-based analysis with joins, CTEs and window functions
- feature engineering and class imbalance handling (SMOTE)
- machine learning model training and evaluation
- exporting the test set for the Power BI dashboard

---

## Dataset

The dataset is derived from the Global Superstore data and includes:

- Customer information
- Product details
- Order records
- Shipping details
- Geographic data
- Return status
All tables are integrated through relational keys in the SQLite database

---

## Database Design 
A star schema structures the data: one fact table and seven dimension tables.

- **Fact table**: fact_order_detail (one row per order line)
- **Dimensions**: dim_customer, dim_product, dim_order, dim_shipping, dim_geography, dim_date, dim_returned

![ERD](images/erd.png)
The schema was first built in SQLite (create_database.py) and then ported to SQL Server (primary keys, foreign keys, indexes, typed columns).

--- 

## Target Variable

- **Ship Mode**

This is a multi-class classification problem, where the model predicts the shipping method for each order

---

## Modeling Approach:

Features: sales, quantity, discount, profit, segment, category + sub-category, region + market, and date features (year, month, day, weekday, season, weekend and month-start/end flags).

Excluded on purpose: Ship_Date and Shipping_Cost. Both are results of the chosen ship mode (see Key Findings), so using them would leak the answer.

**Preprocessing**:

- checked missing values and duplicates (none found)
- one-hot encoding for categorical columns
- RobustScaler for numeric columns

**Imbalance handling**: SMOTE, applied to the training set only.

**Models**: Random Forest and XGBoost, tuned with GridSearchCV.

**Evaluation metrics**: 
- accuracy
-  precision
- recall,
- F1 score (weighted and macro)
- confusion matrix
---

## Power BI Dashboard

A Power BI dashboard is included to support:
- high-level analysis of shipping behavior
- comparison of ship mode distributions
- visualization of model performance metrics

The dashboard complements the machine learning workflow and is intended for presentation and exploration rather than detailed model development.

---

## Output Files

- `Product_Sales_Info.xlsx` — cleaned and merged dataset used for analysis
- `ship_mode_prediction_dashboard.pbix` — Power BI dashboard file

---

## Technologies Used

- **Python**: Pandas, NumPy, Scikit-learn, Imbalanced-learn (SMOTE), XGBoost, Matplotlib, Seaborn, Plotly, pyodbc.
- SQL Server (T-SQL), SQLite
- Power BI

---

## Installation

Install the required Python packages:
```bash
pip install -r requirements.txt
