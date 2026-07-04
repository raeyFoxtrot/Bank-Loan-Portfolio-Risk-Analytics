import sqlite3
import pandas as pd
import os

db_path = "bank_loans.db"
csv_path = "bank_loans.csv"

if os.path.exists(db_path):
    print(f"Removing existing {db_path} to re-initialize...")
    os.remove(db_path)

print(f"Reading data from {csv_path}...")
if not os.path.exists(csv_path):
    print("Error: bank_loans.csv does not exist. Please run generate_data.py first.")
    exit(1)

df = pd.read_csv(csv_path)

# Open connection to SQLite
conn = sqlite3.connect(db_path)
cursor = conn.cursor()

print("Creating table bank_loans in SQLite...")
# Create table matching schema
# Columns: id, address_state, application_type, emp_length, emp_title, grade, sub_grade, home_ownership,
# annual_income, income_verification, issue_date, loan_status, purpose, term, int_rate, installment,
# loan_amount, total_payment, dti, default_probability, risk_category
cursor.execute("""
CREATE TABLE IF NOT EXISTS bank_loans (
    id INTEGER PRIMARY KEY,
    address_state TEXT,
    application_type TEXT,
    emp_length TEXT,
    emp_title TEXT,
    grade TEXT,
    sub_grade TEXT,
    home_ownership TEXT,
    annual_income REAL,
    income_verification TEXT,
    issue_date TEXT,
    loan_status TEXT,
    purpose TEXT,
    term TEXT,
    int_rate REAL,
    installment REAL,
    loan_amount REAL,
    total_payment REAL,
    dti REAL,
    default_probability REAL,
    risk_category TEXT
);
""")

# Build index for faster querying
cursor.execute("CREATE INDEX IF NOT EXISTS idx_loan_status ON bank_loans(loan_status);")
cursor.execute("CREATE INDEX IF NOT EXISTS idx_grade ON bank_loans(grade);")
cursor.execute("CREATE INDEX IF NOT EXISTS idx_issue_date ON bank_loans(issue_date);")

# Load dataframe to SQLite
print("Loading data into database...")
df.to_sql("bank_loans", conn, if_exists="append", index=False)
conn.commit()

print(f"Database successfully created and populated: {db_path}")

# Run some diagnostic queries
print("\n--- Diagnostic Queries ---")
# 1. Total Applications
cursor.execute("SELECT COUNT(*) FROM bank_loans;")
total_apps = cursor.fetchone()[0]
print(f"Total Applications loaded: {total_apps:,}")

# 2. Total Funded Amount vs Total Received Amount
cursor.execute("SELECT SUM(loan_amount), SUM(total_payment) FROM bank_loans;")
funded, received = cursor.fetchone()
print(f"Total Funded Amount: ${funded:,.2f}")
print(f"Total Received Amount: ${received:,.2f}")

# 3. Good vs Bad Loan count
cursor.execute("""
SELECT 
    SUM(CASE WHEN loan_status IN ('Fully Paid', 'Current') THEN 1 ELSE 0 END) as good_loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) as bad_loans
FROM bank_loans;
""")
good, bad = cursor.fetchone()
print(f"Healthy Loans (Fully Paid / Current): {good:,} ({(good/total_apps)*100:.1f}%)")
print(f"Bad Loans (Charged Off / Default): {bad:,} ({(bad/total_apps)*100:.1f}%)")

# 4. Average predictions by actual loan status
cursor.execute("""
SELECT loan_status, COUNT(*), AVG(default_probability) * 100
FROM bank_loans
GROUP BY loan_status;
""")
print("\nMachine Learning Probability Breakdown by Actual Status:")
for row in cursor.fetchall():
    print(f" - {row[0]}: Count = {row[1]:,}, Avg Predicted Default Prob = {row[2]:.2f}%")

conn.close()
print("\nSetup complete! SQLite database is ready.")
