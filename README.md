# Superstore Ship Mode Prediction

This project presents an end-to-end data analytics and machine learning pipeline built on the Global Superstore dataset.
It covers data engineering, relational database design (SQLite), SQL analytics, supervised machine learning, and Power BI visualization to predict the shipping mode of customer orders.

---

## Dashboard Preview

### Dashboard Overview
![superstore dashboard Overview](images/overview.png)

### Ship Mode Prediction
![prediction](images/predictions.png)

---
## Project Overview

The main objective is to predict the shipping mode (Ship Mode) of each order based on customer, product order, and geographic features.

The project follows a complete data workflow:

- data loading and preprocessing
- exploratory data analysis (EDA)
- feature engineering and transformation
- class imbalance handling using SMOTE
- relational database design using SQLite (star schema)
- SQL-based data analysis and querying
- machine learning model training and evaluation
- exporting processed data for Power BI dashboard visualization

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

## Database Design (SQLite)
A Star Schema relational database was designed to structure the Superstore data efficiently.
**Tables include**:
- Fact Table: Orders / Sales
- Dimension Tables:
  - Customers
  - Products
  - Geography
  - Shipping
  - Returns

![ERD](images/erd.png)
--- 

## Target Variable

- **Ship Mode**

This is a multi-class classification problem, where the model predicts the shipping method for each order

---

## Modeling Approach:

**Preprocessing**:
- Handling missing values
- Categorical encoding
- Feature scaling


**Imbalance Handling**:
- SMOTE (Synthetic Minority Over-sampling Technique)


**Models**:
- Random Forest Classifier
- XGBoost Classifier


**Evaluation Metrics**:
- Accuracy
- Precision
- Recall
- F1 Score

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

- Python
- Pandas, NumPy
- Scikit-learn
- Imbalanced-learn (SMOTE)
- XGBoost
- SQLite
- SQL
- Matplotlib, Seaborn
- Power BI

---

## Installation

Install the required Python packages:
```bash
pip install -r requirements.txt
