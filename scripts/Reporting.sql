USE DataWarehouse;
GO

CREATE OR ALTER VIEW gold.report_customers AS 
WITH base_query AS (
SELECT 
	s.order_number,
	s.product_key,
	s.sales,
	s.order_date,
	s.quantity,
	c.customer_key,
	c.customer_number,
	DATEDIFF(year, c.birth_date, CURRENT_DATE) as age,
	CONCAT(c.first_name, ' ', c.last_name) as name
FROM gold.fact_sales s
LEFT JOIN gold.dim_customer c
	ON s.customer_key = c.customer_key
WHERE s.order_date IS NOT NULL
),
customer_aggregation AS(
SELECT 
	customer_key,
	customer_number,
	age,
	name,
	COUNT(DISTINCT order_number) as total_orders,
	SUM(sales) AS total_sales,
	SUM(quantity) AS total_quantity,
	COUNT(DISTINCT product_key) AS total_products,
	MAX(order_date) AS last_order,
	DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan
FROM base_query
GROUP BY 
	customer_key,
	customer_number,
	age,
	name
)
SELECT 
	customer_key,
	customer_number,
	age,
	CASE 
		WHEN age < 20 THEN 'Under 20'
		WHEN age BETWEEN 20 AND 30 THEN '20-29'
		WHEN age BETWEEN 30 AND 40 THEN '30-39'
		WHEN age BETWEEN 40 AND 49 THEN '40-49'
		ELSE 'Above 50'
	END age_group,
	name,
	total_sales,
	total_quantity,
	total_products,
	total_orders,
	last_order,
	DATEDIFF(MONTH, last_order, GETDATE()) recency,
	CASE 
		WHEN lifespan >= 12 AND total_sales > 5000 THEN 'VIP'
		WHEN lifespan >= 12 AND total_sales <= 5000 THEN 'Regular'
		ELSE 'New'
	END customer_class,
	lifespan,
	-- computing averga order value
	CASE 
		WHEN total_orders = 0 THEN 0
		ELSE total_sales / total_orders 
	END average_order_value,
	-- computing average monthly spending
	CASE 
		WHEN lifespan = 0 THEN total_sales
		ELSE total_sales / lifespan 
	END average_monthly_spending
FROM customer_aggregation;


CREATE OR ALTER VIEW gold.report_products AS 
WITH base_query AS (
SELECT 
	s.order_number,
	s.customer_key,
	s.sales,
	s.order_date,
	s.quantity,
	p.product_key,
	p.product_name,
	p.product_number,
	p.category,
	p.sub_category,
	p.product_cost
FROM gold.fact_sales s
LEFT JOIN gold.dim_products p
	ON s.product_key = p.product_key
WHERE s.order_date IS NOT NULL
),
product_aggregation AS(
SELECT 
	product_key,
	product_name,
	product_number,
	category,
	sub_category,
	COUNT(DISTINCT order_number) as total_orders,
	SUM(sales) AS total_sales,
	SUM(quantity) AS total_quantity,
	COUNT(DISTINCT customer_key) AS total_customers,
	MAX(order_date) AS last_order,
	DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan,
	ROUND(AVG(CAST(sales AS FLOAT)/NULLIF(quantity, 0)),1) AS average_selling_price
FROM base_query
GROUP BY 
	product_key,
	product_name,
	product_number,
	category,
	sub_category
)
SELECT 
	product_key,
	product_name,
	product_number,
	category,
	sub_category,
	total_sales,
	total_quantity,
	total_customers,
	total_orders,
	last_order,
	DATEDIFF(MONTH, last_order, GETDATE()) recency,
	CASE 
		WHEN total_sales >= 50000  THEN 'HIGH PERFORMER'
		WHEN lifespan >= 10000 THEN 'MID PERFORMER'
		ELSE 'LOW PERFOMER'
	END product_segment ,
	lifespan,
	-- computing averga order value
	CASE 
		WHEN total_orders = 0 THEN 0
		ELSE total_sales / total_orders 
	END average_order_value,
	-- computing average monthly spending
	CASE 
		WHEN lifespan = 0 THEN total_sales
		ELSE total_sales / lifespan 
	END average_monthly_spending
FROM product_aggregation
