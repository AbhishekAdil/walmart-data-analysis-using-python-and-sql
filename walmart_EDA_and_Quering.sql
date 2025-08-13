SELECT COUNT(*) FROM walmart;

SELECT * FROM walmart;

-- Exploratory Data Analysis

-- 1. To see how many distinct payment types we have?

SELECT DISTINCT payment_method FROM walmart;

-- 2. How many tansactions are done each payment method?

SELECT payment_method, COUNT(*)
FROM walmart
GROUP BY payment_method;

-- 3. To know total number of stores

SELECT COUNT(DISTINCT branch) FROM walmart; 

-- 4. To see the maximum quantity

SELECT MAX(quantity) FROM walmart;

-- Business problem

-- 1. Find difference payment method and number of transactions, number of quantity sold.

SELECT payment_method,
	COUNT(*) AS no_transaction,
	SUM(quantity) AS no_qty_sold
FROM walmart
GROUP BY payment_method;

-- 2. Identify the highest-rated category in each branch, displaying the branch, category AVG RATING.

SELECT * FROM
(
SELECT 
	branch,
	category, 
	AVG(rating) AS avg_rating,
	RANK() OVER(PARTITION BY branch ORDER BY AVG(rating) DESC) AS rank
FROM walmart
GROUP BY branch, category
)
WHERE rank = 1;

-- 3. Identify the busiest day for each branch based on the number of transactions.

SELECT * FROM
(
SELECT 
	branch,
	TO_CHAR(TO_DATE(date, 'DD/MM/YY'), 'Day') AS day_name,
	COUNT(*) AS no_transaction,
	RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) AS rank
FROM walmart
GROUP BY 1, 2
)
WHERE rank = 1;

-- 4. Calculate the total quantity of items sold per payment method. 
-- List payment_method and total_quantity

SELECT 
	payment_method,
	SUM(quantity) AS no_qty_sold
FROM walmart
GROUP BY payment_method;


-- 5. Determine the average, minimum, maximum rating of category for each city.
-- List the city, average_rating, min_rating, max_rating.

SELECT 
	city,
	category,
	MIN(rating) AS min_rating,
	MAX(rating) AS max_rating,
	AVG(rating) AS avg_rating
FROM walmart
GROUP BY 1, 2;

-- 6. Calculate the total profit for each category by considering total profit as
-- (uniy_price * quantity * profit_margin).
-- List category and total_profit, ordered from highest to lowest.

SELECT 
	 category,
	 SUM(total) AS total_revenue,
	 SUM(total * profit_margin) AS profit
FROM walmart
GROUP BY category
ORDER BY profit DESC;

-- 7. Determine the most common payment method for each Branch. 
-- Display Branch and the prefered_payment_method.

WITH cte AS(
SELECT 
	branch,
	payment_method,
	COUNT(*) AS total_trans,
	RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) AS rank
FROM walmart
GROUP BY 1, 2 
)
SELECT * FROM cte WHERE rank = 1;

-- 8. Categorise sales into 3 group MORNING, AFTERNOON, EVENING. Find out each of the 
-- shift and number of invoives.

SELECT 
	branch,
	CASE 
		WHEN EXTRACT(HOUR FROM(time::time)) < 12 THEN 'Morning'
		WHEN EXTRACT(HOUR FROM(time::time)) BETWEEN 12 AND 17 THEN 'Afternoon'
		ELSE 'Evening'
	END day_time,
	COUNT(*)
FROM walmart
GROUP BY 1, 2
ORDER BY 1, 3 DESC;

-- 9. Identify 5 branch with highest decrease ratio in revenue compare to last year
-- (current year 2023 and last year 2022)

-- Revenue decrease ratio(rdr)
-- rdr == (last_yr_rev - current_yr_rev)/last_yr_rev * 100

-- Ectract year from date column
SELECT *,
	EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) AS formated_date
FROM walmart;

-- Extract branch wise revenue for thr year 2022 & 2023.

-- 2022 Sales

WITH revenue_2022 AS
(
SELECT 
	branch,
	SUM(total) AS revenue
FROM walmart
WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2022
GROUP BY 1
), 

-- 2023 Sales
revenue_2023 AS
(
SELECT 
	branch,
	SUM(total) AS revenue
FROM walmart
WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2023
GROUP BY 1
)

-- Now join and compare both 

SELECT 
	ls.branch,
	ls.revenue AS last_year_revenue,
	cs.revenue AS current_year_revenue,
	ROUND(
		(ls.revenue - cs.revenue) :: numeric/
		ls.revenue :: numeric * 100, 2
	) AS revenue_decrease_ratio
FROM revenue_2022 AS ls
JOIN revenue_2023 AS cs
ON ls.branch = cs.branch
WHERE
	ls. revenue > cs. revenue
ORDER BY 4 DESC
LIMIT 5;











