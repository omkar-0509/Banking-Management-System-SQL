/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 4: BASIC SQL QUERIES
   Covers: SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, BETWEEN,
           LIKE, IN, NOT IN, IS NULL
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   1. SELECT - retrieve data
   ===================================================================== */

-- 1.1 Select all columns from Customers
SELECT * FROM Customers;

-- 1.2 Select specific columns
SELECT first_name, last_name, phone, email FROM Customers;

-- 1.3 Select with a calculated/aliased column
SELECT account_id, balance, balance * 0.04 AS annual_interest FROM Accounts;

-- 1.4 Select and rename column headers using AS
SELECT first_name AS customer_first_name, last_name AS customer_last_name FROM Customers;


/* =====================================================================
   2. WHERE - filter rows
   ===================================================================== */

-- 2.1 Accounts with balance greater than 100000
SELECT * FROM Accounts WHERE balance > 100000;

-- 2.2 Customers who are Female
SELECT * FROM Customers WHERE gender = 'F';

-- 2.3 Employees working at branch_id = 1
SELECT * FROM Employees WHERE branch_id = 1;

-- 2.4 Multiple conditions using AND
SELECT * FROM Accounts WHERE account_type = 'Savings' AND balance > 50000;

-- 2.5 Multiple conditions using OR
SELECT * FROM Loans WHERE status = 'Defaulted' OR status = 'Closed';

-- 2.6 Using NOT
SELECT * FROM Accounts WHERE NOT status = 'Closed';


/* =====================================================================
   3. ORDER BY - sort results
   ===================================================================== */

-- 3.1 Sort accounts by balance, highest first (DESC)
SELECT account_id, balance FROM Accounts ORDER BY balance DESC;

-- 3.2 Sort customers alphabetically by first name (ASC - default)
SELECT first_name, last_name FROM Customers ORDER BY first_name ASC;

-- 3.3 Sort by multiple columns
SELECT first_name, last_name, salary FROM Employees ORDER BY branch_id ASC, salary DESC;


/* =====================================================================
   4. LIMIT - restrict number of rows
   ===================================================================== */

-- 4.1 Top 5 highest balance accounts
SELECT account_id, balance FROM Accounts ORDER BY balance DESC LIMIT 5;

-- 4.2 First 10 customers
SELECT * FROM Customers LIMIT 10;

-- 4.3 Pagination example - skip first 10, get next 10 (OFFSET)
SELECT * FROM Customers LIMIT 10 OFFSET 10;


/* =====================================================================
   5. DISTINCT - remove duplicate values
   ===================================================================== */

-- 5.1 List of unique account types
SELECT DISTINCT account_type FROM Accounts;

-- 5.2 List of unique cities where branches are located
SELECT DISTINCT city FROM Branches;

-- 5.3 List of unique loan statuses
SELECT DISTINCT status FROM Loans;

-- 5.4 Distinct combination of two columns
SELECT DISTINCT account_type, status FROM Accounts;


/* =====================================================================
   6. BETWEEN - range filter
   ===================================================================== */

-- 6.1 Accounts with balance between 50,000 and 200,000
SELECT * FROM Accounts WHERE balance BETWEEN 50000 AND 200000;

-- 6.2 Employees with salary between 40,000 and 70,000
SELECT first_name, last_name, salary FROM Employees WHERE salary BETWEEN 40000 AND 70000;

-- 6.3 Loans issued between two dates
SELECT * FROM Loans WHERE issue_date BETWEEN '2020-01-01' AND '2023-12-31';

-- 6.4 Transactions in a given amount range
SELECT * FROM Transactions WHERE amount BETWEEN 1000 AND 10000;


/* =====================================================================
   7. LIKE - pattern matching
   ===================================================================== */

-- 7.1 Customers whose first name starts with 'A'
SELECT * FROM Customers WHERE first_name LIKE 'A%';

-- 7.2 Customers whose email ends with '@mail.com'
SELECT * FROM Customers WHERE email LIKE '%@mail.com';

-- 7.3 Branches with 'Nagar' anywhere in the name
SELECT * FROM Branches WHERE branch_name LIKE '%Nagar%';

-- 7.4 Customers whose last name has 'a' as the second letter
SELECT * FROM Customers WHERE last_name LIKE '_a%';


/* =====================================================================
   8. IN - match against a list of values
   ===================================================================== */

-- 8.1 Accounts of type Savings or Current
SELECT * FROM Accounts WHERE account_type IN ('Savings', 'Current');

-- 8.2 Employees with specific designations
SELECT * FROM Employees WHERE designation IN ('Branch Manager', 'Loan Officer');

-- 8.3 Loans of a specific type
SELECT * FROM Loans WHERE loan_type IN ('Home', 'Car');

-- 8.4 Branches located in specific cities
SELECT * FROM Branches WHERE city IN ('Pune', 'Mumbai', 'Delhi');


/* =====================================================================
   9. NOT IN - exclude a list of values
   ===================================================================== */

-- 9.1 Accounts that are not Fixed Deposit
SELECT * FROM Accounts WHERE account_type NOT IN ('Fixed Deposit');

-- 9.2 Employees excluding Clerk and Cashier roles
SELECT * FROM Employees WHERE designation NOT IN ('Clerk', 'Cashier');

-- 9.3 Loans excluding closed ones
SELECT * FROM Loans WHERE status NOT IN ('Closed');

-- 9.4 Branches not from certain cities
SELECT * FROM Branches WHERE city NOT IN ('Pune', 'Mumbai');


/* =====================================================================
   10. IS NULL / IS NOT NULL - handle missing data
   ===================================================================== */

-- 10.1 Customers with no address on file
SELECT * FROM Customers WHERE address IS NULL;

-- 10.2 Customers who DO have an address
SELECT * FROM Customers WHERE address IS NOT NULL;

-- 10.3 Beneficiaries with no bank name recorded
SELECT * FROM Beneficiaries WHERE bank_name IS NULL;

-- 10.4 Transactions with a missing description
SELECT * FROM Transactions WHERE description IS NULL;


/* =====================================================================
   COMBINED EXAMPLE (interview favorite - uses several clauses together)
   ===================================================================== */

-- Top 5 Active Savings accounts with balance between 20,000 and 500,000
SELECT account_id, customer_id, account_type, balance
FROM Accounts
WHERE account_type = 'Savings'
  AND status = 'Active'
  AND balance BETWEEN 20000 AND 500000
ORDER BY balance DESC
LIMIT 5;
