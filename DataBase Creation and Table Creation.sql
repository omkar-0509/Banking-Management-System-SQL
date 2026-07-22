/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 1: CREATE DATABASE + 10 TABLES
   Dialect: MySQL 8+
   ===================================================================== */

-- 1. Create Database
DROP DATABASE IF EXISTS Bank_Management_System;
CREATE DATABASE Bank_Management_System;
USE Bank_Management_System;


-- ---------------------------------------------------------------------
-- TABLE 1: Branches
-- ---------------------------------------------------------------------
CREATE TABLE Branches (
    branch_id     INT PRIMARY KEY AUTO_INCREMENT,
    branch_name   VARCHAR(100) NOT NULL,
    city          VARCHAR(50),
    ifsc_code     VARCHAR(15) UNIQUE,
    phone         VARCHAR(15)
);


-- ---------------------------------------------------------------------
-- TABLE 2: Employees
-- ---------------------------------------------------------------------
CREATE TABLE Employees (
    employee_id   INT PRIMARY KEY AUTO_INCREMENT,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50),
    designation   VARCHAR(50),
    branch_id     INT,
    salary        DECIMAL(10,2),
    hire_date     DATE,
    FOREIGN KEY (branch_id) REFERENCES Branches(branch_id)
);


-- ---------------------------------------------------------------------
-- TABLE 3: Customers
-- ---------------------------------------------------------------------
CREATE TABLE Customers (
    customer_id   INT PRIMARY KEY AUTO_INCREMENT,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50),
    dob           DATE,
    gender        ENUM('M','F','Other'),
    phone         VARCHAR(15) UNIQUE,
    email         VARCHAR(100) UNIQUE,
    address       VARCHAR(200),
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- ---------------------------------------------------------------------
-- TABLE 4: Accounts
-- ---------------------------------------------------------------------
CREATE TABLE Accounts (
    account_id     INT PRIMARY KEY AUTO_INCREMENT,
    customer_id    INT NOT NULL,
    branch_id      INT NOT NULL,
    account_type   ENUM('Savings','Current','Fixed Deposit') DEFAULT 'Savings',
    balance        DECIMAL(12,2) DEFAULT 0.00 CHECK (balance >= 0),
    status         ENUM('Active','Inactive','Closed') DEFAULT 'Active',
    opened_date    DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (branch_id)   REFERENCES Branches(branch_id)
);


-- ---------------------------------------------------------------------
-- TABLE 5: Transactions
-- ---------------------------------------------------------------------
CREATE TABLE Transactions (
    transaction_id   INT PRIMARY KEY AUTO_INCREMENT,
    account_id       INT NOT NULL,
    txn_type         ENUM('Deposit','Withdrawal','Transfer-In','Transfer-Out') NOT NULL,
    amount           DECIMAL(12,2) NOT NULL,
    txn_date         DATETIME DEFAULT CURRENT_TIMESTAMP,
    description      VARCHAR(200),
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id)
);


-- ---------------------------------------------------------------------
-- TABLE 6: Loans
-- ---------------------------------------------------------------------
CREATE TABLE Loans (
    loan_id         INT PRIMARY KEY AUTO_INCREMENT,
    customer_id     INT NOT NULL,
    loan_type       ENUM('Home','Personal','Car','Education') NOT NULL,
    principal       DECIMAL(12,2) NOT NULL,
    interest_rate   DECIMAL(5,2) NOT NULL,
    tenure_months   INT NOT NULL,
    status          ENUM('Active','Closed','Defaulted') DEFAULT 'Active',
    issue_date      DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);


-- ---------------------------------------------------------------------
-- TABLE 7: Loan_Payments (EMI history for each loan)
-- ---------------------------------------------------------------------
CREATE TABLE Loan_Payments (
    payment_id     INT PRIMARY KEY AUTO_INCREMENT,
    loan_id        INT NOT NULL,
    payment_date   DATE DEFAULT (CURRENT_DATE),
    amount_paid    DECIMAL(12,2) NOT NULL,
    payment_mode   ENUM('Cash','Online','Cheque','Auto-Debit') DEFAULT 'Online',
    FOREIGN KEY (loan_id) REFERENCES Loans(loan_id)
);


-- ---------------------------------------------------------------------
-- TABLE 8: Cards (debit/credit cards linked to accounts)
-- ---------------------------------------------------------------------
CREATE TABLE Cards (
    card_id        INT PRIMARY KEY AUTO_INCREMENT,
    account_id     INT NOT NULL,
    card_type      ENUM('Debit','Credit') NOT NULL,
    card_number    VARCHAR(16) UNIQUE NOT NULL,
    expiry_date    DATE NOT NULL,
    card_status    ENUM('Active','Blocked','Expired') DEFAULT 'Active',
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id)
);


-- ---------------------------------------------------------------------
-- TABLE 9: Beneficiaries (payees added by customers for transfers)
-- ---------------------------------------------------------------------
CREATE TABLE Beneficiaries (
    beneficiary_id     INT PRIMARY KEY AUTO_INCREMENT,
    customer_id        INT NOT NULL,
    beneficiary_name   VARCHAR(100) NOT NULL,
    beneficiary_account VARCHAR(20) NOT NULL,
    bank_name          VARCHAR(100),
    ifsc_code          VARCHAR(15),
    added_on           DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);


-- ---------------------------------------------------------------------
-- TABLE 10: Audit_Log (tracks balance changes for security/auditing)
-- ---------------------------------------------------------------------
CREATE TABLE Audit_Log (
    audit_id      INT PRIMARY KEY AUTO_INCREMENT,
    account_id    INT,
    action        VARCHAR(50),
    old_balance   DECIMAL(12,2),
    new_balance   DECIMAL(12,2),
    action_time   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id)
);


-- ---------------------------------------------------------------------
-- Verify: list all 10 tables created
-- ---------------------------------------------------------------------
SHOW TABLES;

show databases;
