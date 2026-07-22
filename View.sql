/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 11: VIEWS  (10 Views)
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.

   Mapping (generic e-commerce examples -> banking equivalent):
   1. Customer Orders        -> Customer Account Summary
   2. Product Sales          -> Transaction Report
   3. Payment Report         -> Loan Payment Report
   4. Shipping Report        -> Card Issuance Report
   5. Inventory Report       -> Branch Fund Summary (branch-wise balances)
   6. Product Reviews        -> Audit Log Report (balance-change trail)
   7. Category Sales         -> Loan Type Summary
   8. Top Customers          -> Top Customers by Balance
   9. Best Selling Products  -> Most Active Accounts (by transaction count)
   10. Dashboard View        -> Bank Dashboard Summary (overall KPIs)
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   VIEW 1: Customer Account Summary  (like "Customer Orders")
   Shows every customer alongside their account details
   ===================================================================== */
CREATE OR REPLACE VIEW vw_customer_account_summary AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.phone,
    c.email,
    a.account_id,
    a.account_type,
    a.balance,
    a.status AS account_status,
    b.branch_name
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
JOIN Branches b ON a.branch_id = b.branch_id;

-- usage:
SELECT * FROM vw_customer_account_summary;


/* =====================================================================
   VIEW 2: Transaction Report  (like "Product Sales")
   Full transaction history with customer + branch context
   ===================================================================== */
CREATE OR REPLACE VIEW vw_transaction_report AS
SELECT
    t.transaction_id,
    t.txn_date,
    t.txn_type,
    t.amount,
    t.description,
    a.account_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    b.branch_name
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
JOIN Branches b ON a.branch_id = b.branch_id;

-- usage:
SELECT * FROM vw_transaction_report ORDER BY txn_date DESC;


/* =====================================================================
   VIEW 3: Loan Payment Report  (like "Payment Report")
   EMI payment history with loan + customer info
   ===================================================================== */
CREATE OR REPLACE VIEW vw_loan_payment_report AS
SELECT
    lp.payment_id,
    lp.payment_date,
    lp.amount_paid,
    lp.payment_mode,
    l.loan_id,
    l.loan_type,
    l.principal,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name
FROM Loan_Payments lp
JOIN Loans l ON lp.loan_id = l.loan_id
JOIN Customers c ON l.customer_id = c.customer_id;

-- usage:
SELECT * FROM vw_loan_payment_report ORDER BY payment_date DESC;


/* =====================================================================
   VIEW 4: Card Issuance Report  (like "Shipping Report")
   Which cards have been issued, to whom, and their status
   ===================================================================== */
CREATE OR REPLACE VIEW vw_card_issuance_report AS
SELECT
    cd.card_id,
    cd.card_type,
    cd.card_number,
    cd.expiry_date,
    cd.card_status,
    a.account_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    b.branch_name
FROM Cards cd
JOIN Accounts a ON cd.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
JOIN Branches b ON a.branch_id = b.branch_id;

-- usage:
SELECT * FROM vw_card_issuance_report WHERE card_status = 'Active';


/* =====================================================================
   VIEW 5: Branch Fund Summary  (like "Inventory Report")
   Total funds (deposits) held per branch - the bank's "stock" of money
   ===================================================================== */
CREATE OR REPLACE VIEW vw_branch_fund_summary AS
SELECT
    b.branch_id,
    b.branch_name,
    b.city,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_funds,
    AVG(a.balance) AS avg_account_balance
FROM Branches b
LEFT JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_id, b.branch_name, b.city;

-- usage:
SELECT * FROM vw_branch_fund_summary ORDER BY total_funds DESC;


/* =====================================================================
   VIEW 6: Audit Log Report  (like "Product Reviews")
   Trail of balance changes for review/compliance purposes
   ===================================================================== */
CREATE OR REPLACE VIEW vw_audit_log_report AS
SELECT
    al.audit_id,
    al.action,
    al.old_balance,
    al.new_balance,
    (al.new_balance - al.old_balance) AS balance_change,
    al.action_time,
    a.account_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name
FROM Audit_Log al
JOIN Accounts a ON al.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id;

-- usage:
SELECT * FROM vw_audit_log_report ORDER BY action_time DESC;


/* =====================================================================
   VIEW 7: Loan Type Summary  (like "Category Sales")
   Loan portfolio broken down by loan type
   ===================================================================== */
CREATE OR REPLACE VIEW vw_loan_type_summary AS
SELECT
    loan_type,
    COUNT(*) AS total_loans,
    SUM(principal) AS total_disbursed,
    AVG(interest_rate) AS avg_interest_rate,
    SUM(CASE WHEN status = 'Defaulted' THEN 1 ELSE 0 END) AS defaulted_count
FROM Loans
GROUP BY loan_type;

-- usage:
SELECT * FROM vw_loan_type_summary ORDER BY total_disbursed DESC;


/* =====================================================================
   VIEW 8: Top Customers by Balance  (like "Top Customers")
   Ranked list of customers by their total balance across all accounts
   ===================================================================== */
CREATE OR REPLACE VIEW vw_top_customers_by_balance AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(a.balance) AS total_balance,
    COUNT(a.account_id) AS total_accounts,
    RANK() OVER (ORDER BY SUM(a.balance) DESC) AS balance_rank
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, customer_name;

-- usage:
SELECT * FROM vw_top_customers_by_balance ORDER BY balance_rank LIMIT 10;


/* =====================================================================
   VIEW 9: Most Active Accounts  (like "Best Selling Products")
   Accounts ranked by number of transactions and total transaction volume
   ===================================================================== */
CREATE OR REPLACE VIEW vw_most_active_accounts AS
SELECT
    a.account_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_txn_volume
FROM Accounts a
JOIN Customers c ON a.customer_id = c.customer_id
JOIN Transactions t ON a.account_id = t.account_id
GROUP BY a.account_id, customer_name;

-- usage:
SELECT * FROM vw_most_active_accounts ORDER BY total_transactions DESC LIMIT 10;


/* =====================================================================
   VIEW 10: Bank Dashboard Summary  (like "Dashboard View")
   Single-row, high-level KPIs for a management dashboard
   ===================================================================== */
CREATE OR REPLACE VIEW vw_bank_dashboard_summary AS
SELECT
    (SELECT COUNT(*) FROM Customers)                          AS total_customers,
    (SELECT COUNT(*) FROM Accounts)                           AS total_accounts,
    (SELECT COUNT(*) FROM Branches)                           AS total_branches,
    (SELECT COALESCE(SUM(balance), 0) FROM Accounts)          AS total_bank_balance,
    (SELECT COUNT(*) FROM Loans)                              AS total_loans,
    (SELECT COALESCE(SUM(principal), 0) FROM Loans)           AS total_loans_disbursed,
    (SELECT COUNT(*) FROM Loans WHERE status = 'Defaulted')   AS total_defaulted_loans,
    (SELECT COUNT(*) FROM Transactions)                       AS total_transactions,
    (SELECT COUNT(*) FROM Cards WHERE card_status = 'Active') AS active_cards;

-- usage:
SELECT * FROM vw_bank_dashboard_summary;


/* =====================================================================
   VERIFY: list all views created
   ===================================================================== */
SHOW FULL TABLES IN bank_management_system WHERE TABLE_TYPE = 'VIEW';


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - A VIEW is a stored SELECT query, not stored data - it always
     reflects live table data at query time (no manual refresh needed).
   - Views simplify repeated complex joins/aggregations for reporting,
     and can restrict which columns/rows a user is allowed to see
     (useful for giving limited access without exposing base tables).
   - CREATE OR REPLACE VIEW lets you redefine a view without first
     dropping it - handy during iterative development.
   - Views built on simple SELECTs (no aggregation/DISTINCT/GROUP BY)
     are usually updatable in MySQL; views with joins/aggregates
     (like most of the 10 above) are read-only.
   ===================================================================== */
