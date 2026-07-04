-- ==========================================
-- SQL Queries for Bank Loan Portfolio Analytics
-- These queries support the 3-dashboard layout in Tableau
-- Database Dialect: MySQL / SQLite (compatible syntax used)
-- ==========================================

-- ==========================================
-- DASHBOARD 1: SUMMARY (Key Performance Indicators)
-- Note: MTD = Month-to-Date (December 2021 in our dataset)
--       PMTD = Previous Month-to-Date (November 2021 in our dataset)
-- ==========================================

-- 1. Total Loan Applications
SELECT COUNT(id) AS Total_Loan_Applications FROM bank_loans;

-- 2. MTD (Month-to-Date) Loan Applications
SELECT COUNT(id) AS MTD_Total_Loan_Applications 
FROM bank_loans 
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;
-- SQLite equivalent: WHERE strftime('%m', issue_date) = '12' AND strftime('%Y', issue_date) = '2021'

-- 3. PMTD (Previous Month-to-Date) Loan Applications
SELECT COUNT(id) AS PMTD_Total_Loan_Applications 
FROM bank_loans 
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;

-- 4. Total Funded Amount
SELECT SUM(loan_amount) AS Total_Funded_Amount FROM bank_loans;

-- 5. MTD Total Funded Amount
SELECT SUM(loan_amount) AS MTD_Total_Funded_Amount 
FROM bank_loans 
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 6. PMTD Total Funded Amount
SELECT SUM(loan_amount) AS PMTD_Total_Funded_Amount 
FROM bank_loans 
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;

-- 7. Total Amount Received (Payments collected)
SELECT SUM(total_payment) AS Total_Amount_Received FROM bank_loans;

-- 8. MTD Total Amount Received
SELECT SUM(total_payment) AS MTD_Total_Amount_Received 
FROM bank_loans 
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 9. PMTD Total Amount Received
SELECT SUM(total_payment) AS PMTD_Total_Amount_Received 
FROM bank_loans 
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;

-- 10. Average Interest Rate (Across all loans)
SELECT AVG(int_rate) * 100 AS Avg_Interest_Rate FROM bank_loans;

-- 11. MTD Average Interest Rate
SELECT AVG(int_rate) * 100 AS MTD_Avg_Interest_Rate 
FROM bank_loans 
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 12. Average DTI (Debt-to-Income Ratio)
SELECT AVG(dti) * 100 AS Avg_DTI FROM bank_loans;

-- 13. MTD Average DTI
SELECT AVG(dti) * 100 AS MTD_Avg_DTI 
FROM bank_loans 
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;


-- ==========================================
-- GOOD LOAN VS BAD LOAN METRICS
-- Good Loans = "Fully Paid" or "Current"
-- Bad Loans = "Charged Off"
-- ==========================================

-- 14. Good Loan Application Percentage
SELECT (COUNT(CASE WHEN loan_status IN ('Fully Paid', 'Current') THEN id END) * 100.0) / COUNT(id) AS Good_Loan_Percentage 
FROM bank_loans;

-- 15. Good Loan Applications Count
SELECT COUNT(id) AS Good_Loan_Applications 
FROM bank_loans 
WHERE loan_status IN ('Fully Paid', 'Current');

-- 16. Good Loan Funded Amount
SELECT SUM(loan_amount) AS Good_Loan_Funded_Amount 
FROM bank_loans 
WHERE loan_status IN ('Fully Paid', 'Current');

-- 17. Good Loan Total Received Amount
SELECT SUM(total_payment) AS Good_Loan_Received_Amount 
FROM bank_loans 
WHERE loan_status IN ('Fully Paid', 'Current');

-- 18. Bad Loan Application Percentage
SELECT (COUNT(CASE WHEN loan_status = 'Charged Off' THEN id END) * 100.0) / COUNT(id) AS Bad_Loan_Percentage 
FROM bank_loans;

-- 19. Bad Loan Applications Count
SELECT COUNT(id) AS Bad_Loan_Applications 
FROM bank_loans 
WHERE loan_status = 'Charged Off';

-- 20. Bad Loan Funded Amount
SELECT SUM(loan_amount) AS Bad_Loan_Funded_Amount 
FROM bank_loans 
WHERE loan_status = 'Charged Off';

-- 21. Bad Loan Total Received Amount
SELECT SUM(total_payment) AS Bad_Loan_Received_Amount 
FROM bank_loans 
WHERE loan_status = 'Charged Off';


-- ==========================================
-- LOAN STATUS BREAKDOWN GRID
-- ==========================================

-- 22. Summary Grid by Loan Status
SELECT 
    loan_status, 
    COUNT(id) AS Loan_Count, 
    SUM(loan_amount) AS Total_Funded_Amount, 
    SUM(total_payment) AS Total_Amount_Received,
    AVG(int_rate) * 100 AS Avg_Interest_Rate,
    AVG(dti) * 100 AS Avg_DTI
FROM bank_loans 
GROUP BY loan_status;


-- ==========================================
-- DASHBOARD 2: OVERVIEW (Visual Trends & Categorical Splits)
-- ==========================================

-- 23. Monthly Trends by Issue Date (MoM progression)
SELECT 
    MONTH(issue_date) AS Month_Number,
    MONTHNAME(issue_date) AS Month_Name,
    COUNT(id) AS Total_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Received_Amount
FROM bank_loans
GROUP BY MONTH(issue_date), MONTHNAME(issue_date)
ORDER BY MONTH(issue_date);

-- 24. Regional Analysis by State (Geographical distribution)
SELECT 
    address_state,
    COUNT(id) AS Total_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Received_Amount
FROM bank_loans
GROUP BY address_state
ORDER BY Total_Applications DESC;

-- 25. Loan Term Analysis
SELECT 
    term,
    COUNT(id) AS Total_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Received_Amount
FROM bank_loans
GROUP BY term
ORDER BY term;

-- 26. Employee Length Analysis
SELECT 
    emp_length,
    COUNT(id) AS Total_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Received_Amount
FROM bank_loans
GROUP BY emp_length
ORDER BY 
    CASE 
        WHEN emp_length = '< 1 year' THEN 0
        WHEN emp_length = '1 year' THEN 1
        WHEN emp_length = '2 years' THEN 2
        WHEN emp_length = '3 years' THEN 3
        WHEN emp_length = '4 years' THEN 4
        WHEN emp_length = '5 years' THEN 5
        WHEN emp_length = '6 years' THEN 6
        WHEN emp_length = '7 years' THEN 7
        WHEN emp_length = '8 years' THEN 8
        WHEN emp_length = '9 years' THEN 9
        WHEN emp_length = '10+ years' THEN 10
        ELSE 11
    END;

-- 27. Loan Purpose Breakdown
SELECT 
    purpose,
    COUNT(id) AS Total_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Received_Amount
FROM bank_loans
GROUP BY purpose
ORDER BY Total_Applications DESC;

-- 28. Home Ownership Breakdown
SELECT 
    home_ownership,
    COUNT(id) AS Total_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Received_Amount
FROM bank_loans
GROUP BY home_ownership
ORDER BY Total_Applications DESC;


-- ==========================================
-- MACHINE LEARNING METRIC QUERIES
-- ==========================================

-- 29. Actual Defaults vs Predicted Default Risk Categories
SELECT 
    risk_category,
    COUNT(id) AS Total_Loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS Actual_Defaults,
    (SUM(CASE WHEN loan_status = 'Charged Off' THEN 1.0 ELSE 0.0 END) / COUNT(id)) * 100.0 AS Default_Rate_Percentage,
    AVG(default_probability) * 100.0 AS Avg_Predicted_Default_Probability
FROM bank_loans
GROUP BY risk_category
ORDER BY Avg_Predicted_Default_Probability DESC;

-- 30. Avg Default Probability and DTI by Credit Grade
SELECT 
    grade,
    COUNT(id) AS Loan_Count,
    AVG(int_rate) * 100.0 AS Avg_Int_Rate,
    AVG(dti) AS Avg_DTI,
    AVG(default_probability) * 100.0 AS Avg_Predicted_Default_Prob,
    (SUM(CASE WHEN loan_status = 'Charged Off' THEN 1.0 ELSE 0.0 END) / COUNT(id)) * 100.0 AS Actual_Default_Rate
FROM bank_loans
GROUP BY grade
ORDER BY grade;
