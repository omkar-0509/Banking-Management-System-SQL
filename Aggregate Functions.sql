/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 8: AGGREGATE FUNCTIONS
   Covers: COUNT(), SUM(), AVG(), MAX(), MIN(), GROUP BY, HAVING
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.

   Below: the most commonly asked / most useful aggregate query
   for EACH of the 10 tables.
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   1. BRANCHES
   ===================================================================== */

-- Total number of branches
SELECT COUNT(*) AS total_branches FROM Branches;

-- Number of branches per city
SELECT city, COUNT(*) AS branch_count
FROM Branches
GROUP BY city
ORDER BY branch_count DESC;

-- Cities that have more than 1 branch
SELECT city, COUNT(*) AS branch_count
FROM Branches
GROUP BY city
HAVING COUNT(*) > 1;


/* =====================================================================
   2. EMPLOYEES
   ===================================================================== */

-- Total number of employees
SELECT COUNT(*) AS total_employees FROM Employees;

-- Total salary paid, average / highest / lowest salary
SELECT SUM(salary) AS total_salary, AVG(salary) AS avg_salary,
       MAX(salary) AS highest_salary, MIN(salary) AS lowest_salary
FROM Employees;

-- Number of employees and total salary per branch
SELECT branch_id, COUNT(*) AS employee_count, SUM(salary) AS total_salary
FROM Employees
GROUP BY branch_id;

-- Branches whose average employee salary is above 60,000 (HAVING)
SELECT branch_id, AVG(salary) AS avg_salary
FROM Employees
GROUP BY branch_id
HAVING AVG(salary) > 60000;

-- Number of employees per designation
SELECT designation, COUNT(*) AS total
FROM Employees
GROUP BY designation
ORDER BY total DESC;


/* =====================================================================
   3. CUSTOMERS
   ===================================================================== */

-- Total number of customers
SELECT COUNT(*) AS total_customers FROM Customers;

-- Customer count by gender
SELECT gender, COUNT(*) AS total
FROM Customers
GROUP BY gender;

-- Number of customers registered per year
SELECT YEAR(created_at) AS reg_year, COUNT(*) AS total_customers
FROM Customers
GROUP BY reg_year
ORDER BY reg_year;


/* =====================================================================
   4. ACCOUNTS
   ===================================================================== */

-- Total number of accounts
SELECT COUNT(*) AS total_accounts FROM Accounts;

-- Total, average, highest, lowest balance across all accounts
SELECT SUM(balance) AS total_bank_balance, AVG(balance) AS avg_balance,
       MAX(balance) AS max_balance, MIN(balance) AS min_balance
FROM Accounts;

-- Number of accounts and total balance per account type
SELECT account_type, COUNT(*) AS total_accounts, SUM(balance) AS total_balance
FROM Accounts
GROUP BY account_type;

-- Total balance held by each branch (very common interview query)
SELECT branch_id, SUM(balance) AS branch_total_balance
FROM Accounts
GROUP BY branch_id
ORDER BY branch_total_balance DESC;

-- Branches holding total deposits greater than 2,00,000 (HAVING)
SELECT branch_id, SUM(balance) AS total_deposits
FROM Accounts
GROUP BY branch_id
HAVING SUM(balance) > 200000;

-- Count of accounts per status (Active/Inactive/Closed)
SELECT status, COUNT(*) AS total
FROM Accounts
GROUP BY status;


/* =====================================================================
   5. TRANSACTIONS
   ===================================================================== */

-- Total number of transactions
SELECT COUNT(*) AS total_transactions FROM Transactions;

-- Total amount deposited vs withdrawn
SELECT txn_type, SUM(amount) AS total_amount, COUNT(*) AS txn_count
FROM Transactions
GROUP BY txn_type;

-- Average transaction amount per account
SELECT account_id, AVG(amount) AS avg_txn_amount, COUNT(*) AS txn_count
FROM Transactions
GROUP BY account_id;

-- Highest and lowest single transaction amount
SELECT MAX(amount) AS largest_txn, MIN(amount) AS smallest_txn FROM Transactions;

-- Accounts with more than 3 transactions (HAVING - useful for "active users")
SELECT account_id, COUNT(*) AS txn_count
FROM Transactions
GROUP BY account_id
HAVING COUNT(*) > 3;

-- Month-wise total transaction volume
SELECT DATE_FORMAT(txn_date, '%Y-%m') AS txn_month, SUM(amount) AS total_volume
FROM Transactions
GROUP BY txn_month
ORDER BY txn_month;


/* =====================================================================
   6. LOANS
   ===================================================================== */

-- Total number of loans issued
SELECT COUNT(*) AS total_loans FROM Loans;

-- Total loan amount disbursed, average loan size
SELECT SUM(principal) AS total_disbursed, AVG(principal) AS avg_loan_amount,
       MAX(principal) AS biggest_loan, MIN(principal) AS smallest_loan
FROM Loans;

-- Number of loans and total amount per loan type
SELECT loan_type, COUNT(*) AS total_loans, SUM(principal) AS total_amount
FROM Loans
GROUP BY loan_type;

-- Number of loans per status (Active/Closed/Defaulted)
SELECT status, COUNT(*) AS total
FROM Loans
GROUP BY status;

-- Loan types with average interest rate above 9% (HAVING)
SELECT loan_type, AVG(interest_rate) AS avg_rate
FROM Loans
GROUP BY loan_type
HAVING AVG(interest_rate) > 9;

-- Customers holding more than 1 loan (potential risk customers)
SELECT customer_id, COUNT(*) AS loan_count, SUM(principal) AS total_borrowed
FROM Loans
GROUP BY customer_id
HAVING COUNT(*) > 1;


/* =====================================================================
   7. LOAN_PAYMENTS
   ===================================================================== */

-- Total number of EMI payments recorded
SELECT COUNT(*) AS total_payments FROM Loan_Payments;

-- Total amount repaid across all loans
SELECT SUM(amount_paid) AS total_repaid FROM Loan_Payments;

-- Total repaid, average EMI, and payment count per loan
SELECT loan_id, COUNT(*) AS payments_made, SUM(amount_paid) AS total_paid,
       AVG(amount_paid) AS avg_emi
FROM Loan_Payments
GROUP BY loan_id;

-- Payment count grouped by payment mode
SELECT payment_mode, COUNT(*) AS total, SUM(amount_paid) AS total_amount
FROM Loan_Payments
GROUP BY payment_mode;

-- Loans where total repaid so far exceeds 50,000 (HAVING)
SELECT loan_id, SUM(amount_paid) AS total_paid
FROM Loan_Payments
GROUP BY loan_id
HAVING SUM(amount_paid) > 50000;


/* =====================================================================
   8. CARDS
   ===================================================================== */

-- Total number of cards issued
SELECT COUNT(*) AS total_cards FROM Cards;

-- Count of cards by type (Debit/Credit)
SELECT card_type, COUNT(*) AS total
FROM Cards
GROUP BY card_type;

-- Count of cards by status (Active/Blocked/Expired)
SELECT card_status, COUNT(*) AS total
FROM Cards
GROUP BY card_status;

-- Account IDs that have more than 1 card issued (HAVING)
SELECT account_id, COUNT(*) AS card_count
FROM Cards
GROUP BY account_id
HAVING COUNT(*) > 1;


/* =====================================================================
   9. BENEFICIARIES
   ===================================================================== */

-- Total number of beneficiaries added across the bank
SELECT COUNT(*) AS total_beneficiaries FROM Beneficiaries;

-- Number of beneficiaries added per customer
SELECT customer_id, COUNT(*) AS beneficiary_count
FROM Beneficiaries
GROUP BY customer_id
ORDER BY beneficiary_count DESC;

-- Most common banks used for beneficiary transfers
SELECT bank_name, COUNT(*) AS total
FROM Beneficiaries
GROUP BY bank_name
ORDER BY total DESC;

-- Customers with more than 2 beneficiaries added (HAVING)
SELECT customer_id, COUNT(*) AS beneficiary_count
FROM Beneficiaries
GROUP BY customer_id
HAVING COUNT(*) > 2;


/* =====================================================================
   10. AUDIT_LOG
   ===================================================================== */

-- Total number of audit entries
SELECT COUNT(*) AS total_audit_entries FROM Audit_Log;

-- Number of balance-change events per account
SELECT account_id, COUNT(*) AS change_count
FROM Audit_Log
GROUP BY account_id
ORDER BY change_count DESC;

-- Average balance change magnitude (increase/decrease) per account
SELECT account_id, AVG(new_balance - old_balance) AS avg_change
FROM Audit_Log
GROUP BY account_id;

-- Accounts with more than 2 logged balance changes (HAVING - flags frequent activity)
SELECT account_id, COUNT(*) AS change_count
FROM Audit_Log
GROUP BY account_id
HAVING COUNT(*) > 2;


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - WHERE filters rows BEFORE grouping; HAVING filters groups AFTER
     aggregation. You cannot use an aggregate function (SUM, COUNT...)
     inside WHERE — that's exactly why HAVING exists.
   - Every non-aggregated column in SELECT must appear in GROUP BY
     (MySQL allows exceptions in non-strict mode, but don't rely on it).
   - COUNT(*) counts all rows (including NULLs); COUNT(column_name)
     counts only non-NULL values in that column — a classic interview
     gotcha.
   ===================================================================== */
