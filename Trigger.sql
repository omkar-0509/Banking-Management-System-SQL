/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 14: TRIGGERS  (10 Triggers)
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.

   Mapping (generic e-commerce examples -> banking equivalent):
   1. Stock Validation          -> Balance Validation (no negative balance)
   2. Auto Inventory Update     -> Auto Loan Status Update (close loan when fully repaid)
   3. Payment Validation        -> EMI Payment Validation (amount must be > 0)
   4. Review Rating Validation  -> Interest Rate Validation (0-30% range)
   5. Order Audit               -> Transaction Audit Log
   6. Product Audit             -> Account Balance Audit
   7. Shipping Status Update    -> Auto-Block Cards when Account is Closed
   8. Price Validation          -> Loan Principal Validation (must be > 0)
   9. Prevent Duplicate Review  -> Prevent Duplicate Active Card (same account+type)
   10. Auto Timestamp           -> Auto-set Customer created_at
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   TRIGGER 1: Stock Validation -> Balance Validation
   Prevents any UPDATE from setting an account balance below zero
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_balance_validation;
DELIMITER $$
CREATE TRIGGER trg_balance_validation
BEFORE UPDATE ON Accounts
FOR EACH ROW
BEGIN
    IF NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Balance cannot go negative';
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 2: Auto Inventory Update -> Auto Loan Status Update
   When total payments made on a loan reach/exceed its principal,
   automatically mark the loan as Closed
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_auto_close_loan;
DELIMITER $$
CREATE TRIGGER trg_auto_close_loan
AFTER INSERT ON Loan_Payments
FOR EACH ROW
BEGIN
    DECLARE v_total_paid DECIMAL(12,2);
    DECLARE v_principal  DECIMAL(12,2);

    SELECT SUM(amount_paid) INTO v_total_paid
    FROM Loan_Payments WHERE loan_id = NEW.loan_id;

    SELECT principal INTO v_principal
    FROM Loans WHERE loan_id = NEW.loan_id;

    IF v_total_paid >= v_principal THEN
        UPDATE Loans SET status = 'Closed' WHERE loan_id = NEW.loan_id;
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 3: Payment Validation -> EMI Payment Validation
   Rejects loan payment entries with zero or negative amount
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_payment_validation;
DELIMITER $$
CREATE TRIGGER trg_payment_validation
BEFORE INSERT ON Loan_Payments
FOR EACH ROW
BEGIN
    IF NEW.amount_paid <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 4: Review Rating Validation -> Interest Rate Validation
   Ensures loan interest rate always falls within a realistic range
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_interest_rate_validation;
DELIMITER $$
CREATE TRIGGER trg_interest_rate_validation
BEFORE INSERT ON Loans
FOR EACH ROW
BEGIN
    IF NEW.interest_rate < 0 OR NEW.interest_rate > 30 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Interest rate must be between 0 and 30 percent';
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 5: Order Audit -> Transaction Audit Log
   Every new transaction automatically writes an audit entry
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_transaction_audit;
DELIMITER $$
CREATE TRIGGER trg_transaction_audit
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    DECLARE v_current_balance DECIMAL(12,2);

    SELECT balance INTO v_current_balance FROM Accounts WHERE account_id = NEW.account_id;

    INSERT INTO Audit_Log (account_id, action, old_balance, new_balance)
    VALUES (
        NEW.account_id,
        CONCAT('Transaction Logged: ', NEW.txn_type),
        v_current_balance,
        v_current_balance
    );
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 6: Product Audit -> Account Balance Audit
   Every time an account's balance actually changes, log old vs new
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_account_balance_audit;
DELIMITER $$
CREATE TRIGGER trg_account_balance_audit
AFTER UPDATE ON Accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance THEN
        INSERT INTO Audit_Log (account_id, action, old_balance, new_balance)
        VALUES (NEW.account_id, 'Balance Update', OLD.balance, NEW.balance);
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 7: Shipping Status Update -> Auto-Block Cards on Account Closure
   When an account status changes to 'Closed', automatically block
   every card linked to it
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_auto_block_cards;
DELIMITER $$
CREATE TRIGGER trg_auto_block_cards
AFTER UPDATE ON Accounts
FOR EACH ROW
BEGIN
    IF NEW.status = 'Closed' AND OLD.status <> 'Closed' THEN
        UPDATE Cards SET card_status = 'Blocked' WHERE account_id = NEW.account_id;
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 8: Price Validation -> Loan Principal Validation
   Rejects loan applications with zero or negative principal
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_loan_principal_validation;
DELIMITER $$
CREATE TRIGGER trg_loan_principal_validation
BEFORE INSERT ON Loans
FOR EACH ROW
BEGIN
    IF NEW.principal <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan principal must be greater than zero';
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 9: Prevent Duplicate Review -> Prevent Duplicate Active Card
   Blocks issuing a second ACTIVE card of the same type on one account
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_prevent_duplicate_card;
DELIMITER $$
CREATE TRIGGER trg_prevent_duplicate_card
BEFORE INSERT ON Cards
FOR EACH ROW
BEGIN
    DECLARE v_existing_count INT;

    SELECT COUNT(*) INTO v_existing_count
    FROM Cards
    WHERE account_id = NEW.account_id
      AND card_type = NEW.card_type
      AND card_status = 'Active';

    IF v_existing_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'An active card of this type already exists for this account';
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   TRIGGER 10: Auto Timestamp -> Auto-set Customer created_at
   Guarantees created_at is always populated, even if the application
   forgets to send it (demonstrates the auto-timestamp pattern)
   ===================================================================== */
DROP TRIGGER IF EXISTS trg_auto_timestamp_customer;
DELIMITER $$
CREATE TRIGGER trg_auto_timestamp_customer
BEFORE INSERT ON Customers
FOR EACH ROW
BEGIN
    IF NEW.created_at IS NULL THEN
        SET NEW.created_at = NOW();
    END IF;
END$$
DELIMITER ;


/* =====================================================================
   VERIFY: list all triggers created
   ===================================================================== */
SHOW TRIGGERS FROM bank_management_system;


/* =====================================================================
   QUICK TEST EXAMPLES (uncomment to try)
   =====================================================================
   -- Trigger 1: should fail (negative balance)
   -- UPDATE Accounts SET balance = -500 WHERE account_id = 1;

   -- Trigger 2: should auto-close loan 1 if payments reach its principal
   -- INSERT INTO Loan_Payments (loan_id, amount_paid, payment_mode) VALUES (1, 200000, 'Online');

   -- Trigger 3: should fail (zero payment)
   -- INSERT INTO Loan_Payments (loan_id, amount_paid, payment_mode) VALUES (1, 0, 'Cash');

   -- Trigger 4: should fail (interest rate out of range)
   -- INSERT INTO Loans (customer_id, loan_type, principal, interest_rate, tenure_months)
   -- VALUES (1, 'Personal', 50000, 45, 12);

   -- Trigger 7: closing an account should auto-block its cards
   -- UPDATE Accounts SET balance = 0 WHERE account_id = 1;
   -- UPDATE Accounts SET status = 'Closed' WHERE account_id = 1;
   -- SELECT * FROM Cards WHERE account_id = 1;

   -- Trigger 9: should fail if account 1 already has an Active Debit card
   -- INSERT INTO Cards (account_id, card_type, card_number, expiry_date)
   -- VALUES (1, 'Debit', '4999888877776666', '2030-01-01');
   ===================================================================== */


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - BEFORE triggers can modify NEW values or block the operation
     entirely (via SIGNAL) before it's written - used for validation.
   - AFTER triggers run once the change is already committed to the
     row - used for side effects like logging/auditing or cascading
     updates to OTHER tables (like auto-blocking cards).
   - A trigger fires once per affected ROW, not once per statement -
     an UPDATE touching 100 rows fires the trigger 100 times.
   - Triggers are invisible to the application layer, which is a
     double-edged sword: business rules are enforced no matter which
     app touches the database, but debugging "who changed this row"
     can be harder since the logic isn't in your app code.
   ===================================================================== */
