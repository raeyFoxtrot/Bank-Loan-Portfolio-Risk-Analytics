-- ==========================================
-- MySQL Schema for Bank Loan Analytics
-- Database: bank_loan_db
-- ==========================================

CREATE DATABASE IF NOT EXISTS bank_loan_db;
USE bank_loan_db;

-- 1. Create table structure
DROP TABLE IF EXISTS bank_loans;

CREATE TABLE bank_loans (
    id INT PRIMARY KEY,
    address_state VARCHAR(5) NOT NULL,
    application_type VARCHAR(20) NOT NULL,
    emp_length VARCHAR(20) NOT NULL,
    emp_title VARCHAR(100),
    grade CHAR(1) NOT NULL,
    sub_grade VARCHAR(3) NOT NULL,
    home_ownership VARCHAR(20) NOT NULL,
    annual_income DECIMAL(15,2) NOT NULL,
    income_verification VARCHAR(25) NOT NULL,
    issue_date DATE NOT NULL,
    loan_status VARCHAR(20) NOT NULL,
    purpose VARCHAR(50) NOT NULL,
    term VARCHAR(15) NOT NULL,
    int_rate DECIMAL(6,4) NOT NULL,
    installment DECIMAL(10,2) NOT NULL,
    loan_amount DECIMAL(12,2) NOT NULL,
    total_payment DECIMAL(12,2) NOT NULL,
    dti DECIMAL(5,2) NOT NULL,
    default_probability DECIMAL(6,4),
    risk_category VARCHAR(15),
    
    -- Performance Indices
    INDEX idx_loan_status (loan_status),
    INDEX idx_grade (grade),
    INDEX idx_issue_date (issue_date),
    INDEX idx_address_state (address_state),
    INDEX idx_risk_category (risk_category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Command to load CSV data into MySQL Table
-- Make sure to run MySQL with --local-infile=1 enabled if loading via command line.
-- 
-- Example:
-- LOAD DATA LOCAL INFILE 'bank_loans.csv' 
-- INTO TABLE bank_loans
-- FIELDS TERMINATED BY ',' 
-- ENCLOSED BY '"' 
-- LINES TERMINATED BY '\n' 
-- IGNORE 1 ROWS
-- (id, address_state, application_type, emp_length, emp_title, grade, sub_grade, home_ownership, 
--  annual_income, income_verification, issue_date, loan_status, purpose, term, int_rate, installment, 
--  loan_amount, total_payment, dti, default_probability, risk_category);
