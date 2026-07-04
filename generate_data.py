import pandas as pd
import numpy as np
import datetime

# Set seed for reproducibility
np.random.seed(42)

# Configuration
n_records = 38500

print(f"Generating {n_records} synthetic bank loan records...")

# 1. Generate unique Loan IDs (7-digit number starting at 1000000)
loan_ids = np.arange(1000000, 1000000 + n_records)

# 2. States distribution (representing major US states with realistic weights)
states = ['CA', 'NY', 'TX', 'FL', 'IL', 'PA', 'OH', 'GA', 'NC', 'MI', 'NJ', 'VA', 'WA', 'AZ', 'MA', 'CO', 'MD', 'TN', 'IN', 'MO']
state_weights = [0.15, 0.11, 0.10, 0.08, 0.06, 0.05, 0.04, 0.04, 0.04, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03]
address_states = np.random.choice(states, size=n_records, p=state_weights)

# 3. Application Type (95% Individual, 5% Joint)
app_types = np.random.choice(['Individual', 'Joint App'], size=n_records, p=[0.95, 0.05])

# 4. Employment length
emp_lengths = np.random.choice(
    ['< 1 year', '1 year', '2 years', '3 years', '4 years', '5 years', '6 years', '7 years', '8 years', '9 years', '10+ years'],
    size=n_records,
    p=[0.08, 0.06, 0.08, 0.07, 0.06, 0.07, 0.05, 0.05, 0.05, 0.04, 0.39]
)

# 5. Employment titles (popular categories)
emp_titles = np.random.choice(
    ['Manager', 'Teacher', 'Registered Nurse', 'Sales', 'Supervisor', 'Owner', 'Project Manager', 'Office Manager', 'Driver', 'Engineer', 'Accountant', 'Administrative Assistant', 'Analyst', 'Consultant', 'Technician'],
    size=n_records
)

# 6. Grades and subgrades (A is lowest risk, G is highest risk)
grades = ['A', 'B', 'C', 'D', 'E', 'F', 'G']
grade_weights = [0.18, 0.28, 0.26, 0.15, 0.08, 0.04, 0.01]
selected_grades = np.random.choice(grades, size=n_records, p=grade_weights)
sub_grades = [g + str(np.random.randint(1, 6)) for g in selected_grades]

# 7. Home ownership
homes = np.random.choice(['RENT', 'MORTGAGE', 'OWN', 'OTHER'], size=n_records, p=[0.42, 0.48, 0.098, 0.002])

# 8. Annual income (Log-normal distribution to make it look realistic, median around 65k)
annual_incomes = np.random.lognormal(mean=11.1, sigma=0.45, size=n_records).round(-2)
# Cap annual incomes between 15,000 and 350,000 for realistic boundaries
annual_incomes = np.clip(annual_incomes, 15000, 350000)

# 9. Income Verification status
verifications = np.random.choice(['Verified', 'Source Verified', 'Not Verified'], size=n_records, p=[0.35, 0.38, 0.27])

# 10. Loan Purpose
purposes = np.random.choice(
    ['debt_consolidation', 'credit_card', 'home_improvement', 'major_purchase', 'small_business', 'car', 'medical', 'wedding', 'moving', 'house', 'vacation', 'educational'],
    size=n_records,
    p=[0.58, 0.22, 0.06, 0.03, 0.02, 0.02, 0.02, 0.01, 0.01, 0.01, 0.01, 0.01]
)

# 12. Interest Rate (Highly correlated with loan grade)
# Base rate + variance based on grade
base_rates = {
    'A': (5.0, 8.5),
    'B': (9.0, 12.5),
    'C': (13.0, 16.5),
    'D': (17.0, 20.5),
    'E': (21.0, 24.5),
    'F': (25.0, 28.5),
    'G': (29.0, 34.0)
}
int_rates = []
for g in selected_grades:
    low, high = base_rates[g]
    rate = np.random.uniform(low, high) / 100.0
    int_rates.append(round(rate, 4))
int_rates = np.array(int_rates)

# 13. Loan Amount (Correlated with annual income, capped between $1k and $40k)
loan_amounts = []
for inc in annual_incomes:
    ideal_loan = inc * np.random.uniform(0.10, 0.28)
    loan_amount = int(np.clip(ideal_loan, 1000, 40000) / 100) * 100
    loan_amounts.append(loan_amount)
loan_amounts = np.array(loan_amounts)

# 11. Loan Term (36 months: 73%, 60 months: 27%)
terms = np.random.choice([36, 60], size=n_records, p=[0.73, 0.27])

# 14. Installment (Monthly payment using standard amortization formula)
# PMT = P * r * (1+r)^n / ((1+r)^n - 1)
installments = []
for la, ir, t in zip(loan_amounts, int_rates, terms):
    r_monthly = ir / 12.0
    pmt = la * r_monthly * (1 + r_monthly)**t / ((1 + r_monthly)**t - 1)
    installments.append(round(pmt, 2))
installments = np.array(installments)

# 15. Issue Date (Dates distributed throughout 2021 to show monthly growth trends)
months = pd.date_range(start='2021-01-01', end='2021-12-31', freq='MS')
month_weights = [0.05, 0.06, 0.07, 0.07, 0.08, 0.08, 0.09, 0.09, 0.10, 0.10, 0.11, 0.10]
issue_dates = np.random.choice(months, size=n_records, p=month_weights)
issue_dates_str = pd.to_datetime(issue_dates).strftime('%Y-%m-%d').tolist()

# 16. Debt-to-Income (DTI) ratio (percentage of monthly debt payments over monthly income)
# Make DTI slightly higher for lower grade loans
dtis = []
for g in selected_grades:
    shift = grades.index(g) * 1.5
    dti = np.random.beta(a=2, b=5) * 45.0 + shift
    dtis.append(round(np.clip(dti, 2.0, 40.0), 2))
dtis = np.array(dtis)

# 17. Loan Status (Fully Paid, Current, Charged Off)
loan_statuses = []
for g, dti, ir in zip(selected_grades, dtis, int_rates):
    prob_default = 0.05
    grade_factor = grades.index(g) * 0.045
    dti_factor = (dti / 40.0) * 0.08
    ir_factor = ir * 0.1
    
    total_prob_default = prob_default + grade_factor + dti_factor + ir_factor
    total_prob_default = np.clip(total_prob_default, 0.02, 0.45)
    
    status_choice = np.random.choice(
        ['Charged Off', 'Fully Paid', 'Current'],
        p=[total_prob_default, (1.0 - total_prob_default) * 0.82, (1.0 - total_prob_default) * 0.18]
    )
    loan_statuses.append(status_choice)

# 18. Total Payment (Total amount paid back by the borrower)
total_payments = []
for status, la, inst, ir, t in zip(loan_statuses, loan_amounts, installments, int_rates, terms):
    if status == 'Fully Paid':
        multiplier = np.random.uniform(1.05, 1.25) if t == 36 else np.random.uniform(1.10, 1.45)
        total_payments.append(round(la * multiplier, 2))
    elif status == 'Current':
        total_payments.append(round(la * np.random.uniform(0.15, 0.80), 2))
    else:  # Charged Off
        total_payments.append(round(la * np.random.uniform(0.05, 0.45), 2))
total_payments = np.array(total_payments)

# Construct DataFrame
df = pd.DataFrame({
    'id': loan_ids,
    'address_state': address_states,
    'application_type': app_types,
    'emp_length': emp_lengths,
    'emp_title': emp_titles,
    'grade': selected_grades,
    'sub_grade': sub_grades,
    'home_ownership': homes,
    'annual_income': annual_incomes,
    'income_verification': verifications,
    'issue_date': issue_dates_str,
    'loan_status': loan_statuses,
    'purpose': purposes,
    'term': [f"{t} months" for t in terms],
    'int_rate': int_rates,
    'installment': installments,
    'loan_amount': loan_amounts,
    'total_payment': total_payments,
    'dti': dtis
})

# Save to CSV
output_path = 'bank_loans.csv'
df.to_csv(output_path, index=False)
print(f"Dataset successfully created and saved to {output_path} ({df.shape[0]} rows, {df.shape[1]} columns)")
