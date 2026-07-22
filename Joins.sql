/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 5: JOINS
   Covers: INNER JOIN, LEFT JOIN, RIGHT JOIN, CROSS JOIN, SELF JOIN
   Dialect: MySQL 8+
   Run step1 (tables) and step2 (sample data) BEFORE this file.
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   1. INNER JOIN - only matching rows from both tables
   ===================================================================== */

-- 1.1 Customers with their account details
SELECT c.customer_id, c.first_name, c.last_name, a.account_id, a.account_type, a.balance
FROM Customers c
INNER JOIN Accounts a ON c.customer_id = a.customer_id;

-- 1.2 Accounts with their branch details
SELECT a.account_id, a.balance, b.branch_name, b.city
FROM Accounts a
INNER JOIN Branches b ON a.branch_id = b.branch_id;

-- 1.3 Three-table INNER JOIN: customer + account + branch
SELECT c.first_name, c.last_name, a.account_type, a.balance, b.branch_name
FROM Customers c
INNER JOIN Accounts a ON c.customer_id = a.customer_id
INNER JOIN Branches b ON a.branch_id = b.branch_id;

-- 1.4 Customers who have taken loans (only those with a matching loan row)
SELECT c.first_name, c.last_name, l.loan_type, l.principal, l.status
FROM Customers c
INNER JOIN Loans l ON c.customer_id = l.customer_id;

-- 1.5 Loans with their payment history
SELECT l.loan_id, l.loan_type, lp.payment_date, lp.amount_paid
FROM Loans l
INNER JOIN Loan_Payments lp ON l.loan_id = lp.loan_id;

-- 1.6 Accounts with their linked cards
SELECT a.account_id, c.card_type, c.card_number, c.card_status
FROM Accounts a
INNER JOIN Cards c ON a.account_id = c.account_id;


/* =====================================================================
   2. LEFT JOIN - all rows from left table, matched rows from right
   (unmatched right-side columns show as NULL)
   ===================================================================== */

-- 2.1 All customers, with account info if they have one (else NULL)
SELECT c.customer_id, c.first_name, c.last_name, a.account_id, a.balance
FROM Customers c
LEFT JOIN Accounts a ON c.customer_id = a.customer_id;

-- 2.2 All customers, showing loan info if they have a loan (else NULL)
-- --> useful to find customers who have NEVER taken a loan
SELECT c.customer_id, c.first_name, c.last_name, l.loan_id, l.loan_type
FROM Customers c
LEFT JOIN Loans l ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;

-- 2.3 All accounts, with card info if issued (else NULL)
-- --> useful to find accounts with NO card issued
SELECT a.account_id, a.account_type, c.card_id, c.card_type
FROM Accounts a
LEFT JOIN Cards c ON a.account_id = c.account_id
WHERE c.card_id IS NULL;

-- 2.4 All branches, with employee count (branches with 0 employees still show up)
SELECT b.branch_name, COUNT(e.employee_id) AS total_employees
FROM Branches b
LEFT JOIN Employees e ON b.branch_id = e.branch_id
GROUP BY b.branch_name;


/* =====================================================================
   3. RIGHT JOIN - all rows from right table, matched rows from left
   (mirror image of LEFT JOIN)
   ===================================================================== */

-- 3.1 All accounts, with customer info (right table = Customers is guaranteed complete)
SELECT a.account_id, a.balance, c.first_name, c.last_name
FROM Accounts a
RIGHT JOIN Customers c ON a.customer_id = c.customer_id;

-- 3.2 All branches shown even if they currently have no accounts
SELECT br.branch_name, a.account_id, a.balance
FROM Accounts a
RIGHT JOIN Branches br ON a.branch_id = br.branch_id;

-- 3.3 All loans shown even if a customer record was somehow removed (data-integrity check)
SELECT l.loan_id, l.loan_type, c.first_name, c.last_name
FROM Customers c
RIGHT JOIN Loans l ON c.customer_id = l.customer_id;

-- NOTE: Any RIGHT JOIN can be rewritten as a LEFT JOIN by swapping table order.
-- Example 3.1 rewritten as LEFT JOIN:
SELECT a.account_id, a.balance, c.first_name, c.last_name
FROM Customers c
LEFT JOIN Accounts a ON a.customer_id = c.customer_id;


/* =====================================================================
   4. CROSS JOIN - Cartesian product (every row of A with every row of B)
   Use carefully - result size = rows(A) x rows(B)
   ===================================================================== */

-- 4.1 Every branch paired with every loan type (useful to build a
-- "branch-wise loan type offering" planning grid)
SELECT b.branch_name, l.loan_type
FROM Branches b
CROSS JOIN (SELECT DISTINCT loan_type FROM Loans) l;

-- 4.2 Every account type paired with every card type (product matrix)
SELECT DISTINCT a.account_type, c.card_type
FROM Accounts a
CROSS JOIN Cards c;

-- 4.3 Small controlled CROSS JOIN example: first 3 branches x first 3 employees
SELECT b.branch_name, e.first_name
FROM (SELECT * FROM Branches LIMIT 3) b
CROSS JOIN (SELECT * FROM Employees LIMIT 3) e;


/* =====================================================================
   5. SELF JOIN - a table joined with itself
   ===================================================================== */

-- 5.1 Compare employees within the same branch (find colleague pairs)
SELECT e1.first_name AS employee_1, e2.first_name AS employee_2, e1.branch_id
FROM Employees e1
JOIN Employees e2
  ON e1.branch_id = e2.branch_id
 AND e1.employee_id < e2.employee_id
ORDER BY e1.branch_id;

-- 5.2 Find employees who earn MORE than another employee in the same branch
SELECT e1.first_name AS higher_paid, e1.salary AS salary_1,
       e2.first_name AS lower_paid, e2.salary AS salary_2, e1.branch_id
FROM Employees e1
JOIN Employees e2
  ON e1.branch_id = e2.branch_id
 AND e1.salary > e2.salary;

-- 5.3 Customers who share the same city as another customer's branch
-- (self join style comparison on Branches for city-mates)
SELECT b1.branch_name AS branch_a, b2.branch_name AS branch_b, b1.city
FROM Branches b1
JOIN Branches b2
  ON b1.city = b2.city
 AND b1.branch_id <> b2.branch_id;

-- 5.4 Find customers with matching last names (possible family accounts)
SELECT c1.first_name AS customer_1, c2.first_name AS customer_2, c1.last_name
FROM Customers c1
JOIN Customers c2
  ON c1.last_name = c2.last_name
 AND c1.customer_id < c2.customer_id;


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - INNER JOIN  -> only rows that match on both sides.
   - LEFT JOIN   -> all rows from the left table, NULLs where no match
                    on the right. Very common for "find missing/unmatched
                    records" questions (WHERE right.col IS NULL).
   - RIGHT JOIN  -> mirror of LEFT JOIN; MySQL supports it, but many
                    developers just swap table order and use LEFT JOIN
                    for consistency.
   - CROSS JOIN  -> Cartesian product, no ON condition; used for building
                    combinations/grids, not for normal relational lookups.
   - SELF JOIN   -> not a different JOIN keyword; it's a regular JOIN
                    where a table is aliased twice to compare its own rows.
   ===================================================================== */
