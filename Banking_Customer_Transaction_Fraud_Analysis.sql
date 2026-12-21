create database banking;
use banking;
select * from banking_customer_transaction_fraud_analysis;
alter table banking_customer_transaction_fraud_analysis rename column ï»¿Transaction_ID to Transaction_ID;
-- identify customers performing unusually high-value transactions.
select Customer_ID, Transaction_ID,Transaction_Amount,Transaction_Date from banking_customer_transaction_fraud_analysis
where Transaction_Amount > 100000
order by Transaction_Amount desc;
-- Find customers making multiple transactions within a short period
select Customer_ID, Transaction_Date, count(*) as Transaction_Count from banking_customer_transaction_fraud_analysis
group by Customer_ID,Transaction_Date 
having count(*) > 1
order by Transaction_Count desc;
-- Identify inactive bank accounts
select Customer_ID, Customer_Name, Account_Number, max(Transaction_Date) as Last_Transaction_Date 
from banking_customer_transaction_fraud_analysis
group by Customer_ID, Customer_Name, Account_Number
having max(Transaction_Date) < date_sub(curdate(), interval 6 month)
order by Last_Transaction_Date;
-- Analyze monthly debit and credit transaction trends
alter table banking_customer_transaction_fraud_analysis modify column Transaction_Date date;
select * from banking_customer_transaction_fraud_analysis limit 5;
select 
date_format(Transaction_Date, '%y-%m') as month,
sum(case when Transaction_Type = "Debit" then Transaction_Amount else 0 end) as Total_Debit,
sum(case when Transaction_Type = "Credit" then Transaction_Amount else 0 end) as Total_Credit
from banking_customer_transaction_fraud_analysis
group by date_format(Transaction_Date, '%y-%m')
order by month;
-- Identify the top 10 customers based on transaction volume
select  Customer_ID, sum(Transaction_Amount) as Total_Volume,
count(*) as Total_Transactions from banking_customer_transaction_fraud_analysis
group by Customer_ID
order by Total_Volume
limit 10;
-- Find customers whose transaction amounts exceed their historical average
select Customer_ID, Customer_Name, Transaction_ID,Transaction_Amount, Avg_Amount
from ( select 
Customer_ID,
Customer_Name,
Transaction_ID,
Transaction_Amount,
Avg(Transaction_Amount) over (partition by Customer_ID) as Avg_Amount
from banking_customer_transaction_fraud_analysis) as T
where Transaction_Amount > 3 * Avg_Amount
order by Transaction_Amount desc;
-- Analyst branch-wise transaction performance
select Branch, count(*) as Total_Transactions, sum(Transaction_Amount) as Total_Amount
from banking_customer_transaction_fraud_analysis
group by Branch
order by Total_Amount desc;