/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 3: CRUD OPERATIONS (Create, Read, Update, Delete)
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   1. BRANCHES - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Branches (branch_name, city, ifsc_code, phone)
VALUES ('Viman Nagar Branch', 'Pune', 'BANK001020', '02040000020');

-- READ
SELECT * FROM Branches;
SELECT * FROM Branches WHERE city = 'Pune';

-- UPDATE
UPDATE Branches SET phone = '02040009999' WHERE branch_id = 1;

-- DELETE
DELETE FROM Branches WHERE branch_id = 21;


/* =====================================================================
   2. EMPLOYEES - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Employees (first_name, last_name, designation, branch_id, salary, hire_date)
VALUES ('Rakesh', 'Bhosale', 'Clerk', 1, 38000, '2025-01-15');

-- READ
SELECT * FROM Employees;
SELECT first_name, last_name, designation FROM Employees WHERE branch_id = 1;
SELECT * FROM Employees ORDER BY salary DESC LIMIT 5;

-- UPDATE
UPDATE Employees SET salary = salary + 5000 WHERE designation = 'Branch Manager';

-- DELETE
DELETE FROM Employees WHERE employee_id = 23;


/* =====================================================================
   3. CUSTOMERS - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Customers (first_name, last_name, dob, gender, phone, email, address)
VALUES ('Ishaan', 'Kelkar', '1997-05-20', 'M', '9876511111', 'ishaan.kelkar@mail.com', 'Nashik, MH');

-- READ
SELECT * FROM Customers;
SELECT first_name, last_name, phone FROM Customers WHERE gender = 'F';
SELECT * FROM Customers WHERE dob > '1995-01-01';

-- UPDATE
UPDATE Customers SET address = 'Pune, Maharashtra - Updated' WHERE customer_id = 1;
UPDATE Customers SET email = 'rohan.new@mail.com' WHERE phone = '9876510000';

-- DELETE
DELETE FROM Customers WHERE customer_id = 26;


/* =====================================================================
   4. ACCOUNTS - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Accounts (customer_id, branch_id, account_type, balance, status)
VALUES (1, 1, 'Savings', 15000, 'Active');

-- READ
SELECT * FROM Accounts;
SELECT * FROM Accounts WHERE status = 'Active';
SELECT account_id, balance FROM Accounts WHERE balance > 100000;

-- UPDATE
UPDATE Accounts SET status = 'Inactive' WHERE account_id = 3;
UPDATE Accounts SET balance = balance + 2000 WHERE account_id = 1;

-- DELETE
DELETE FROM Accounts WHERE account_id = 26;


/* =====================================================================
   5. TRANSACTIONS - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Transactions (account_id, txn_type, amount, description)
VALUES (1, 'Deposit', 7000, 'Cash deposit at counter');

-- READ
SELECT * FROM Transactions;
SELECT * FROM Transactions WHERE account_id = 1 ORDER BY txn_date DESC;
SELECT * FROM Transactions WHERE txn_type = 'Withdrawal';

-- UPDATE
UPDATE Transactions SET description = 'Corrected entry - salary credit' WHERE transaction_id = 1;

-- DELETE
DELETE FROM Transactions WHERE transaction_id = 31;


/* =====================================================================
   6. LOANS - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Loans (customer_id, loan_type, principal, interest_rate, tenure_months, status)
VALUES (2, 'Personal', 150000, 10.5, 24, 'Active');

-- READ
SELECT * FROM Loans;
SELECT * FROM Loans WHERE status = 'Defaulted';
SELECT loan_type, COUNT(*) AS total FROM Loans GROUP BY loan_type;

-- UPDATE
UPDATE Loans SET status = 'Closed' WHERE loan_id = 4;
UPDATE Loans SET interest_rate = interest_rate - 0.5 WHERE loan_type = 'Home';

-- DELETE
DELETE FROM Loans WHERE loan_id = 23;


/* =====================================================================
   7. LOAN_PAYMENTS - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Loan_Payments (loan_id, payment_date, amount_paid, payment_mode)
VALUES (1, '2026-07-20', 12000, 'Auto-Debit');

-- READ
SELECT * FROM Loan_Payments;
SELECT * FROM Loan_Payments WHERE loan_id = 1 ORDER BY payment_date DESC;
SELECT loan_id, SUM(amount_paid) AS total_paid FROM Loan_Payments GROUP BY loan_id;

-- UPDATE
UPDATE Loan_Payments SET payment_mode = 'Online' WHERE payment_id = 1;

-- DELETE
DELETE FROM Loan_Payments WHERE payment_id = 26;


/* =====================================================================
   8. CARDS - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Cards (account_id, card_type, card_number, expiry_date, card_status)
VALUES (1, 'Debit', '4123456789012345', '2029-06-01', 'Active');

-- READ
SELECT * FROM Cards;
SELECT * FROM Cards WHERE card_status = 'Blocked';
SELECT card_type, COUNT(*) FROM Cards GROUP BY card_type;

-- UPDATE
UPDATE Cards SET card_status = 'Blocked' WHERE card_id = 5;

-- DELETE
DELETE FROM Cards WHERE card_id = 26;


/* =====================================================================
   9. BENEFICIARIES - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Beneficiaries (customer_id, beneficiary_name, beneficiary_account, bank_name, ifsc_code)
VALUES (1, 'Suresh Pawar', '123456789012', 'SBI', 'SBIN0001234');

-- READ
SELECT * FROM Beneficiaries;
SELECT * FROM Beneficiaries WHERE customer_id = 1;

-- UPDATE
UPDATE Beneficiaries SET bank_name = 'State Bank of India' WHERE beneficiary_id = 1;

-- DELETE
DELETE FROM Beneficiaries WHERE beneficiary_id = 23;


/* =====================================================================
   10. AUDIT_LOG - CRUD
   ===================================================================== */

-- CREATE
INSERT INTO Audit_Log (account_id, action, old_balance, new_balance)
VALUES (1, 'Manual Adjustment', 15000, 22000);

-- READ
SELECT * FROM Audit_Log;
SELECT * FROM Audit_Log WHERE account_id = 1 ORDER BY action_time DESC;

-- UPDATE
UPDATE Audit_Log SET action = 'Balance Correction' WHERE audit_id = 1;

-- DELETE
DELETE FROM Audit_Log WHERE audit_id = 21;


/* =====================================================================
   BONUS: SAFE-DELETE / UPDATE NOTES (interview point)
   =====================================================================
   - MySQL runs in "safe update mode" by default in Workbench, which
     blocks UPDATE/DELETE without a key column in WHERE. That's why every
     UPDATE/DELETE above filters by the primary key or an indexed column.
   - To disable safe mode temporarily (not recommended in production):
       SET SQL_SAFE_UPDATES = 0;
       -- run your query --
       SET SQL_SAFE_UPDATES = 1;
   ===================================================================== */
