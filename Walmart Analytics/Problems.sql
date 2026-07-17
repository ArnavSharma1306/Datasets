SELECT COUNT(*) FROM walmart

--DROP TABLE WALMART

SELECT DISTINCT payment_method FROM walmart

SELECT payment_method , COUNT(*)
FROM walmart
GROUP BY payment_method 

SELECT COUNT(DISTINCT branch)
FROM walmart

SELECT MAX(quantity)
FROM walmart

SELECT MIN(quantity)
FROM walmart

--Business Problems

--Q.1 Find different payment method and number of transactions, number of qty sold
SELECT payment_method , COUNT(*) AS no_of_payments , SUM(quantity) AS no_of_qty_solds
FROM walmart
GROUP BY payment_method 


-- Project Question #2
-- Identify the highest-rated category in each branch, displaying the branch, category
-- AVG RATING

SELECT * FROM
(SELECT branch , category , AVG(rating) AS average_rating ,
RANK() OVER (PARTITION BY branch ORDER BY AVG(rating) DESC) AS RANK
FROM walmart
GROUP BY branch , category
ORDER BY branch , average_rating DESC) 
WHERE rank = 1

 --Q.3 Identify the busiest day for each branch based on the number of transactions



SELECT * FROM
(SELECT branch , 
TO_CHAR(TO_DATE(date , 'DD/MM/YY') , 'Day') AS day_name ,
COUNT(invoice_id) as no_transactions , 
RANK() OVER (PARTITION BY branch ORDER BY COUNT(invoice_id) DESC) AS RANK
FROM walmart
GROUP BY  branch  , day_name 
ORDER BY branch , no_transactions)
WHERE rank = 1

-- Q. 4 
-- Calculate the total quantity of items sold per payment method. List payment_method and total_quantity.

SELECT payment_method , SUM(quantity) as no_qty_sold
FROM walmart
GROUP BY payment_method 


-- Q.5
-- Determine the average, minimum, and maximum rating of category for each city. 
-- List the city, average_rating, min_rating, and max_rating.

SELECT city , category ,
MIN(rating) AS min_rating,
MAX(rating) AS max_rating,
AVG(rating) AS avg_rating
FROM walmart
GROUP BY city , category


-- Q.6
-- Calculate the total profit for each category by considering total_profit as
-- (unit_price * quantity * profit_margin). 
-- List category and total_profit, ordered from highest to lowest profit.

SELECT category , 
SUM(unit_price * quantity) as total_revenue,
SUM(unit_price * quantity * profit_margin) AS total_profit
FROM walmart
GROUP BY category
ORDER BY total_profit DESC

-- Q.7
-- Determine the most common payment method for each Branch. 
-- Display Branch and the preferred_payment_method.

SELECT * FROM
(SELECT branch ,
payment_method,
COUNT(*) AS total_trans,
RANK() OVER (PARTITION BY branch ORDER BY COUNT(*) DESC) AS RANK
FROM walmart
GROUP BY branch , payment_method
)
WHERE RANK = 1


-- Q.8
-- Categorize sales into 3 group MORNING, AFTERNOON, EVENING 
-- Find out each of the shift and number of invoices


SELECT branch,
CASE 
	WHEN EXTRACT(HOUR FROM (time::time )) < 12 THEN 'Morning'
	WHEN EXTRACT(HOUR FROM (time::time )) BETWEEN 12 AND 17 THEN 'Afternoon'
	ELSE 'Evening'
END shift_time,
COUNT(*)
FROM walmart
GROUP BY branch , shift_time
ORDER BY branch , count(*) DESC


-- #9 Identify 5 branch with highest decrese ratio in 
-- revevenue compare to last year(current year 2023 and last year 2022)

-- rdr == last_rev-cr_rev/last_rev * 100

WITH revenue_2022 AS (
    SELECT branch, SUM(total) AS revenue 
    FROM walmart 
    WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2022 
    GROUP BY branch
), 

revenue_2023 AS (
    SELECT branch, SUM(total) AS revenue 
    FROM walmart 
    WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2023 
    GROUP BY branch
)

SELECT 
ls.branch,
ls.revenue AS last_year_revenue,
cs.revenue AS current_year_revenue,
ROUND((ls.revenue - cs.revenue)::NUMERIC/ ls.revenue::NUMERIC * 100 , 2) AS rdr
FROM revenue_2022 AS ls
JOIN
revenue_2023 AS cs
ON ls.branch = cs.branch
WHERE ls.revenue > cs.revenue
ORDER BY rdr DESC
LIMIT 5




















 