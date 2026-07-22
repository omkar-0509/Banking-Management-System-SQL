/* =====================================================================
   BANKING MANAGEMENT SYSTEM
   STEP 2: INSERT SAMPLE DATA (20+ rows per table)
   Dialect: MySQL 8+
   Run step1_create_db_tables.sql FIRST before this file.
   ===================================================================== */

USE bank_management_system;


-- ============ BRANCHES (20) ============

INSERT INTO Branches (branch_name, city, ifsc_code, phone) VALUES
('MG Road Branch', 'Pune', 'BANK001000', '0204000000'),
('Andheri Branch', 'Mumbai', 'BANK001001', '0204000001'),
('Connaught Place Branch', 'Delhi', 'BANK001002', '0204000002'),
('Koramangala Branch', 'Bengaluru', 'BANK001003', '0204000003'),
('Banjara Hills Branch', 'Hyderabad', 'BANK001004', '0204000004'),
('T Nagar Branch', 'Chennai', 'BANK001005', '0204000005'),
('Salt Lake Branch', 'Kolkata', 'BANK001006', '0204000006'),
('Sadar Branch', 'Nagpur', 'BANK001007', '0204000007'),
('Malviya Nagar Branch', 'Jaipur', 'BANK001008', '0204000008'),
('Navrangpura Branch', 'Ahmedabad', 'BANK001009', '0204000009'),
('Camp Branch', 'Pune', 'BANK001010', '0204000010'),
('Bandra Branch', 'Mumbai', 'BANK001011', '0204000011'),
('Karol Bagh Branch', 'Delhi', 'BANK001012', '0204000012'),
('Indiranagar Branch', 'Bengaluru', 'BANK001013', '0204000013'),
('Jubilee Hills Branch', 'Hyderabad', 'BANK001014', '0204000014'),
('Anna Nagar Branch', 'Chennai', 'BANK001015', '0204000015'),
('Park Street Branch', 'Kolkata', 'BANK001016', '0204000016'),
('Dharampeth Branch', 'Nagpur', 'BANK001017', '0204000017'),
('Vaishali Nagar Branch', 'Jaipur', 'BANK001018', '0204000018'),
('Satellite Branch', 'Ahmedabad', 'BANK001019', '0204000019');


-- ============ EMPLOYEES (22) ============

INSERT INTO Employees (first_name, last_name, designation, branch_id, salary, hire_date) VALUES
('Rohan', 'Joshi', 'Branch Manager', 1, 71562.74, '2015-12-09'),
('Ananya', 'Mehta', 'Clerk', 2, 45917.97, '2017-12-04'),
('Vikram', 'Nair', 'Loan Officer', 3, 73985.47, '2023-02-19'),
('Neha', 'Sharma', 'Cashier', 4, 57424.92, '2015-02-07'),
('Karan', 'Verma', 'Accountant', 5, 45122.96, '2015-09-07'),
('Aditi', 'Deshmukh', 'Teller', 6, 76541.27, '2023-07-08'),
('Rahul', 'Kulkarni', 'Assistant Manager', 7, 59198.59, '2019-01-25'),
('Priya', 'Gupta', 'Branch Manager', 8, 82378.25, '2021-06-09'),
('Amit', 'Reddy', 'Clerk', 9, 40106.17, '2020-02-03'),
('Sneha', 'Iyer', 'Loan Officer', 10, 54695.27, '2020-06-20'),
('Arjun', 'Kapoor', 'Cashier', 11, 47193.86, '2015-12-15'),
('Pooja', 'Chavan', 'Accountant', 12, 64854.83, '2021-02-18'),
('Siddharth', 'Bhat', 'Teller', 13, 49056.59, '2020-10-07'),
('Kavya', 'Agarwal', 'Assistant Manager', 14, 75797.17, '2015-11-08'),
('Manish', 'Menon', 'Branch Manager', 15, 80249.44, '2016-04-28'),
('Ritu', 'Malhotra', 'Clerk', 16, 36565.09, '2019-08-21'),
('Suresh', 'Pillai', 'Loan Officer', 17, 84217.18, '2017-06-12'),
('Divya', 'Patil', 'Cashier', 18, 43617.96, '2019-12-22'),
('Nikhil', 'Singh', 'Accountant', 19, 72122.3, '2017-09-24'),
('Meera', 'Rao', 'Teller', 20, 45912.71, '2022-07-09'),
('Rajesh', 'Joshi', 'Assistant Manager', 1, 94319.02, '2023-04-22'),
('Shalini', 'Mehta', 'Branch Manager', 2, 51078.38, '2015-04-27');


-- ============ CUSTOMERS (25) ============

INSERT INTO Customers (first_name, last_name, dob, gender, phone, email, address) VALUES
('Rohan', 'Patil', '1972-06-13', 'F', '9876510000', 'rohan.patil0@mail.com', 'Pune, India'),
('Ananya', 'Singh', '1974-04-19', 'F', '9876510001', 'ananya.singh1@mail.com', 'Mumbai, India'),
('Vikram', 'Rao', '1983-11-16', 'F', '9876510002', 'vikram.rao2@mail.com', 'Delhi, India'),
('Neha', 'Joshi', '1999-03-09', 'M', '9876510003', 'neha.joshi3@mail.com', 'Bengaluru, India'),
('Karan', 'Mehta', '1985-12-18', 'F', '9876510004', 'karan.mehta4@mail.com', 'Hyderabad, India'),
('Aditi', 'Nair', '1997-10-13', 'F', '9876510005', 'aditi.nair5@mail.com', 'Chennai, India'),
('Rahul', 'Sharma', '1984-03-17', 'F', '9876510006', 'rahul.sharma6@mail.com', 'Kolkata, India'),
('Priya', 'Verma', '1975-01-28', 'M', '9876510007', 'priya.verma7@mail.com', 'Nagpur, India'),
('Amit', 'Deshmukh', '1979-11-06', 'F', '9876510008', 'amit.deshmukh8@mail.com', 'Jaipur, India'),
('Sneha', 'Kulkarni', '1974-07-13', 'F', '9876510009', 'sneha.kulkarni9@mail.com', 'Ahmedabad, India'),
('Arjun', 'Gupta', '2003-05-18', 'M', '9876510010', 'arjun.gupta10@mail.com', 'Pune, India'),
('Pooja', 'Reddy', '1977-11-18', 'F', '9876510011', 'pooja.reddy11@mail.com', 'Mumbai, India'),
('Siddharth', 'Iyer', '1991-02-10', 'F', '9876510012', 'siddharth.iyer12@mail.com', 'Delhi, India'),
('Kavya', 'Kapoor', '1980-08-01', 'F', '9876510013', 'kavya.kapoor13@mail.com', 'Bengaluru, India'),
('Manish', 'Chavan', '2002-03-17', 'M', '9876510014', 'manish.chavan14@mail.com', 'Hyderabad, India'),
('Ritu', 'Bhat', '1989-11-17', 'M', '9876510015', 'ritu.bhat15@mail.com', 'Chennai, India'),
('Suresh', 'Agarwal', '1979-06-25', 'M', '9876510016', 'suresh.agarwal16@mail.com', 'Kolkata, India'),
('Divya', 'Menon', '2003-01-20', 'F', '9876510017', 'divya.menon17@mail.com', 'Nagpur, India'),
('Nikhil', 'Malhotra', '2001-01-04', 'F', '9876510018', 'nikhil.malhotra18@mail.com', 'Jaipur, India'),
('Meera', 'Pillai', '1989-04-02', 'M', '9876510019', 'meera.pillai19@mail.com', 'Ahmedabad, India'),
('Rajesh', 'Patil', '1975-02-24', 'F', '9876510020', 'rajesh.patil20@mail.com', 'Pune, India'),
('Shalini', 'Singh', '1974-09-25', 'M', '9876510021', 'shalini.singh21@mail.com', 'Mumbai, India'),
('Varun', 'Rao', '1978-11-16', 'M', '9876510022', 'varun.rao22@mail.com', 'Delhi, India'),
('Isha', 'Joshi', '1986-09-28', 'F', '9876510023', 'isha.joshi23@mail.com', 'Bengaluru, India'),
('Tarun', 'Mehta', '1983-09-25', 'M', '9876510024', 'tarun.mehta24@mail.com', 'Hyderabad, India');


-- ============ ACCOUNTS (25) ============

INSERT INTO Accounts (customer_id, branch_id, account_type, balance, status, opened_date) VALUES
(1, 1, 'Savings', 428056.43, 'Active', '2022-11-21'),
(2, 2, 'Current', 224678.88, 'Active', '2024-08-04'),
(3, 3, 'Fixed Deposit', 149495.46, 'Active', '2017-06-01'),
(4, 4, 'Savings', 353396.92, 'Inactive', '2019-10-08'),
(5, 5, 'Current', 5307.31, 'Active', '2016-04-03'),
(6, 6, 'Fixed Deposit', 543346.59, 'Active', '2021-02-17'),
(7, 7, 'Savings', 143564.78, 'Active', '2023-04-18'),
(8, 8, 'Current', 80254.8, 'Inactive', '2023-04-26'),
(9, 9, 'Fixed Deposit', 284310.79, 'Active', '2022-04-04'),
(10, 10, 'Savings', 59061.56, 'Active', '2022-06-14'),
(11, 11, 'Current', 247250.26, 'Active', '2016-11-21'),
(12, 12, 'Fixed Deposit', 590514.96, 'Inactive', '2017-01-13'),
(13, 13, 'Savings', 437199.94, 'Active', '2017-04-07'),
(14, 14, 'Current', 114935.14, 'Active', '2023-03-14'),
(15, 15, 'Fixed Deposit', 110909.33, 'Active', '2023-04-28'),
(16, 16, 'Savings', 554036.09, 'Inactive', '2023-09-04'),
(17, 17, 'Current', 31302.41, 'Active', '2024-01-03'),
(18, 18, 'Fixed Deposit', 555893.82, 'Active', '2019-03-14'),
(19, 19, 'Savings', 291899.03, 'Active', '2019-07-02'),
(20, 20, 'Current', 99617.64, 'Inactive', '2016-07-09'),
(21, 1, 'Fixed Deposit', 555984.33, 'Active', '2023-05-14'),
(22, 2, 'Savings', 418258.31, 'Active', '2024-11-23'),
(23, 3, 'Current', 292516.18, 'Active', '2019-05-07'),
(24, 4, 'Fixed Deposit', 581256.91, 'Inactive', '2024-01-24'),
(25, 5, 'Savings', 188849.28, 'Active', '2016-10-16');


-- ============ TRANSACTIONS (30) ============

INSERT INTO Transactions (account_id, txn_type, amount, txn_date, description) VALUES
(17, 'Deposit', 46009.66, '2025-03-02 17:05:00', 'Cheque deposit'),
(6, 'Withdrawal', 3891.81, '2025-11-28 12:25:00', 'ATM withdrawal'),
(4, 'Transfer-In', 47109.01, '2025-04-19 18:02:00', 'Transfer received'),
(20, 'Transfer-Out', 4558.18, '2025-10-19 17:20:00', 'Utility payment'),
(9, 'Deposit', 10610.83, '2025-04-09 15:08:00', 'Bonus credit'),
(22, 'Withdrawal', 32452.29, '2025-06-25 10:00:00', 'Shopping'),
(15, 'Transfer-In', 31247.38, '2025-02-03 17:13:00', 'Transfer received'),
(17, 'Transfer-Out', 13627.42, '2025-02-08 14:18:00', 'Online purchase'),
(6, 'Deposit', 22190.14, '2025-12-10 18:51:00', 'Cheque deposit'),
(21, 'Withdrawal', 26682.56, '2025-05-22 10:56:00', 'Rent payment'),
(5, 'Transfer-In', 13591.06, '2025-12-18 11:17:00', 'Received from family'),
(10, 'Transfer-Out', 30439.08, '2025-06-07 13:32:00', 'Utility payment'),
(16, 'Deposit', 12930.5, '2025-02-21 15:53:00', 'Salary credit'),
(9, 'Withdrawal', 2682.29, '2025-03-21 13:10:00', 'Bill payment'),
(24, 'Transfer-In', 22370.86, '2025-07-18 09:07:00', 'Transfer received'),
(3, 'Transfer-Out', 47280.02, '2025-03-18 09:53:00', 'Utility payment'),
(12, 'Deposit', 29334.22, '2025-07-05 09:19:00', 'Cash deposit'),
(12, 'Withdrawal', 44999.58, '2025-06-07 12:42:00', 'ATM withdrawal'),
(4, 'Transfer-In', 18007.09, '2025-07-20 11:59:00', 'Transfer received'),
(8, 'Transfer-Out', 43297.98, '2025-07-01 11:47:00', 'Sent to friend'),
(11, 'Deposit', 39228.13, '2025-11-28 12:17:00', 'Business income'),
(6, 'Withdrawal', 39475.04, '2025-07-28 09:54:00', 'ATM withdrawal'),
(16, 'Transfer-In', 11510.47, '2025-06-10 12:14:00', 'Refund received'),
(1, 'Transfer-Out', 33171.64, '2025-06-09 10:49:00', 'Online purchase'),
(9, 'Deposit', 17881.73, '2025-07-22 17:21:00', 'Cheque deposit'),
(1, 'Withdrawal', 6209.42, '2025-03-19 13:02:00', 'Bill payment'),
(4, 'Transfer-In', 30030.28, '2025-12-26 14:27:00', 'Refund received'),
(20, 'Transfer-Out', 49219.67, '2025-07-19 12:16:00', 'Sent to friend'),
(2, 'Deposit', 35584.87, '2025-09-26 17:43:00', 'Salary credit'),
(24, 'Withdrawal', 47043.02, '2025-06-14 10:42:00', 'Cash withdrawal');


-- ============ LOANS (22) ============

INSERT INTO Loans (customer_id, loan_type, principal, interest_rate, tenure_months, status, issue_date) VALUES
(11, 'Home', 3681043.93, 11.31, 12, 'Active', '2023-05-17'),
(10, 'Personal', 350101.81, 9.12, 180, 'Active', '2020-09-05'),
(7, 'Car', 678401.7, 13.11, 180, 'Closed', '2023-03-20'),
(19, 'Education', 440759.9, 10.56, 12, 'Defaulted', '2020-05-07'),
(14, 'Home', 4250155.9, 10.94, 36, 'Active', '2021-08-15'),
(22, 'Personal', 146165.63, 10.08, 240, 'Active', '2023-03-22'),
(3, 'Car', 555407.76, 11.32, 120, 'Closed', '2020-02-27'),
(25, 'Education', 387894.88, 9.02, 240, 'Defaulted', '2019-03-01'),
(2, 'Home', 2356948.9, 10.09, 240, 'Active', '2024-02-15'),
(14, 'Personal', 448761.61, 10.74, 180, 'Active', '2023-07-16'),
(13, 'Car', 519586.0, 11.26, 12, 'Closed', '2024-02-25'),
(14, 'Education', 375072.91, 12.23, 180, 'Defaulted', '2022-08-02'),
(18, 'Home', 2372193.98, 12.51, 60, 'Active', '2019-08-22'),
(17, 'Personal', 494551.6, 10.87, 240, 'Active', '2021-10-27'),
(24, 'Car', 1102818.27, 9.77, 120, 'Closed', '2021-03-24'),
(16, 'Education', 560055.81, 11.89, 240, 'Defaulted', '2023-05-25'),
(25, 'Home', 3324549.34, 11.07, 36, 'Active', '2021-02-23'),
(10, 'Personal', 155522.11, 9.18, 120, 'Active', '2018-03-05'),
(8, 'Car', 644731.76, 7.99, 24, 'Closed', '2018-07-14'),
(11, 'Education', 634088.91, 9.7, 24, 'Defaulted', '2024-07-13'),
(25, 'Home', 3544277.95, 11.52, 240, 'Active', '2024-10-13'),
(16, 'Personal', 52653.24, 9.29, 240, 'Active', '2021-07-18');


-- ============ LOAN_PAYMENTS (25) ============

INSERT INTO Loan_Payments (loan_id, payment_date, amount_paid, payment_mode) VALUES
(18, '2023-08-08', 18557.31, 'Cash'),
(16, '2022-07-11', 41125.8, 'Online'),
(13, '2023-08-05', 58901.15, 'Cheque'),
(18, '2022-07-19', 35170.34, 'Auto-Debit'),
(1, '2022-11-14', 10734.87, 'Cash'),
(15, '2023-01-09', 24608.92, 'Online'),
(7, '2025-06-11', 46390.09, 'Cheque'),
(13, '2024-07-09', 50589.92, 'Auto-Debit'),
(16, '2022-12-18', 5968.88, 'Cash'),
(12, '2023-11-03', 47530.28, 'Online'),
(21, '2022-01-08', 14363.56, 'Cheque'),
(1, '2023-04-05', 29992.98, 'Auto-Debit'),
(4, '2023-08-23', 17605.89, 'Cash'),
(12, '2023-10-20', 57932.88, 'Online'),
(4, '2023-05-04', 35985.03, 'Cheque'),
(10, '2025-07-23', 14304.8, 'Auto-Debit'),
(19, '2023-02-23', 47031.41, 'Cash'),
(22, '2022-10-26', 5340.94, 'Online'),
(18, '2025-11-12', 6930.53, 'Cheque'),
(21, '2024-01-28', 26943.35, 'Auto-Debit'),
(16, '2022-07-12', 39228.35, 'Cash'),
(15, '2023-07-06', 44826.33, 'Online'),
(21, '2024-10-26', 55418.21, 'Cheque'),
(16, '2025-07-27', 44668.49, 'Auto-Debit'),
(9, '2024-04-27', 56273.45, 'Cash');


-- ============ CARDS (25) ============

INSERT INTO Cards (account_id, card_type, card_number, expiry_date, card_status) VALUES
(1, 'Debit', '4473799650752735', '2028-06-01', 'Active'),
(2, 'Credit', '4494808313678377', '2029-01-01', 'Active'),
(3, 'Debit', '4143634957885685', '2028-12-01', 'Active'),
(4, 'Credit', '4744431351823374', '2030-09-01', 'Blocked'),
(5, 'Debit', '4941343524082400', '2030-05-01', 'Expired'),
(6, 'Credit', '4271094777520471', '2026-07-01', 'Active'),
(7, 'Debit', '4719022941318699', '2030-04-01', 'Active'),
(8, 'Credit', '4867749649909133', '2028-11-01', 'Active'),
(9, 'Debit', '4123281206797403', '2028-12-01', 'Blocked'),
(10, 'Credit', '4471349361832421', '2026-03-01', 'Expired'),
(11, 'Debit', '4499471746488771', '2030-01-01', 'Active'),
(12, 'Credit', '4659401399049027', '2030-11-01', 'Active'),
(13, 'Debit', '4742967175655125', '2029-12-01', 'Active'),
(14, 'Credit', '4746807154516808', '2029-07-01', 'Blocked'),
(15, 'Debit', '4038597703482477', '2026-01-01', 'Expired'),
(16, 'Credit', '4932480861317127', '2028-09-01', 'Active'),
(17, 'Debit', '4467737826398214', '2029-06-01', 'Active'),
(18, 'Credit', '4840449972787558', '2030-07-01', 'Active'),
(19, 'Debit', '4753396360576627', '2026-03-01', 'Blocked'),
(20, 'Credit', '4895171870262174', '2028-10-01', 'Expired'),
(21, 'Debit', '4615865780913431', '2029-02-01', 'Active'),
(22, 'Credit', '4172400504556238', '2029-10-01', 'Active'),
(23, 'Debit', '4222196937923747', '2028-11-01', 'Active'),
(24, 'Credit', '4074821759464743', '2029-08-01', 'Blocked'),
(25, 'Debit', '4136959440640909', '2029-05-01', 'Expired');


-- ============ BENEFICIARIES (22) ============

INSERT INTO Beneficiaries (customer_id, beneficiary_name, beneficiary_account, bank_name, ifsc_code) VALUES
(25, 'Aditi Verma', '395339421047', 'SBI', 'SBI0100000'),
(2, 'Rahul Deshmukh', '952145623285', 'HDFC Bank', 'HDFC0100001'),
(17, 'Priya Kulkarni', '842474517123', 'ICICI Bank', 'ICIC0100002'),
(22, 'Amit Gupta', '685160481754', 'Axis Bank', 'AXIS0100003'),
(19, 'Sneha Reddy', '651370985931', 'Kotak Mahindra', 'KOTA0100004'),
(21, 'Arjun Iyer', '746120047113', 'Punjab National Bank', 'PUNJ0100005'),
(18, 'Pooja Kapoor', '267586926179', 'Bank of Baroda', 'BANK0100006'),
(14, 'Siddharth Chavan', '405377351585', 'SBI', 'SBI0100007'),
(2, 'Kavya Bhat', '643171390053', 'HDFC Bank', 'HDFC0100008'),
(5, 'Manish Agarwal', '931839335290', 'ICICI Bank', 'ICIC0100009'),
(9, 'Ritu Menon', '228421020539', 'Axis Bank', 'AXIS0100010'),
(11, 'Suresh Malhotra', '024026811775', 'Kotak Mahindra', 'KOTA0100011'),
(17, 'Divya Pillai', '917839084700', 'Punjab National Bank', 'PUNJ0100012'),
(16, 'Nikhil Patil', '661771159212', 'Bank of Baroda', 'BANK0100013'),
(9, 'Meera Singh', '998569847896', 'SBI', 'SBI0100014'),
(4, 'Rajesh Rao', '183673657661', 'HDFC Bank', 'HDFC0100015'),
(11, 'Shalini Joshi', '654527111161', 'ICICI Bank', 'ICIC0100016'),
(24, 'Varun Mehta', '528098851656', 'Axis Bank', 'AXIS0100017'),
(24, 'Isha Nair', '049451983273', 'Kotak Mahindra', 'KOTA0100018'),
(4, 'Tarun Sharma', '585149368998', 'Punjab National Bank', 'PUNJ0100019'),
(1, 'Rohan Verma', '940244550229', 'Bank of Baroda', 'BANK0100020'),
(22, 'Ananya Deshmukh', '612018366752', 'SBI', 'SBI0100021');


-- ============ AUDIT_LOG (20) ============

INSERT INTO Audit_Log (account_id, action, old_balance, new_balance) VALUES
(12, 'Balance Update', 156507.05, 149482.37),
(19, 'Balance Update', 298515.66, 313849.35),
(5, 'Balance Update', 79547.54, 84261.07),
(22, 'Balance Update', 41709.18, 39433.7),
(14, 'Balance Update', 243345.19, 241026.96),
(9, 'Balance Update', 108568.91, 109062.76),
(12, 'Balance Update', 215526.9, 206856.76),
(22, 'Balance Update', 296973.99, 298051.35),
(10, 'Balance Update', 23663.26, 19473.8),
(20, 'Balance Update', 28336.2, 16513.12),
(7, 'Balance Update', 383907.41, 394473.85),
(10, 'Balance Update', 164733.06, 145042.26),
(24, 'Balance Update', 215896.85, 201064.28),
(18, 'Balance Update', 352131.96, 352142.45),
(22, 'Balance Update', 403293.89, 386176.91),
(24, 'Balance Update', 22108.83, 2858.49),
(3, 'Balance Update', 431192.9, 434223.27),
(19, 'Balance Update', 202807.02, 208412.69),
(10, 'Balance Update', 58471.51, 39305.77),
(11, 'Balance Update', 86764.72, 104669.29);


-- Verify row counts
SELECT 'Branches' AS table_name, COUNT(*) AS total_rows FROM Branches
UNION ALL SELECT 'Employees', COUNT(*) FROM Employees
UNION ALL SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL SELECT 'Accounts', COUNT(*) FROM Accounts
UNION ALL SELECT 'Transactions', COUNT(*) FROM Transactions
UNION ALL SELECT 'Loans', COUNT(*) FROM Loans
UNION ALL SELECT 'Loan_Payments', COUNT(*) FROM Loan_Payments
UNION ALL SELECT 'Cards', COUNT(*) FROM Cards
UNION ALL SELECT 'Beneficiaries', COUNT(*) FROM Beneficiaries
UNION ALL SELECT 'Audit_Log', COUNT(*) FROM Audit_Log;
