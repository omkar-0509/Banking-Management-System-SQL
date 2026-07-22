/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 13: STORED PROCEDURES  (10 Procedures)
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.

   Mapping (generic e-commerce examples -> banking equivalent):
   1. Add Customer      -> sp_add_customer
   2. Add Product       -> sp_open_account       (opening an account = adding a new "product")
   3. Place Order       -> sp_apply_loan         (applying for a loan = placing an order)
   4. Update Stock      -> sp_adjust_balance     (manual balance adjustment)
   5. Make Payment      -> sp_make_payment       (deposit / withdrawal / EMI payment)
   6. Cancel Order       -> sp_close_account      (closing an account = cancelling)
   7. Product Search    -> sp_search_customer    (search customers by name/phone/email)
   8. Customer Orders   -> sp_get_customer_transactions (a customer's full history)
   9. Sales Report      -> sp_branch_report      (branch-wise performance report)
   10. Monthly Revenue  -> sp_monthly_revenue    (month-wise transaction volume)
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   PROCEDURE 1: Add Customer
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_add_customer;
DELIMITER $$
CREATE PROCEDURE sp_add_customer(
    IN p_first_name  VARCHAR(50),
    IN p_last_name   VARCHAR(50),
    IN p_dob         DATE,
    IN p_gender      VARCHAR(10),
    IN p_phone       VARCHAR(15),
    IN p_email       VARCHAR(100),
    IN p_address     VARCHAR(200)
)
BEGIN
    INSERT INTO Customers (first_name, last_name, dob, gender, phone, email, address)
    VALUES (p_first_name, p_last_name, p_dob, p_gender, p_phone, p_email, p_address);

    SELECT LAST_INSERT_ID() AS new_customer_id;
END$$
DELIMITER ;

-- usage:
-- CALL sp_add_customer('Ravi', 'Kadam', '1996-08-10', 'M', '9876599999', 'ravi.kadam@mail.com', 'Pune');


/* =====================================================================
   PROCEDURE 2: Add Product (Open New Account)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_open_account;
DELIMITER $$
CREATE PROCEDURE sp_open_account(
    IN p_customer_id   INT,
    IN p_branch_id     INT,
    IN p_account_type  VARCHAR(20),
    IN p_initial_deposit DECIMAL(12,2)
)
BEGIN
    IF p_initial_deposit < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Initial deposit cannot be negative';
    END IF;

    INSERT INTO Accounts (customer_id, branch_id, account_type, balance, status)
    VALUES (p_customer_id, p_branch_id, p_account_type, p_initial_deposit, 'Active');

    SET @new_account_id = LAST_INSERT_ID();

    IF p_initial_deposit > 0 THEN
        INSERT INTO Transactions (account_id, txn_type, amount, description)
        VALUES (@new_account_id, 'Deposit', p_initial_deposit, 'Initial deposit on account opening');
    END IF;

    SELECT @new_account_id AS new_account_id;
END$$
DELIMITER ;

-- usage:
-- CALL sp_open_account(1, 1, 'Savings', 5000);


/* =====================================================================
   PROCEDURE 3: Place Order (Apply for a Loan)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_apply_loan;
DELIMITER $$
CREATE PROCEDURE sp_apply_loan(
    IN p_customer_id   INT,
    IN p_loan_type     VARCHAR(20),
    IN p_principal     DECIMAL(12,2),
    IN p_interest_rate DECIMAL(5,2),
    IN p_tenure_months INT
)
BEGIN
    IF p_principal <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan principal must be greater than zero';
    END IF;

    INSERT INTO Loans (customer_id, loan_type, principal, interest_rate, tenure_months, status)
    VALUES (p_customer_id, p_loan_type, p_principal, p_interest_rate, p_tenure_months, 'Active');

    SELECT LAST_INSERT_ID() AS new_loan_id;
END$$
DELIMITER ;

-- usage:
-- CALL sp_apply_loan(2, 'Personal', 200000, 10.5, 24);


/* =====================================================================
   PROCEDURE 4: Update Stock (Adjust Account Balance manually)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_adjust_balance;
DELIMITER $$
CREATE PROCEDURE sp_adjust_balance(
    IN p_account_id  INT,
    IN p_new_balance DECIMAL(12,2),
    IN p_reason      VARCHAR(100)
)
BEGIN
    DECLARE v_old_balance DECIMAL(12,2);

    SELECT balance INTO v_old_balance FROM Accounts WHERE account_id = p_account_id;

    IF p_new_balance < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Balance cannot be adjusted to a negative value';
    END IF;

    UPDATE Accounts SET balance = p_new_balance WHERE account_id = p_account_id;

    INSERT INTO Audit_Log (account_id, action, old_balance, new_balance)
    VALUES (p_account_id, CONCAT('Manual Adjustment - ', p_reason), v_old_balance, p_new_balance);
END$$
DELIMITER ;

-- usage:
-- CALL sp_adjust_balance(1, 30000, 'Correction after reconciliation');


/* =====================================================================
   PROCEDURE 5: Make Payment (Deposit / Withdrawal / Loan EMI)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_make_payment;
DELIMITER $$
CREATE PROCEDURE sp_make_payment(
    IN p_account_id INT,
    IN p_txn_type   VARCHAR(20),   -- 'Deposit' or 'Withdrawal'
    IN p_amount     DECIMAL(12,2)
)
BEGIN
    DECLARE v_balance DECIMAL(12,2);

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;

    IF p_txn_type = 'Deposit' THEN
        UPDATE Accounts SET balance = balance + p_amount WHERE account_id = p_account_id;
    ELSEIF p_txn_type = 'Withdrawal' THEN
        SELECT balance INTO v_balance FROM Accounts WHERE account_id = p_account_id;
        IF v_balance < p_amount THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance for withdrawal';
        END IF;
        UPDATE Accounts SET balance = balance - p_amount WHERE account_id = p_account_id;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'txn_type must be Deposit or Withdrawal';
    END IF;

    INSERT INTO Transactions (account_id, txn_type, amount, description)
    VALUES (p_account_id, p_txn_type, p_amount, CONCAT(p_txn_type, ' via sp_make_payment'));
END$$
DELIMITER ;

-- usage:
-- CALL sp_make_payment(1, 'Deposit', 5000);
-- CALL sp_make_payment(1, 'Withdrawal', 2000);


/* =====================================================================
   PROCEDURE 6: Cancel Order (Close an Account)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_close_account;
DELIMITER $$
CREATE PROCEDURE sp_close_account(IN p_account_id INT)
BEGIN
    DECLARE v_balance DECIMAL(12,2);

    SELECT balance INTO v_balance FROM Accounts WHERE account_id = p_account_id;

    IF v_balance > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account balance must be withdrawn/zero before closing';
    END IF;

    UPDATE Accounts SET status = 'Closed' WHERE account_id = p_account_id;
END$$
DELIMITER ;

-- usage:
-- CALL sp_close_account(3);


/* =====================================================================
   PROCEDURE 7: Product Search (Search Customers)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_search_customer;
DELIMITER $$
CREATE PROCEDURE sp_search_customer(IN p_keyword VARCHAR(100))
BEGIN
    SELECT customer_id, first_name, last_name, phone, email
    FROM Customers
    WHERE first_name LIKE CONCAT('%', p_keyword, '%')
       OR last_name  LIKE CONCAT('%', p_keyword, '%')
       OR phone      LIKE CONCAT('%', p_keyword, '%')
       OR email      LIKE CONCAT('%', p_keyword, '%');
END$$
DELIMITER ;

-- usage:
-- CALL sp_search_customer('Sharma');
-- CALL sp_search_customer('98765');


/* =====================================================================
   PROCEDURE 8: Customer Orders (Full Transaction History of a Customer)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_get_customer_transactions;
DELIMITER $$
CREATE PROCEDURE sp_get_customer_transactions(IN p_customer_id INT)
BEGIN
    SELECT t.transaction_id, t.txn_date, t.txn_type, t.amount, t.description,
           a.account_id, a.account_type
    FROM Transactions t
    JOIN Accounts a ON t.account_id = a.account_id
    WHERE a.customer_id = p_customer_id
    ORDER BY t.txn_date DESC;
END$$
DELIMITER ;

-- usage:
-- CALL sp_get_customer_transactions(1);


/* =====================================================================
   PROCEDURE 9: Sales Report (Branch-wise Performance Report)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_branch_report;
DELIMITER $$
CREATE PROCEDURE sp_branch_report(IN p_branch_id INT)
BEGIN
    SELECT
        b.branch_name,
        COUNT(DISTINCT a.account_id)               AS total_accounts,
        SUM(a.balance)                              AS total_deposits,
        (SELECT COUNT(*) FROM Loans l
           JOIN Accounts a2 ON l.customer_id = a2.customer_id
          WHERE a2.branch_id = p_branch_id)          AS total_loans_linked
    FROM Branches b
    JOIN Accounts a ON b.branch_id = a.branch_id
    WHERE b.branch_id = p_branch_id
    GROUP BY b.branch_name;
END$$
DELIMITER ;

-- usage:
-- CALL sp_branch_report(1);


/* =====================================================================
   PROCEDURE 10: Monthly Revenue (Month-wise Transaction Volume)
   ===================================================================== */
DROP PROCEDURE IF EXISTS sp_monthly_revenue;
DELIMITER $$
CREATE PROCEDURE sp_monthly_revenue(IN p_year INT)
BEGIN
    SELECT
        DATE_FORMAT(txn_date, '%Y-%m') AS txn_month,
        SUM(CASE WHEN txn_type = 'Deposit' THEN amount ELSE 0 END)     AS total_deposits,
        SUM(CASE WHEN txn_type = 'Withdrawal' THEN amount ELSE 0 END)  AS total_withdrawals,
        COUNT(*) AS total_transactions
    FROM Transactions
    WHERE YEAR(txn_date) = p_year
    GROUP BY txn_month
    ORDER BY txn_month;
END$$
DELIMITER ;

-- usage:
-- CALL sp_monthly_revenue(2025);


/* =====================================================================
   VERIFY: list all procedures created
   ===================================================================== */
SHOW PROCEDURE STATUS WHERE Db = 'bank_management_system';


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - Stored procedures move business logic into the database, so
     multiple applications (web app, mobile app, batch jobs) reuse the
     exact same validated logic instead of duplicating it.
   - Using SIGNAL SQLSTATE '45000' raises a custom error the calling
     application can catch - this is how you enforce business rules
     (e.g. "no negative balance") at the database layer, not just the
     application layer.
   - DELIMITER is changed to $$ before CREATE PROCEDURE because the
     procedure body itself contains semicolons; without changing the
     delimiter, MySQL would stop reading the statement at the first
     internal semicolon.
   - IN parameters pass values into the procedure; OUT parameters
     (not used above, but common in interviews) return a value back
     to the caller, e.g. OUT p_new_id INT.
   ===================================================================== */
