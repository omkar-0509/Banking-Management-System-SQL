/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 10: WINDOW FUNCTIONS
   Covers: ROW_NUMBER(), RANK(), DENSE_RANK(), LEAD(), LAG(),
           NTILE(), FIRST_VALUE(), LAST_VALUE()
   Dialect: MySQL 8+ (window functions require MySQL 8.0+)
   Run step1 (tables) and step2 (sample data) BEFORE this file.
   ===================================================================== */

USE bank_management_system;


/* =====================================================================
   1. ROW_NUMBER()
   Assigns a UNIQUE sequential number to each row within a partition
   (no ties - always 1,2,3,4... even if values are equal)
   ===================================================================== */

-- 1.1 Number every account by balance, highest first
SELECT account_id, customer_id, balance,
       ROW_NUMBER() OVER (ORDER BY balance DESC) AS row_num
FROM Accounts;

-- 1.2 Top 2 highest-balance accounts PER BRANCH (very common interview query)
SELECT * FROM (
    SELECT account_id, branch_id, balance,
           ROW_NUMBER() OVER (PARTITION BY branch_id ORDER BY balance DESC) AS rn
    FROM Accounts
) ranked
WHERE rn <= 2;

-- 1.3 Latest transaction per account (using ROW_NUMBER to pick 1 row per group)
SELECT * FROM (
    SELECT transaction_id, account_id, txn_type, amount, txn_date,
           ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY txn_date DESC) AS rn
    FROM Transactions
) latest
WHERE rn = 1;


/* =====================================================================
   2. RANK()
   Assigns rank; TIES get the SAME rank, and the next rank is skipped
   (1,2,2,4...)
   ===================================================================== */

-- 2.1 Rank employees by salary within their branch (ties share a rank)
SELECT first_name, last_name, branch_id, salary,
       RANK() OVER (PARTITION BY branch_id ORDER BY salary DESC) AS salary_rank
FROM Employees;

-- 2.2 Rank customers by their total loan principal
SELECT customer_id, SUM(principal) AS total_borrowed,
       RANK() OVER (ORDER BY SUM(principal) DESC) AS borrower_rank
FROM Loans
GROUP BY customer_id;

-- 2.3 Rank branches by total account balance
SELECT branch_id, SUM(balance) AS total_balance,
       RANK() OVER (ORDER BY SUM(balance) DESC) AS branch_rank
FROM Accounts
GROUP BY branch_id;


/* =====================================================================
   3. DENSE_RANK()
   Like RANK(), but does NOT skip numbers after a tie (1,2,2,3...)
   ===================================================================== */

-- 3.1 Dense rank of loan principals (no gaps even with ties)
SELECT loan_id, loan_type, principal,
       DENSE_RANK() OVER (ORDER BY principal DESC) AS principal_rank
FROM Loans;

-- 3.2 Dense rank of account balances within each account_type group
SELECT account_id, account_type, balance,
       DENSE_RANK() OVER (PARTITION BY account_type ORDER BY balance DESC) AS type_rank
FROM Accounts;

-- 3.3 Compare RANK vs DENSE_RANK side by side (great for explaining the difference)
SELECT employee_id, first_name, salary,
       RANK()       OVER (ORDER BY salary DESC) AS rank_val,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rank_val
FROM Employees;


/* =====================================================================
   4. LEAD()
   Looks FORWARD - fetches a value from the NEXT row in the window
   ===================================================================== */

-- 4.1 For each transaction, show the NEXT transaction amount on the same account
SELECT account_id, transaction_id, txn_date, amount,
       LEAD(amount) OVER (PARTITION BY account_id ORDER BY txn_date) AS next_txn_amount
FROM Transactions;

-- 4.2 For each loan payment, show the date of the NEXT payment (to check payment gaps)
SELECT loan_id, payment_id, payment_date,
       LEAD(payment_date) OVER (PARTITION BY loan_id ORDER BY payment_date) AS next_payment_date
FROM Loan_Payments;

-- 4.3 Difference in days between a transaction and the next one (using LEAD)
SELECT account_id, transaction_id, txn_date,
       DATEDIFF(LEAD(txn_date) OVER (PARTITION BY account_id ORDER BY txn_date), txn_date) AS days_until_next_txn
FROM Transactions;


/* =====================================================================
   5. LAG()
   Looks BACKWARD - fetches a value from the PREVIOUS row in the window
   ===================================================================== */

-- 5.1 For each transaction, show the PREVIOUS transaction amount on the same account
SELECT account_id, transaction_id, txn_date, amount,
       LAG(amount) OVER (PARTITION BY account_id ORDER BY txn_date) AS previous_txn_amount
FROM Transactions;

-- 5.2 Change in balance-affecting amount compared to the previous transaction
SELECT account_id, transaction_id, amount,
       amount - LAG(amount) OVER (PARTITION BY account_id ORDER BY txn_date) AS amount_change
FROM Transactions;

-- 5.3 Previous EMI payment date per loan (to calculate gap between payments)
SELECT loan_id, payment_id, payment_date,
       LAG(payment_date) OVER (PARTITION BY loan_id ORDER BY payment_date) AS previous_payment_date
FROM Loan_Payments;


/* =====================================================================
   6. NTILE(n)
   Splits rows into n roughly equal buckets/groups
   ===================================================================== */

-- 6.1 Split all accounts into 4 balance-based quartiles
SELECT account_id, balance,
       NTILE(4) OVER (ORDER BY balance DESC) AS balance_quartile
FROM Accounts;

-- 6.2 Split employees into 3 salary bands (High/Medium/Low group numbers)
SELECT first_name, last_name, salary,
       NTILE(3) OVER (ORDER BY salary DESC) AS salary_band
FROM Employees;

-- 6.3 Split customers into 5 groups by total loan amount (for risk segmentation)
SELECT customer_id, SUM(principal) AS total_borrowed,
       NTILE(5) OVER (ORDER BY SUM(principal) DESC) AS risk_segment
FROM Loans
GROUP BY customer_id;


/* =====================================================================
   7. FIRST_VALUE()
   Returns the FIRST value in the ordered window frame
   ===================================================================== */

-- 7.1 For each account, show its very first transaction amount alongside every row
SELECT account_id, transaction_id, txn_date, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY account_id ORDER BY txn_date) AS first_txn_amount
FROM Transactions;

-- 7.2 Highest balance account in each branch, shown next to every account in that branch
SELECT account_id, branch_id, balance,
       FIRST_VALUE(balance) OVER (PARTITION BY branch_id ORDER BY balance DESC) AS branch_top_balance
FROM Accounts;

-- 7.3 Customer's very first loan type, shown alongside all their loans
SELECT customer_id, loan_id, loan_type, issue_date,
       FIRST_VALUE(loan_type) OVER (PARTITION BY customer_id ORDER BY issue_date) AS first_loan_type
FROM Loans;


/* =====================================================================
   8. LAST_VALUE()
   Returns the LAST value in the ordered window frame
   (needs an explicit frame clause, otherwise it just returns the
   current row's own value - a very common gotcha)
   ===================================================================== */

-- 8.1 For each account, show its most recent transaction amount alongside every row
SELECT account_id, transaction_id, txn_date, amount,
       LAST_VALUE(amount) OVER (
           PARTITION BY account_id ORDER BY txn_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS latest_txn_amount
FROM Transactions;

-- 8.2 Lowest balance account in each branch, shown next to every account in that branch
SELECT account_id, branch_id, balance,
       LAST_VALUE(balance) OVER (
           PARTITION BY branch_id ORDER BY balance DESC
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS branch_lowest_balance
FROM Accounts;

-- 8.3 Customer's most recent loan type, shown alongside all their loans
SELECT customer_id, loan_id, loan_type, issue_date,
       LAST_VALUE(loan_type) OVER (
           PARTITION BY customer_id ORDER BY issue_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS most_recent_loan_type
FROM Loans;


/* =====================================================================
   INTERVIEW TIP
   =====================================================================
   - ROW_NUMBER vs RANK vs DENSE_RANK (classic interview question):
       Values:        100, 90, 90, 80
       ROW_NUMBER():   1,  2,  3,  4   (always unique, no ties)
       RANK():         1,  2,  2,  4   (ties share rank, next rank skips)
       DENSE_RANK():   1,  2,  2,  3   (ties share rank, no skip)
   - LEAD/LAG need an ORDER BY inside OVER() to make "next/previous"
     meaningful; without it, row order is undefined.
   - LAST_VALUE() gives wrong/unexpected results if you forget the
     "ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING" frame -
     by default the frame only extends to the CURRENT row, so
     LAST_VALUE just returns that row's own value.
   - All window functions run AFTER WHERE/GROUP BY/HAVING but BEFORE
     ORDER BY and LIMIT in the logical query processing order - that's
     why picking "top N per group" needs a wrapping subquery (see 1.2).
   ===================================================================== */
