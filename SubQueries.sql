/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 9: SUBQUERIES
   Covers: Single Row, Multiple Row, Correlated, EXISTS, NOT EXISTS,
           ANY, ALL
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   1. SINGLE ROW SUBQUERY
   Returns exactly ONE value -> can be used with =, >, <, >=, <=, <>
   ===================================================================== */

-- 1.1 Accounts with balance greater than the overall average balance
SELECT account_id, customer_id, balance
FROM Accounts
WHERE balance > (SELECT AVG(balance) FROM Accounts);

-- 1.2 Employee(s) earning the highest salary in the whole bank
SELECT first_name, last_name, salary
FROM Employees
WHERE salary = (SELECT MAX(salary) FROM Employees);

-- 1.3 Loan(s) with the smallest principal amount
SELECT loan_id, loan_type, principal
FROM Loans
WHERE principal = (SELECT MIN(principal) FROM Loans);

-- 1.4 Branch that has the maximum number of employees
SELECT branch_name
FROM Branches
WHERE branch_id = (
    SELECT branch_id FROM Employees
    GROUP BY branch_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

-- 1.5 Customer(s) who made the single largest transaction ever
SELECT c.first_name, c.last_name
FROM Customers c
WHERE c.customer_id = (
    SELECT a.customer_id
    FROM Transactions t
    JOIN Accounts a ON t.account_id = a.account_id
    WHERE t.amount = (SELECT MAX(amount) FROM Transactions)
);


/* =====================================================================
   2. MULTIPLE ROW SUBQUERY
   Returns a LIST of values -> used with IN, NOT IN, ANY, ALL
   ===================================================================== */

-- 2.1 Customers who have at least one loan
SELECT first_name, last_name
FROM Customers
WHERE customer_id IN (SELECT DISTINCT customer_id FROM Loans);

-- 2.2 Accounts belonging to branches located in Pune or Mumbai
SELECT account_id, balance
FROM Accounts
WHERE branch_id IN (SELECT branch_id FROM Branches WHERE city IN ('Pune', 'Mumbai'));

-- 2.3 Employees who work at branches with more than 300000 total balance
SELECT first_name, last_name, branch_id
FROM Employees
WHERE branch_id IN (
    SELECT branch_id FROM Accounts
    GROUP BY branch_id
    HAVING SUM(balance) > 300000
);

-- 2.4 Customers who have NEVER made a transaction (multi-row NOT IN)
SELECT c.first_name, c.last_name
FROM Customers c
WHERE c.customer_id NOT IN (
    SELECT DISTINCT a.customer_id
    FROM Accounts a
    JOIN Transactions t ON a.account_id = t.account_id
);


/* =====================================================================
   3. CORRELATED SUBQUERY
   Inner query references the outer query's table (runs once per outer row)
   ===================================================================== */

-- 3.1 Accounts whose balance is above the average balance of THEIR OWN branch
SELECT a1.account_id, a1.branch_id, a1.balance
FROM Accounts a1
WHERE a1.balance > (
    SELECT AVG(a2.balance)
    FROM Accounts a2
    WHERE a2.branch_id = a1.branch_id
);

-- 3.2 Employees earning more than the average salary of their own branch
SELECT e1.first_name, e1.last_name, e1.branch_id, e1.salary
FROM Employees e1
WHERE e1.salary > (
    SELECT AVG(e2.salary)
    FROM Employees e2
    WHERE e2.branch_id = e1.branch_id
);

-- 3.3 Customers whose latest transaction amount is above 20,000 (correlated + subquery on max date)
SELECT c.first_name, c.last_name
FROM Customers c
WHERE 20000 < (
    SELECT t.amount
    FROM Transactions t
    JOIN Accounts a ON t.account_id = a.account_id
    WHERE a.customer_id = c.customer_id
    ORDER BY t.txn_date DESC
    LIMIT 1
);

-- 3.4 Loans whose principal is the highest among that customer's own loans
SELECT l1.loan_id, l1.customer_id, l1.principal
FROM Loans l1
WHERE l1.principal = (
    SELECT MAX(l2.principal)
    FROM Loans l2
    WHERE l2.customer_id = l1.customer_id
);


/* =====================================================================
   4. EXISTS
   Returns TRUE if the subquery returns at least one row (stops at first
   match - often faster than IN for large datasets)
   ===================================================================== */

-- 4.1 Customers who have at least one account
SELECT c.first_name, c.last_name
FROM Customers c
WHERE EXISTS (
    SELECT 1 FROM Accounts a WHERE a.customer_id = c.customer_id
);

-- 4.2 Branches that have at least one Defaulted loan customer
SELECT DISTINCT b.branch_name
FROM Branches b
WHERE EXISTS (
    SELECT 1
    FROM Accounts a
    JOIN Loans l ON a.customer_id = l.customer_id
    WHERE a.branch_id = b.branch_id AND l.status = 'Defaulted'
);

-- 4.3 Accounts that have at least one card issued
SELECT a.account_id, a.account_type
FROM Accounts a
WHERE EXISTS (
    SELECT 1 FROM Cards c WHERE c.account_id = a.account_id
);


/* =====================================================================
   5. NOT EXISTS
   Returns TRUE if the subquery returns NO rows
   ===================================================================== */

-- 5.1 Customers who do NOT have any account
SELECT c.first_name, c.last_name
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1 FROM Accounts a WHERE a.customer_id = c.customer_id
);

-- 5.2 Accounts that do NOT have any card issued
SELECT a.account_id, a.account_type
FROM Accounts a
WHERE NOT EXISTS (
    SELECT 1 FROM Cards c WHERE c.account_id = a.account_id
);

-- 5.3 Loans that have NEVER received a single payment
SELECT l.loan_id, l.loan_type, l.customer_id
FROM Loans l
WHERE NOT EXISTS (
    SELECT 1 FROM Loan_Payments lp WHERE lp.loan_id = l.loan_id
);


/* =====================================================================
   6. ANY
   Compares a value to ANY value returned by the subquery
   (TRUE if the condition matches at least one row)
   ===================================================================== */

-- 6.1 Accounts with balance greater than ANY Fixed Deposit account balance
-- (i.e. greater than at least the smallest FD balance)
SELECT account_id, account_type, balance
FROM Accounts
WHERE balance > ANY (SELECT balance FROM Accounts WHERE account_type = 'Fixed Deposit');

-- 6.2 Employees earning more than ANY Clerk's salary
SELECT first_name, last_name, salary
FROM Employees
WHERE salary > ANY (SELECT salary FROM Employees WHERE designation = 'Clerk');

-- 6.3 Loans with principal greater than ANY Personal loan principal
SELECT loan_id, loan_type, principal
FROM Loans
WHERE principal > ANY (SELECT principal FROM Loans WHERE loan_type = 'Personal');


/* =====================================================================
   7. ALL
   Compares a value to ALL values returned by the subquery
   (TRUE only if the condition matches every row)
   ===================================================================== */

-- 7.1 Accounts with balance greater than ALL Savings account balances
-- (i.e. greater than even the largest Savings balance)
SELECT account_id, account_type, balance
FROM Accounts
WHERE balance > ALL (SELECT balance FROM Accounts WHERE account_type = 'Savings');

-- 7.2 Employees earning more than ALL Tellers (i.e. more than the highest-paid Teller)
SELECT first_name, last_name, salary
FROM Employees
WHERE salary > ALL (SELECT salary FROM Employees WHERE designation = 'Teller');

-- 7.3 Loans with interest rate greater than ALL Education loan rates
SELECT loan_id, loan_type, interest_rate
FROM Loans
WHERE interest_rate > ALL (SELECT interest_rate FROM Loans WHERE loan_type = 'Education');


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - Single-row subquery  -> use =, >, <, etc. Fails at runtime if the
     subquery unexpectedly returns more than one row.
   - Multi-row subquery   -> must use IN / NOT IN / ANY / ALL, never a
     plain "=".
   - Correlated subquery  -> re-executes once PER outer row, so it can
     be slower on large tables; often rewritable as a JOIN for
     performance.
   - EXISTS vs IN         -> EXISTS just checks for row existence and
     stops at the first match, so it's often faster than IN on large
     subquery result sets; IN materializes the full list first.
   - x > ANY(...)  means  x > MIN(...)
     x > ALL(...)  means  x > MAX(...)
     (this equivalence is a very common interview question)
   ===================================================================== */
