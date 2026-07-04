# Bank Loan Portfolio Analytics and Risk Modeling

This project implements a complete data analytics pipeline for a consumer loan book, combining Python scripting, machine learning classification, SQL databases, and business intelligence (BI) visualization. 

It generates a synthetic dataset of **38,500 consumer loans** with realistic distributions (correlating credit grades, interest rates, and loan statuses), runs a machine learning classifier to predict defaults, loads the data into SQLite/MySQL, and prepares queries for interactive Tableau dashboards.

---

## What This Project Solves

* **Financial KPIs**: Tracks total applications, total funds disbursed, total payments recovered, and debt-to-income (DTI) metrics.
* **Credit Risk Assessment**: Identifies the portfolio's split between healthy loans (Fully Paid / Current) and bad loans (Charged Off).
* **Machine Learning Classification**: Identifies risk factors by building a default prediction model. It uses borrower profiles to classify loans into Low, Medium, and High Risk before defaults occur.
* **Geographical & Segment Concentrations**: Highlights risk concentrations across different US states, loan terms, and employment classes.
* **Interactive Dashboards**: Employs Tableau to build visual panels representing Executive Summary, Overview Trends, and granular Details.

---

## Machine Learning Default Prediction

The script `ml_predict.py` trains two models to predict whether a borrower will default (`loan_status` = `Charged Off`) based on metrics like DTI, interest rate, annual income, loan amount, and credit grade.

1. **Baseline Model (Ridge Classifier)**: Uses L2-regularized linear classification, yielding an Average Precision (AP) score of **~71%**.
2. **Advanced Model (Random Forest Classifier)**: Captures non-linear relationships and interactions, improving the Average Precision (AP) score to **~80%**.

The Random Forest model exports predicted default probabilities back into the database. These probabilities are categorized into three risk buckets:
* **Low Risk**: Default probability < 15%
* **Medium Risk**: Default probability 15% to 30%
* **High Risk**: Default probability > 30%

This allows Tableau to slice portfolio health by actual status and machine learning predicted risk.

---

## Repository Files

* `generate_data.py`: A Python script to generate the synthetic loan book data (`bank_loans.csv`) with correlated variables.
* `ml_predict.py`: Preprocesses the dataset, trains the ML classifiers, generates a Precision-Recall curve plot (`model_comparison.png`), and adds predictions to `bank_loans.csv`.
* `db_setup.py`: Imports the enriched CSV file into a local SQLite database (`bank_loans.db`) and executes verification queries.
* `queries.sql`: Contains 30 SQL queries to calculate metrics and breakdowns for the dashboards.
* `schema_mysql.sql`: MySQL schema setup script with indexes and CSV importing guidelines.
* `tableau_guide.md`: Step-by-step instructions for connecting the data, creating calculated fields, and building the three visual dashboards in Tableau.

---

## Setup & Running Guide

### 1. Requirements
Make sure you have Python 3 installed along with pandas, numpy, scikit-learn, and matplotlib:
```bash
pip install pandas numpy scikit-learn matplotlib
```

### 2. Generate Data and Run Machine Learning
Run the generator script to create the raw loan dataset, then run the ML script to train the models, generate the comparison plot, and output predictions:
```bash
python generate_data.py
python ml_predict.py
```
This produces `bank_loans.csv` (the dataset with predictions) and `model_comparison.png` (the Precision-Recall plot).

### 3. Load Data into SQLite (Local Testing)
Run the database setup script to compile the database file:
```bash
python db_setup.py
```
This generates `bank_loans.db` and runs validation queries directly in your terminal.

### 4. Load Data into MySQL
To import the data into a production MySQL instance:
```bash
mysql -u root -p < schema_mysql.sql
```
Then run the `LOAD DATA` command detailed in `schema_mysql.sql` to import `bank_loans.csv`.

### 5. Build Dashboards in Tableau
Follow the guide in `tableau_guide.md` to load the dataset into Tableau and build your interactive dashboards.
