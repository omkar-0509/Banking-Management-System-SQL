/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 12: INDEXES
   Covers: Single-column, Composite, Unique, Full-text indexes,
           CREATE INDEX, DROP INDEX, SHOW INDEX, EXPLAIN
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   WHY INDEXES?
   =====================================================================
   Without an index, MySQL scans EVERY row (a "full table scan") to find
   matches for a WHERE/JOIN/ORDER BY condition. An index is a separate,
   sorted data structure (B-Tree by default) built on one or more
   columns, so MySQL can jump straight to matching rows instead of
   scanning the whole table - much faster on large tables, at the cost
   of extra storage and slightly slower INSERT/UPDATE/DELETE.
   ===================================================================== */


/* =====================================================================
   1. BRANCHES
   ===================================================================== */

-- Already indexed automatically: branch_id (PRIMARY KEY), ifsc_code (UNIQUE)

-- Speed up searching/filtering branches by city
CREATE INDEX idx_branch_city ON Branches(city);


/* =====================================================================
   2. EMPLOYEES
   ===================================================================== */

-- Already indexed automatically: employee_id (PRIMARY KEY)
-- branch_id already gets an index from the FOREIGN KEY constraint

-- Speed up "employees by designation" lookups (e.g. WHERE designation = 'Clerk')
CREATE INDEX idx_employee_designation ON Employees(designation);

-- Composite index: common query pattern is "employees in a branch, sorted by salary"
CREATE INDEX idx_employee_branch_salary ON Employees(branch_id, salary);


/* =====================================================================
   3. CUSTOMERS
   ===================================================================== */

-- Already indexed automatically: customer_id (PRIMARY KEY),
-- phone (UNIQUE), email (UNIQUE)

-- Speed up name-based searches (common in banking apps: "search customer by name")
CREATE INDEX idx_customer_name ON Customers(first_name, last_name);

-- Speed up filtering customers by gender or registration date
CREATE INDEX idx_customer_created_at ON Customers(created_at);


/* =====================================================================
   4. ACCOUNTS
   ===================================================================== */

-- Already indexed automatically: account_id (PRIMARY KEY)
-- customer_id and branch_id already indexed via FOREIGN KEY constraints

-- Speed up "find all active accounts" / "find accounts by type"
CREATE INDEX idx_account_status ON Accounts(status);
CREATE INDEX idx_account_type ON Accounts(account_type);

-- Composite index: very common query is "accounts in a branch, filtered by status"
CREATE INDEX idx_account_branch_status ON Accounts(branch_id, status);

-- Index to speed up balance-range queries (BETWEEN, ORDER BY balance)
CREATE INDEX idx_account_balance ON Accounts(balance);


/* =====================================================================
   5. TRANSACTIONS  (usually the LARGEST, fastest-growing table -> most
   important table to index carefully)
   ===================================================================== */

-- account_id already indexed via FOREIGN KEY constraint

-- Composite index: the #1 query pattern is "all transactions for an
-- account, sorted by date" - this index serves both the filter AND
-- the sort without an extra sorting step
CREATE INDEX idx_txn_account_date ON Transactions(account_id, txn_date);

-- Speed up "all Deposits" / "all Withdrawals" type reports
CREATE INDEX idx_txn_type ON Transactions(txn_type);

-- Speed up date-range reports (e.g. monthly statements)
CREATE INDEX idx_txn_date ON Transactions(txn_date);


/* =====================================================================
   6. LOANS
   ===================================================================== */

-- loan_id (PRIMARY KEY) and customer_id (FOREIGN KEY) already indexed

-- Speed up "all Defaulted / Active loans" filtering
CREATE INDEX idx_loan_status ON Loans(status);

-- Speed up "loans by type" reports (Home/Personal/Car/Education)
CREATE INDEX idx_loan_type ON Loans(loan_type);

-- Composite index: common report is "a customer's loans filtered by status"
CREATE INDEX idx_loan_customer_status ON Loans(customer_id, status);


/* =====================================================================
   7. LOAN_PAYMENTS
   ===================================================================== */

-- payment_id (PRIMARY KEY) and loan_id (FOREIGN KEY) already indexed

-- Composite index: "payment history for a loan, sorted by date"
CREATE INDEX idx_payment_loan_date ON Loan_Payments(loan_id, payment_date);


/* =====================================================================
   8. CARDS
   ===================================================================== */

-- card_id (PRIMARY KEY), account_id (FOREIGN KEY), card_number (UNIQUE)
-- are already indexed automatically

-- Speed up "find all Blocked/Expired cards" (fraud/compliance checks)
CREATE INDEX idx_card_status ON Cards(card_status);


/* =====================================================================
   9. BENEFICIARIES
   ===================================================================== */

-- beneficiary_id (PRIMARY KEY) and customer_id (FOREIGN KEY) already indexed

-- Speed up "search beneficiaries by account number" (used during transfers)
CREATE INDEX idx_beneficiary_account ON Beneficiaries(beneficiary_account);


/* =====================================================================
   10. AUDIT_LOG
   ===================================================================== */

-- audit_id (PRIMARY KEY) and account_id (FOREIGN KEY) already indexed

-- Composite index: "audit trail for an account, most recent first"
CREATE INDEX idx_audit_account_time ON Audit_Log(account_id, action_time);


/* =====================================================================
   UNIQUE INDEX  (enforces no-duplicate values, in addition to speed)
   ===================================================================== */

-- Example: ensure no two cards ever share the same card_number
-- (already enforced by UNIQUE constraint at table creation, shown here
-- for reference on how to add it after the fact)
-- CREATE UNIQUE INDEX idx_unique_card_number ON Cards(card_number);


/* =====================================================================
   FULL-TEXT INDEX  (for natural-language / keyword search)
   ===================================================================== */

-- Enables fast keyword search inside transaction descriptions
CREATE FULLTEXT INDEX idx_txn_description_fulltext ON Transactions(description);

-- usage: find transactions mentioning "salary" anywhere in the description
SELECT transaction_id, description
FROM Transactions
WHERE MATCH(description) AGAINST('salary');


/* =====================================================================
   VIEWING INDEXES
   ===================================================================== */

SHOW INDEX FROM Accounts;
SHOW INDEX FROM Transactions;
SHOW INDEX FROM Customers;

-- List every index in the database at once
SELECT TABLE_NAME, INDEX_NAME, COLUMN_NAME, NON_UNIQUE
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'bank_management_system'
ORDER BY TABLE_NAME, INDEX_NAME;


/* =====================================================================
   CHECKING IF AN INDEX IS BEING USED  (EXPLAIN)
   ===================================================================== */

-- Before adding an index, this shows type: ALL (full table scan)
-- After adding idx_txn_account_date, it should show type: ref/range
-- and "key: idx_txn_account_date" in the output
EXPLAIN SELECT * FROM Transactions
WHERE account_id = 1
ORDER BY txn_date DESC;

EXPLAIN SELECT * FROM Accounts
WHERE branch_id = 1 AND status = 'Active';


/* =====================================================================
   DROPPING AN INDEX
   ===================================================================== */

-- Syntax: DROP INDEX index_name ON table_name;
-- Example (commented out - only run if you actually want to remove it):
-- DROP INDEX idx_branch_city ON Branches;


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - PRIMARY KEY and UNIQUE constraints automatically create an index -
     you never need to manually index those columns again.
   - FOREIGN KEY columns are auto-indexed by MySQL/InnoDB, but it's
     still common (and good practice) to add a composite index that
     combines the FK column with another frequently-filtered column
     (e.g. idx_account_branch_status above).
   - A composite index on (A, B) speeds up queries filtering on "A"
     alone or "A AND B" together, but NOT queries filtering on "B" alone
     - column order matters ("leftmost prefix rule").
   - Too many indexes slow down INSERT/UPDATE/DELETE (every index must
     be updated too) and use extra disk space - index only the columns
     that actually appear in WHERE, JOIN, ORDER BY, or GROUP BY clauses
     of your real, frequent queries.
   - Use EXPLAIN before and after adding an index to prove it's actually
     being picked by the query optimizer - this is a very common
     "show me you understand indexing" interview ask.
   ===================================================================== */
