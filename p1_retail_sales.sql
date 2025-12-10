---- TASK1 CREATE DATABASE p1_retail_db;
--- 1. Database Setup
---- Database Creation: The project starts by creating a database named p1_retail_db.
-- Table Creation: A table named retail_sales is created to store the sales data.
 -- The table structure includes columns for transaction ID, sale date, sale time, customer ID, gender, age, product category, quantity sold, price per unit, cost of goods sold (COGS), and total sale amount.


-- Made by sql itself

-- Task2
--- 2. Data Exploration & Cleaning
---  Record Count: Determine the total number of records in the dataset.
-- Customer Count: Find out how many unique customers are in the dataset.
--- Category Count: Identify all unique product categories in the dataset.
---  Null Value Check: Check for any null values in the dataset and delete records with missing data



alter table retail_sales
add column order_ int auto_increment  primary key;


alter table retail_sales
modify column order_ int auto_increment first;

alter table retail_sales
change column `order` `row_number`  int auto_increment;

select count(*) into @column_count
from information_schema.columns
where table_name ='retail_sales';

select count(*) into @row__count
from retail_sales ;

 select (@column_count-1)*@row__count as total_dataset;

select distinct customer_id
from retail_sales
order by customer_id;
 
select count( distinct customer_id) from retail_sales;


select DISTINCT category from retail_sales;

select * from retail_sales
where transactions_id is null or 
sale_date  is null or 
sale_time is null or  
customer_id  is null or 
gender  is null or 
age  is null or 
category  is null or 
quantiy  is null or 
price_per_unit  is null or 
cogs  is null or 
total_sale is null ;

delete from retail_sales
where transactions_id is null or 
sale_date  is null or 
sale_time is null or  
customer_id  is null or 
gender  is null or 
age  is null or 
category  is null or 
quantiy  is null or 
price_per_unit  is null or 
cogs  is null or 
total_sale is null;

set sql_safe_updates = 0;


 select * from retail_sales
 where customer_id = '64' and
 category = 'beauty';
 
 select * from retail_sales
where sale_date = '05/11/2022'; -- not working

UPDATE retail_sales 
set sale_date = str_to_date();

create table draft(
sale_date text);


insert into draft(sale_date)
select sale_date from retail_sales;
 select * from draft;
 set sql_safe_updates = 0;
 update draft 
 set sale_date = str_to_date(sale_date, '%Y-%m-%d');
 
 select sale_date,
str_to_date(sale_date, '%Y-%m-%d')
from draft;
 
alter table draft 
add column data_trans DATE;
 --- don't need that'
 
 insert into data_trans.draft
 select sale_date,
 str_to_date(sale_date,'%Y-%m-%d')
 from draft;       --- this too
  
alter table   draft
drop column data_trans;

update  retail_sales
set sale_date=case when
sale_date like '%/%' then str_to_date(sale_date,'%m/%d/Y')
when sale_date like '%-%' then str_to_date(sale_date,'%Y-%m-d')
else null
end;
  
  
  select sale_date,
  str_to_date(sale_date,'%m/%d/%Y') test1
  from retail_sales
  where sale_date like '%/%'
  limit 20;
select sale_date,
  str_to_date(sale_date, '%Y-%m-%d')
  from retail_sales
  where sale_date like '%-%'
  limit 20;
  
  select sale_date,
str_to_date(sale_date, '%Y-%m-%d')
from retail_sales;
  
  select sale_date,
  str_to_date(sale_date, '%m/%d/%Y')
  from retail_sales;
  set sql_safe_updates = 0;
  update retail_sales
  set sale_date = str_to_date(sale_date, '%m/%d/%Y');
  
  select * from retail_sales;
  
   alter table retail_sales
   modify column sale_date date;
   
   select * 
   from retail_sales
   where sale_date = '2022-11-05';
   
   select * from retail_sales
   where category = 'Clothing' and
   quantiy >= 4 and date_format(sale_date, '%Y-%m') = '2022-11';
   
   select * from retail_sales
   where month(sale_date) = 11
   and year(sale_date) = 2022;
    
   select  category, sum(total_sale)
   from retail_sales
   group by category;
   
   SELECT 
    category,
    SUM(total_sale) as net_sale,
    COUNT(*) as total_orders
FROM retail_sales
GROUP BY 1;

    select  category, sum(total_sale)
   from retail_sales
   group by 1;

-- Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.:

select round(avg(age))
from retail_sales
where category = 'Beauty';
   
-- Write a SQL query to find all transactions where the total_sale is greater than 1000.:

select  * from retail_sales
where total_sale  > 1000; 

 select transactions_id, gender, (select count(transactions_id)
 from retail_sales
 where gender =  'Male')
 from retail_sales
 where gender = 'Male'
 order by transactions_id
 ;
  
  
  
  select count(transactions_id)
 from retail_sales
 where gender =  'Male';
 
 
 -- 7. Write a SQL query to calculate the average sale for each month. Find out best selling month in each year:
 select date_format(sale_date, '%M %Y') sale_month, count(*) total
 from retail_sales
 group by sale_month
 order by sale_month;
 
 
select date_format(sale_date, '%M %Y') as sale_month, count(*) total, avg(total_sale)
 from retail_sales
 group by sale_date
 order by sale_date;
 
select date_format(sale_date, '%M , %Y') from retail_sales
order by sale_date;

alter table retail_sales
add column sale_month date;

update draft 
set sale_date =(select date_format(sale_date, '%M , %Y') from retail_sales
order by sale_date);
set sql_safe_updates = 0;





update retail_sales
set sale_date = date_format( sale_date, '%M , %Y' );

select date_format( sale_date, '%M , %Y' ) from retail_sales;


alter table retail_sales add column formatted VARCHAR(50);
update retail_sales
set formatted = date_format( sale_date, '%M , %Y' );

select DISTINCT formatted from retail_sales
order by sale_date;

ALTER TABLE retail_sales ADD COLUMN sale_date_copy DATE;

UPDATE retail_sales
SET sale_date_copy = sale_date;

UPDATE retail_sales
SET sale_date = DATE_FORMAT(sale_date, '%Y , %M');


-- 7th failed and 8 Write a SQL query to find the top 5 customers based on the highest total sales **:;


select  customer_id ,
 total_sale ,
 rank() over(order by total_sale desc) from retail_sales
order by total_sale desc
limit 5;
-- Write a SQL query to find the number of unique customers who purchased items from each category.:

select customer_id
from retail_sales
group by customer_id
having(count(distinct category)) = 3;

SELECT 
    category,    
    COUNT(DISTINCT customer_id) as cnt_unique_cs
FROM retail_sales
GROUP BY category; -- this is false , from the answers


-- Write a SQL query to create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17):

alter table retail_sales
add COLUMN fixed_sales_time time;
set sql_safe_updates = 0;

update retail_sales
set fixed_sales_time = str_to_date(sale_time, '%H:%i:%s');
alter table retail_sales
add COLUMN fixed_sales_time_text varchar(50);

update retail_sales
set fixed_sales_time_text = case 
when time(fixed_sales_time) between '07:00:00' and '12:00:00' then  'morning_shift'
when time(fixed_sales_time) between '12:00:00' and '17:00:00' then  'afternoon_shift'
when time(fixed_sales_time) between '17:00:00' and '22:00:00' then  'evening_shift'
else 'night_shift'
end;

SELECT fixed_sales_time_text, sum(quantiy)
from retail_sales
group by fixed_sales_time_text;

WITH hourly_sale AS (
    SELECT *,
        CASE
            WHEN TIME(sale_time) BETWEEN '00:00:00' AND '11:59:59' THEN 'Morning'
            WHEN TIME(sale_time) BETWEEN '12:00:00' AND '17:59:59' THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
    WHERE sale_time IS NOT NULL
)
SELECT 
    shift,
    SUM(quantiy) AS total_quantity
FROM hourly_sale
GROUP BY shift;
;
SELECT  sum(quantiy)
from retail_sales


-- ----------------------------------------------------------------------------------------------------------------------------------------------------------
