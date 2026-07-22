/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 16: BUSINESS REPORTS  (60 Reports)
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.

   Mapping (generic e-commerce examples -> banking equivalent):
   Total Sales -> Total Deposits/Balance | Monthly Revenue -> Monthly
   Transaction Volume | Daily Orders -> Daily Transactions | Customer
   Purchase History -> Customer Transaction History | Top Customers ->
   Top Customers by Balance | Best Selling Products -> Top Loan Types /
   Most Active Accounts | Low Stock -> Dormant/Low-Balance Accounts |
   Category Revenue -> Loan Type / Branch Revenue | Supplier Report ->
   Branch Performance Report | Payment Summary -> EMI/Transaction
   Payment Summary | Shipping Summary -> Card Issuance Summary |
   Product Rating -> Audit/Compliance Report | Dashboard -> Executive
   KPI Dashboard

   Organized into 10 sections, 6 reports each = 60 reports total:
   A. Overall Bank Summary        (1-6)
   B. Revenue & Transaction Trends(7-14)
   C. Customer Reports            (15-22)
   D. Account Reports             (23-29)
   E. Loan Reports                (30-37)
   F. Loan Payment Reports        (38-42)
   G. Branch Performance Reports  (43-48)
   H. Card Reports                (49-53)
   I. Audit / Compliance Reports  (54-57)
   J. Dashboard Reports           (58-60)
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   SECTION A: OVERALL BANK SUMMARY (1-6)
   ===================================================================== */

-- Report 1: Total number of customers
SELECT COUNT(*) AS total_customers FROM Customers;

-- Report 2: Total number of accounts
SELECT COUNT(*) AS total_accounts FROM Accounts;

-- Report 3: Total Deposits (Total Sales equivalent) - total money held by the bank
SELECT SUM(balance) AS total_bank_balance FROM Accounts;

-- Report 4: Total number of branches
SELECT COUNT(*) AS total_branches FROM Branches;

-- Report 5: Total number of loans issued
SELECT COUNT(*) AS total_loans FROM Loans;

-- Report 6: Total loan amount disbursed
SELECT SUM(principal) AS total_loans_disbursed FROM Loans;


/* =====================================================================
   SECTION B: REVENUE & TRANSACTION TRENDS (7-14)
   ===================================================================== */

-- Report 7: Total transaction volume (all-time turnover)
SELECT SUM(amount) AS total_transaction_volume FROM Transactions;

-- Report 8: Monthly Revenue equivalent - net transaction volume per month
SELECT DATE_FORMAT(txn_date, '%Y-%m') AS txn_month,
       SUM(CASE WHEN txn_type IN ('Deposit','Transfer-In') THEN amount ELSE 0 END) AS inflow,
       SUM(CASE WHEN txn_type IN ('Withdrawal','Transfer-Out') THEN amount ELSE 0 END) AS outflow
FROM Transactions
GROUP BY txn_month
ORDER BY txn_month;

-- Report 9: Daily Orders equivalent - today's transaction count and volume
SELECT COUNT(*) AS todays_transactions, COALESCE(SUM(amount),0) AS todays_volume
FROM Transactions
WHERE DATE(txn_date) = CURDATE();

-- Report 10: Daily transaction trend for the last 30 days
SELECT DATE(txn_date) AS txn_day, COUNT(*) AS txn_count, SUM(amount) AS daily_volume
FROM Transactions
WHERE txn_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY txn_day
ORDER BY txn_day;

-- Report 11: Year-wise total transaction volume
SELECT YEAR(txn_date) AS txn_year, COUNT(*) AS total_txns, SUM(amount) AS total_volume
FROM Transactions
GROUP BY txn_year
ORDER BY txn_year;

-- Report 12: Quarter-wise deposit trend
SELECT YEAR(txn_date) AS yr, QUARTER(txn_date) AS qtr, SUM(amount) AS total_deposits
FROM Transactions
WHERE txn_type = 'Deposit'
GROUP BY yr, qtr
ORDER BY yr, qtr;

-- Report 13: Estimated annual interest revenue from active loans
SELECT SUM(principal * interest_rate / 100) AS estimated_annual_interest_revenue
FROM Loans
WHERE status = 'Active';

-- Report 14: Average transaction size overall
SELECT AVG(amount) AS avg_transaction_amount FROM Transactions;


/* =====================================================================
   SECTION C: CUSTOMER REPORTS (15-22)
   ===================================================================== */

-- Report 15: Customer Purchase History equivalent - full transaction history for one customer
SELECT t.transaction_id, t.txn_date, t.txn_type, t.amount, t.description
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
WHERE a.customer_id = 1
ORDER BY t.txn_date DESC;

-- Report 16: Top 10 customers by total balance
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       SUM(a.balance) AS total_balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, customer_name
ORDER BY total_balance DESC
LIMIT 10;

-- Report 17: Top 10 customers by transaction volume (most "active" spenders)
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       SUM(t.amount) AS total_txn_volume, COUNT(t.transaction_id) AS txn_count
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
JOIN Transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, customer_name
ORDER BY total_txn_volume DESC
LIMIT 10;

-- Report 18: Customers with NO accounts
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name
FROM Customers c
LEFT JOIN Accounts a ON c.customer_id = a.customer_id
WHERE a.account_id IS NULL;

-- Report 19: Customers with NO transactions ever
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
LEFT JOIN Transactions t ON a.account_id = t.account_id
WHERE t.transaction_id IS NULL;

-- Report 20: New customers registered this month
SELECT customer_id, first_name, last_name, created_at
FROM Customers
WHERE YEAR(created_at) = YEAR(CURDATE()) AND MONTH(created_at) = MONTH(CURDATE());

-- Report 21: Customer demographics - gender-wise count
SELECT gender, COUNT(*) AS total_customers
FROM Customers
GROUP BY gender;

-- Report 22: Customers holding more than one account
SELECT customer_id, COUNT(*) AS account_count
FROM Accounts
GROUP BY customer_id
HAVING COUNT(*) > 1;


/* =====================================================================
   SECTION D: ACCOUNT REPORTS (23-29)
   ===================================================================== */

-- Report 23: Total balance grouped by account type
SELECT account_type, COUNT(*) AS total_accounts, SUM(balance) AS total_balance
FROM Accounts
GROUP BY account_type;

-- Report 24: Account status breakdown (Active/Inactive/Closed)
SELECT status, COUNT(*) AS total_accounts
FROM Accounts
GROUP BY status;

-- Report 25: Dormant accounts (no transaction in the last 90 days)
SELECT a.account_id, a.customer_id, a.balance
FROM Accounts a
WHERE a.account_id NOT IN (
    SELECT account_id FROM Transactions
    WHERE txn_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
);

-- Report 26: High-value accounts (balance above 1,00,000)
SELECT account_id, customer_id, account_type, balance
FROM Accounts
WHERE balance > 100000
ORDER BY balance DESC;

-- Report 27: Low-balance accounts (below 1,000) - "Low Stock" equivalent
SELECT account_id, customer_id, account_type, balance
FROM Accounts
WHERE balance < 1000
ORDER BY balance ASC;

-- Report 28: Account opening trend by year
SELECT YEAR(opened_date) AS open_year, COUNT(*) AS accounts_opened
FROM Accounts
GROUP BY open_year
ORDER BY open_year;

-- Report 29: Branch-wise account distribution
SELECT b.branch_name, COUNT(a.account_id) AS total_accounts
FROM Branches b
LEFT JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_name
ORDER BY total_accounts DESC;


/* =====================================================================
   SECTION E: LOAN REPORTS (30-37)
   ===================================================================== */

-- Report 30: Loan portfolio summary by loan type
SELECT loan_type, COUNT(*) AS total_loans, SUM(principal) AS total_amount,
       AVG(interest_rate) AS avg_interest_rate
FROM Loans
GROUP BY loan_type;

-- Report 31: Defaulted loans report
SELECT l.loan_id, c.first_name, c.last_name, l.loan_type, l.principal
FROM Loans l
JOIN Customers c ON l.customer_id = c.customer_id
WHERE l.status = 'Defaulted';

-- Report 32: Active loans report
SELECT l.loan_id, c.first_name, c.last_name, l.loan_type, l.principal, l.interest_rate
FROM Loans l
JOIN Customers c ON l.customer_id = c.customer_id
WHERE l.status = 'Active';

-- Report 33: Closed (fully repaid) loans report
SELECT l.loan_id, c.first_name, c.last_name, l.loan_type, l.principal
FROM Loans l
JOIN Customers c ON l.customer_id = c.customer_id
WHERE l.status = 'Closed';

-- Report 34: Top borrowers report (highest total principal)
SELECT customer_id, COUNT(*) AS loan_count, SUM(principal) AS total_borrowed
FROM Loans
GROUP BY customer_id
ORDER BY total_borrowed DESC
LIMIT 10;

-- Report 35: Loan disbursement trend by year
SELECT YEAR(issue_date) AS issue_year, COUNT(*) AS loans_issued, SUM(principal) AS total_disbursed
FROM Loans
GROUP BY issue_year
ORDER BY issue_year;

-- Report 36: Average interest rate by loan type
SELECT loan_type, ROUND(AVG(interest_rate), 2) AS avg_interest_rate
FROM Loans
GROUP BY loan_type
ORDER BY avg_interest_rate DESC;

-- Report 37: Loans nearing maturity (tenure ending within next 6 months)
SELECT loan_id, customer_id, loan_type, issue_date, tenure_months,
       DATE_ADD(issue_date, INTERVAL tenure_months MONTH) AS maturity_date
FROM Loans
WHERE status = 'Active'
  AND DATE_ADD(issue_date, INTERVAL tenure_months MONTH)
      BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 6 MONTH);


/* =====================================================================
   SECTION F: LOAN PAYMENT REPORTS (38-42)
   ===================================================================== */

-- Report 38: Total EMI collected across all loans
SELECT SUM(amount_paid) AS total_emi_collected FROM Loan_Payments;

-- Report 39: EMI collection broken down by payment mode
SELECT payment_mode, COUNT(*) AS payment_count, SUM(amount_paid) AS total_collected
FROM Loan_Payments
GROUP BY payment_mode;

-- Report 40: Loan-wise repayment progress (paid vs principal)
SELECT l.loan_id, l.principal, COALESCE(SUM(lp.amount_paid),0) AS total_paid,
       l.principal - COALESCE(SUM(lp.amount_paid),0) AS outstanding
FROM Loans l
LEFT JOIN Loan_Payments lp ON l.loan_id = lp.loan_id
GROUP BY l.loan_id, l.principal;

-- Report 41: Loans with zero payments made so far (payment summary gap check)
SELECT l.loan_id, l.customer_id, l.loan_type, l.principal
FROM Loans l
LEFT JOIN Loan_Payments lp ON l.loan_id = lp.loan_id
WHERE lp.payment_id IS NULL;

-- Report 42: Monthly EMI collection trend
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS payment_month, SUM(amount_paid) AS total_collected
FROM Loan_Payments
GROUP BY payment_month
ORDER BY payment_month;


/* =====================================================================
   SECTION G: BRANCH PERFORMANCE REPORTS (43-48)
   ===================================================================== */

-- Report 43: Branch-wise total deposits (Supplier Report equivalent)
SELECT b.branch_name, SUM(a.balance) AS total_deposits
FROM Branches b
JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_name
ORDER BY total_deposits DESC;

-- Report 44: Branch-wise total loans linked (via customers holding accounts there)
SELECT b.branch_name, COUNT(l.loan_id) AS total_loans, SUM(l.principal) AS total_disbursed
FROM Branches b
JOIN Accounts a ON b.branch_id = a.branch_id
JOIN Loans l ON a.customer_id = l.customer_id
GROUP BY b.branch_name
ORDER BY total_disbursed DESC;

-- Report 45: Branch-wise employee count
SELECT b.branch_name, COUNT(e.employee_id) AS total_employees
FROM Branches b
LEFT JOIN Employees e ON b.branch_id = e.branch_id
GROUP BY b.branch_name;

-- Report 46: Branch-wise average account balance
SELECT b.branch_name, ROUND(AVG(a.balance), 2) AS avg_account_balance
FROM Branches b
JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_name
ORDER BY avg_account_balance DESC;

-- Report 47: Top performing branch overall (highest total balance)
SELECT b.branch_name, SUM(a.balance) AS total_balance
FROM Branches b
JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_name
ORDER BY total_balance DESC
LIMIT 1;

-- Report 48: City-wise branch and deposit distribution
SELECT b.city, COUNT(DISTINCT b.branch_id) AS total_branches, SUM(a.balance) AS total_deposits
FROM Branches b
LEFT JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.city
ORDER BY total_deposits DESC;


/* =====================================================================
   SECTION H: CARD REPORTS (49-53)
   ===================================================================== */

-- Report 49: Total cards issued
SELECT COUNT(*) AS total_cards FROM Cards;

-- Report 50: Cards by type (Debit vs Credit)
SELECT card_type, COUNT(*) AS total
FROM Cards
GROUP BY card_type;

-- Report 51: Card status breakdown (Active/Blocked/Expired)
SELECT card_status, COUNT(*) AS total
FROM Cards
GROUP BY card_status;

-- Report 52: Cards expiring within the next 6 months
SELECT card_id, account_id, card_type, expiry_date
FROM Cards
WHERE expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 6 MONTH);

-- Report 53: Accounts with NO card issued
SELECT a.account_id, a.customer_id, a.account_type
FROM Accounts a
LEFT JOIN Cards c ON a.account_id = c.account_id
WHERE c.card_id IS NULL;


/* =====================================================================
   SECTION I: AUDIT / COMPLIANCE REPORTS (54-57)
   ===================================================================== */

-- Report 54: Audit log summary - number of balance-change events per account
SELECT account_id, COUNT(*) AS total_changes
FROM Audit_Log
GROUP BY account_id
ORDER BY total_changes DESC;

-- Report 55: Largest single balance changes recorded (biggest jumps/drops)
SELECT account_id, action, old_balance, new_balance,
       (new_balance - old_balance) AS change_amount, action_time
FROM Audit_Log
ORDER BY ABS(new_balance - old_balance) DESC
LIMIT 10;

-- Report 56: Beneficiary report - most common banks used for transfers
SELECT bank_name, COUNT(*) AS total_beneficiaries
FROM Beneficiaries
GROUP BY bank_name
ORDER BY total_beneficiaries DESC;

-- Report 57: Suspiciously large transactions (above 50,000 - AML style flag)
SELECT t.transaction_id, t.account_id, t.txn_type, t.amount, t.txn_date,
       c.first_name, c.last_name
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
WHERE t.amount > 50000
ORDER BY t.amount DESC;


/* =====================================================================
   SECTION J: DASHBOARD REPORTS (58-60)
   ===================================================================== */

-- Report 58: Executive Summary Dashboard (single-row KPI snapshot)
SELECT
    (SELECT COUNT(*) FROM Customers)                          AS total_customers,
    (SELECT COUNT(*) FROM Accounts)                           AS total_accounts,
    (SELECT COALESCE(SUM(balance),0) FROM Accounts)           AS total_bank_balance,
    (SELECT COUNT(*) FROM Loans)                              AS total_loans,
    (SELECT COALESCE(SUM(principal),0) FROM Loans)            AS total_loans_disbursed,
    (SELECT COUNT(*) FROM Loans WHERE status='Defaulted')     AS total_defaulted_loans,
    (SELECT COUNT(*) FROM Transactions)                       AS total_transactions,
    (SELECT COUNT(*) FROM Cards WHERE card_status='Active')   AS active_cards;

-- Report 59: Branch Leaderboard Dashboard (ranked by total balance)
SELECT b.branch_name,
       SUM(a.balance) AS total_balance,
       RANK() OVER (ORDER BY SUM(a.balance) DESC) AS branch_rank
FROM Branches b
JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_name;

-- Report 60: Loan Risk Dashboard (default rate and portfolio health)
SELECT
    COUNT(*) AS total_loans,
    SUM(CASE WHEN status = 'Defaulted' THEN 1 ELSE 0 END) AS defaulted_loans,
    ROUND(100 * SUM(CASE WHEN status = 'Defaulted' THEN 1 ELSE 0 END) / COUNT(*), 2) AS default_rate_pct,
    SUM(CASE WHEN status = 'Active' THEN principal ELSE 0 END) AS active_principal_at_risk
FROM Loans;


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - Business reports are almost always: an aggregate function (COUNT/
     SUM/AVG) + GROUP BY + a JOIN to pull in human-readable names, and
     often ORDER BY + LIMIT to surface "top N". Once you're fluent in
     that combination, most "give me a report on X" interview questions
     become a matter of picking the right table and grouping column.
   - Dashboard-style single-row reports (58, 60) use scalar subqueries
     in the SELECT list - a clean way to combine many independent
     counts/sums into one summary row without extra JOINs.
   - For real production reporting at this volume, consider creating
     VIEWS for the reports you run often (see Step 11) and adding
     supporting INDEXES (see Step 12) on the columns used in their
     WHERE/GROUP BY clauses.
   ===================================================================== */
