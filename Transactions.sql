/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 15: TRANSACTIONS (TCL - Transaction Control Language)
   Dialect: MySQL 8+ (requires InnoDB engine - default in MySQL 8)
   Run step1 (tables) and step2 (sample data) BEFORE this file.

   Mapping (generic e-commerce examples -> banking equivalent):
   1. Place Order        -> Fund Transfer (debit one account, credit another)
   2. Cancel Order        -> Cancel Loan Application
   3. Payment Process     -> Loan EMI Payment (multi-step, atomic)
   4. Refund              -> Reverse a Wrong Transaction
   5. Inventory Update    -> Branch Balance Reconciliation
   6. Shipment Process    -> Card Issuance Process
   7. Rollback            -> Rollback demo (undo on failure)
   8. Savepoint           -> Savepoint demo (partial rollback)
   ===================================================================== */

USE bank_management_system;

-- InnoDB is transactional by default in MySQL 8; MyISAM is NOT.
-- Confirm engine (should show InnoDB):
SELECT TABLE_NAME, ENGINE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'bank_management_system';


/* =====================================================================
   1. PLACE ORDER -> FUND TRANSFER
   Debit one account and credit another as a SINGLE atomic unit.
   If either step fails, BOTH are undone - the money can never
   "disappear" mid-transfer.
   ===================================================================== */

START TRANSACTION;

    -- Debit ₹5000 from account 2
    UPDATE Accounts SET balance = balance - 5000 WHERE account_id = 2;

    -- Credit ₹5000 to account 4
    UPDATE Accounts SET balance = balance + 5000 WHERE account_id = 4;

    -- Log both legs of the transfer
    INSERT INTO Transactions (account_id, txn_type, amount, description)
    VALUES (2, 'Transfer-Out', 5000, 'Transfer to account 4');

    INSERT INTO Transactions (account_id, txn_type, amount, description)
    VALUES (4, 'Transfer-In', 5000, 'Transfer from account 2');

COMMIT;   -- all 4 statements succeed together, or none do


/* =====================================================================
   2. CANCEL ORDER -> CANCEL LOAN APPLICATION
   If a loan was just applied for by mistake, undo the insert and any
   related audit entry as one atomic action.
   ===================================================================== */

START TRANSACTION;

    -- Suppose loan_id 23 was just inserted by mistake
    -- (using a safe example customer_id that exists)
    INSERT INTO Loans (customer_id, loan_type, principal, interest_rate, tenure_months, status)
    VALUES (5, 'Personal', 100000, 11, 12, 'Active');

    SET @mistaken_loan_id = LAST_INSERT_ID();

    -- Realize it was a mistake -> cancel by rolling back instead of committing
    DELETE FROM Loans WHERE loan_id = @mistaken_loan_id;

ROLLBACK;   -- undoes the INSERT (and the DELETE never even needed to run in
            -- a real scenario - ROLLBACK alone would remove the INSERT)


/* =====================================================================
   3. PAYMENT PROCESS -> LOAN EMI PAYMENT
   Multi-step: record the EMI payment, then deduct it from the
   customer's linked account balance - both must succeed together.
   ===================================================================== */

START TRANSACTION;

    -- Step 1: record the EMI payment against the loan
    INSERT INTO Loan_Payments (loan_id, payment_date, amount_paid, payment_mode)
    VALUES (1, CURDATE(), 12000, 'Auto-Debit');

    -- Step 2: deduct the EMI amount from the customer's account (account_id 1)
    UPDATE Accounts SET balance = balance - 12000 WHERE account_id = 1;

    -- Step 3: log the withdrawal as a transaction
    INSERT INTO Transactions (account_id, txn_type, amount, description)
    VALUES (1, 'Withdrawal', 12000, 'Loan EMI auto-debit');

COMMIT;


/* =====================================================================
   4. REFUND -> REVERSE A WRONG TRANSACTION
   A transaction was posted in error; reverse it with an equal and
   opposite entry, and restore the balance - atomically.
   ===================================================================== */

START TRANSACTION;

    -- Original mistaken withdrawal of ₹3000 was transaction_id 2 on account 1
    -- Refund it back to the customer
    UPDATE Accounts SET balance = balance + 3000 WHERE account_id = 1;

    INSERT INTO Transactions (account_id, txn_type, amount, description)
    VALUES (1, 'Deposit', 3000, 'Refund for erroneous withdrawal (txn_id 2)');

COMMIT;


/* =====================================================================
   5. INVENTORY UPDATE -> BRANCH BALANCE RECONCILIATION
   Adjust several accounts in one branch together (e.g. year-end
   interest credit) - either every account gets updated, or none do.
   ===================================================================== */

START TRANSACTION;

    -- Credit 2% interest to every Savings account in branch 1
    UPDATE Accounts
    SET balance = balance * 1.02
    WHERE branch_id = 1 AND account_type = 'Savings';

    -- Log the reconciliation event
    INSERT INTO Audit_Log (account_id, action, old_balance, new_balance)
    SELECT account_id, 'Interest Credit Reconciliation', balance / 1.02, balance
    FROM Accounts
    WHERE branch_id = 1 AND account_type = 'Savings';

COMMIT;


/* =====================================================================
   6. SHIPMENT PROCESS -> CARD ISSUANCE PROCESS
   Issuing a card involves multiple related inserts - all must
   succeed together or the card is not considered "issued".
   ===================================================================== */

START TRANSACTION;

    INSERT INTO Cards (account_id, card_type, card_number, expiry_date, card_status)
    VALUES (2, 'Credit', '4111222233334444', '2030-12-01', 'Active');

    SET @new_card_id = LAST_INSERT_ID();

    INSERT INTO Audit_Log (account_id, action, old_balance, new_balance)
    SELECT account_id, CONCAT('New Card Issued - card_id ', @new_card_id), balance, balance
    FROM Accounts WHERE account_id = 2;

COMMIT;


/* =====================================================================
   7. ROLLBACK - explicit failure-handling demo
   Shows the pattern you'd use in application code: check a condition
   mid-transaction and roll back everything if something is wrong.
   ===================================================================== */

START TRANSACTION;

    UPDATE Accounts SET balance = balance - 999999 WHERE account_id = 3;

    -- In application code you would check @@ROW_COUNT / resulting balance here.
    -- Simulating a failed business-rule check (insufficient funds):
    SET @current_balance = (SELECT balance FROM Accounts WHERE account_id = 3);

    -- Since account 3 clearly cannot go this negative, roll everything back:
ROLLBACK;

-- Verify nothing changed:
SELECT account_id, balance FROM Accounts WHERE account_id = 3;


/* =====================================================================
   8. SAVEPOINT - partial rollback within a larger transaction
   Lets you undo PART of a transaction while keeping earlier,
   already-valid steps intact.
   ===================================================================== */

START TRANSACTION;

    -- Step A: deposit into account 1 (this part is fine, we want to keep it)
    UPDATE Accounts SET balance = balance + 10000 WHERE account_id = 1;
    INSERT INTO Transactions (account_id, txn_type, amount, description)
    VALUES (1, 'Deposit', 10000, 'Cash deposit');

    SAVEPOINT after_deposit;

    -- Step B: attempt a risky withdrawal from account 5 (this part might fail)
    UPDATE Accounts SET balance = balance - 999999 WHERE account_id = 5;

    -- Business rule check: this withdrawal is invalid (would go negative)
    -- Roll back ONLY to the savepoint - Step A above is preserved
    ROLLBACK TO SAVEPOINT after_deposit;

COMMIT;   -- commits Step A only; Step B was undone by the savepoint rollback

-- Verify: account 1 balance increased by 10000, account 5 is untouched
SELECT account_id, balance FROM Accounts WHERE account_id IN (1, 5);


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - ACID: Atomicity (all-or-nothing), Consistency (valid state to
     valid state), Isolation (concurrent transactions don't interfere),
     Durability (once committed, survives a crash). Transactions exist
     to guarantee these four properties.
   - COMMIT makes all changes in the transaction permanent; ROLLBACK
     undoes everything back to the last COMMIT (or to a SAVEPOINT).
   - SAVEPOINT lets you undo part of a transaction without discarding
     the whole thing - useful for multi-step processes where an early
     step is safe to keep even if a later step fails.
   - By default MySQL runs in autocommit mode (every statement commits
     immediately). START TRANSACTION explicitly turns autocommit off
     until the next COMMIT or ROLLBACK.
   - Only the InnoDB storage engine supports transactions/rollback in
     MySQL; MyISAM tables ignore ROLLBACK entirely - a classic
     interview trap question.
   ===================================================================== */
