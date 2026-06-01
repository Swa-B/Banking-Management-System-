CREATE DATABASE banking_project;
USE banking_project;

-- =========================================
-- CREATE TABLES
-- =========================================

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    dob DATE,
    phone VARCHAR(15),
    email VARCHAR(100),
    city VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE branches (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_name VARCHAR(100),
    city VARCHAR(50),
    IFSC_code VARCHAR(20) UNIQUE
);

CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    branch_id INT,
    account_type VARCHAR(20),
    balance DECIMAL(12,2),
    opened_date DATE,

    FOREIGN KEY(customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY(branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT,
    transaction_type VARCHAR(20),
    amount DECIMAL(10,2),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(account_id) REFERENCES accounts(account_id)
);

CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    loan_type VARCHAR(50),
    loan_amount DECIMAL(12,2),
    interest_rate DECIMAL(5,2),
    loan_status VARCHAR(20),

    FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
);

-- =========================================
-- INSERT DATA
-- =========================================

INSERT INTO branches(branch_name,city,IFSC_code)
VALUES
('T Nagar Branch','Chennai','SBIN0001'),
('RS Puram Branch','Coimbatore','SBIN0002'),
('MG Road Branch','Bangalore','SBIN0003'),
('Banjara Hills Branch','Hyderabad','SBIN0004'),
('Andheri Branch','Mumbai','SBIN0005');

INSERT INTO customers(first_name,last_name,gender,dob,phone,email,city)
VALUES
('Arun','Kumar','Male','1998-02-15','9876543210','arun@gmail.com','Chennai'),
('Priya','Sharma','Female','1995-08-20','9123456780','priya@gmail.com','Coimbatore');

INSERT INTO accounts(customer_id,branch_id,account_type,balance,opened_date)
VALUES
(1,1,'Savings',50000,'2024-01-10'),
(2,2,'Current',75000,'2024-03-15');

INSERT INTO transactions(account_id,transaction_type,amount)
VALUES
(1,'Deposit',10000),
(1,'Withdrawal',2000),
(2,'Deposit',15000);

INSERT INTO loans(customer_id,loan_type,loan_amount,interest_rate,loan_status)
VALUES
(1,'Home Loan',500000,8.5,'Approved'),
(2,'Car Loan',300000,9.2,'Pending');

-- =========================================
-- SQL ANALYSIS QUERIES
-- =========================================

-- 1. Show Customer Names
SELECT 
CONCAT(first_name,' ',last_name) AS customer_name
FROM customers;

-- 2. Show Customer Names and Cities
SELECT 
CONCAT(first_name,' ',last_name) AS customer_name,
city
FROM customers;

-- 3. Find Customers from Chennai
SELECT 
CONCAT(first_name,' ',last_name) AS customer_name,
city
FROM customers
WHERE city='Chennai';

-- 4. Show Savings Accounts
SELECT *
FROM accounts
WHERE account_type='Savings';

-- 5. Accounts with Balance Greater than 1 Lakh
SELECT
account_id,
customer_id,
account_type,
balance
FROM accounts
WHERE balance > 100000;

-- 6. Approved Loans
SELECT
loan_id,
customer_id,
loan_type,
loan_amount,
loan_status
FROM loans
WHERE loan_status='Approved';

-- 7. Transactions Above 50000
SELECT
transaction_id,
account_id,
amount
FROM transactions
WHERE amount > 50000;

-- 8. Distinct Cities
SELECT DISTINCT city
FROM customers;

-- 9. Customers Created After 2024
SELECT
customer_id,
CONCAT(first_name,' ',last_name) AS customer_name,
YEAR(created_at) AS created_year
FROM customers
WHERE YEAR(created_at) > 2024;

-- 10. Current Accounts
SELECT *
FROM accounts
WHERE account_type='Current';

-- 11. Total Number of Customers
SELECT 
COUNT(customer_id) AS total_customers
FROM customers;

-- 12. Total Bank Balance
SELECT
SUM(balance) AS total_balance
FROM accounts;

-- 13. Average Account Balance
SELECT
ROUND(AVG(balance),2) AS average_balance
FROM accounts;

-- 14. Minimum Transaction Amount
SELECT
MIN(amount) AS minimum_transaction
FROM transactions;

-- 15. Maximum Loan Amount
SELECT
MAX(loan_amount) AS maximum_loan
FROM loans;

-- 16. Count Customers City-Wise
SELECT
city,
COUNT(customer_id) AS customers
FROM customers
GROUP BY city;

-- 17. Total Deposits
SELECT
SUM(amount) AS total_deposit
FROM transactions
WHERE transaction_type='Deposit';

-- 18. Total Withdrawals
SELECT
SUM(amount) AS total_withdrawal
FROM transactions
WHERE transaction_type='Withdrawal';

-- 19. Total Approved Loan Amount
SELECT
SUM(loan_amount) AS approved_loan_amount
FROM loans
WHERE loan_status='Approved';

-- 20. Branch-Wise Account Count
SELECT
b.branch_name,
COUNT(a.account_id) AS account_count
FROM accounts a
JOIN branches b
ON a.branch_id=b.branch_id
GROUP BY b.branch_name
ORDER BY account_count DESC;

-- 21. Total Balance Per Customer
SELECT
c.customer_id,
CONCAT(c.first_name,' ',c.last_name) AS customer_name,
SUM(a.balance) AS total_balance
FROM customers c
JOIN accounts a
ON c.customer_id=a.customer_id
GROUP BY c.customer_id, customer_name
ORDER BY total_balance DESC;

-- 22. Total Transactions Per Account
SELECT
account_id,
SUM(amount) AS total_transactions
FROM transactions
GROUP BY account_id;

-- 23. City-Wise Customer Count
SELECT
city,
COUNT(customer_id) AS customers
FROM customers
GROUP BY city;

-- 24. Branch-Wise Total Deposits
SELECT
b.branch_id,
b.branch_name,
SUM(t.amount) AS total_deposit
FROM branches b
JOIN accounts a
ON b.branch_id=a.branch_id
JOIN transactions t
ON a.account_id=t.account_id
WHERE t.transaction_type='Deposit'
GROUP BY b.branch_id,b.branch_name
ORDER BY total_deposit DESC;

-- 25. Account Type-Wise Average Balance
SELECT 
account_type,
ROUND(AVG(balance),2) AS average_balance
FROM accounts
GROUP BY account_type;

-- 26. Customer-Wise Loan Amount
SELECT
c.customer_id,
CONCAT(c.first_name,' ',c.last_name) AS customer_name,
SUM(l.loan_amount) AS total_loan_amount
FROM customers c
JOIN loans l
ON c.customer_id=l.customer_id
GROUP BY c.customer_id, customer_name
ORDER BY total_loan_amount DESC;

-- =========================================
-- WINDOW FUNCTION
-- =========================================

SELECT
customer_id,
total_balance,
RANK() OVER(ORDER BY total_balance DESC) AS ranking
FROM (
    SELECT
    customer_id,
    SUM(balance) AS total_balance
    FROM accounts
    GROUP BY customer_id
) t;

-- =========================================
-- STORED PROCEDURE
-- =========================================

DELIMITER //

CREATE PROCEDURE deposit_money(
    IN p_account_id INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN

UPDATE accounts
SET balance = balance + p_amount
WHERE account_id = p_account_id;

INSERT INTO transactions(account_id,transaction_type,amount)
VALUES(p_account_id,'Deposit',p_amount);

END //

DELIMITER ;

-- =========================================
-- TRIGGER
-- =========================================

DELIMITER //

CREATE TRIGGER prevent_negative_balance
BEFORE UPDATE
ON accounts
FOR EACH ROW
BEGIN

IF NEW.balance < 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='Insufficient Balance';
END IF;

END //

DELIMITER ;
