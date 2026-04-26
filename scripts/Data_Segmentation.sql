USE DataWarehouse;
GO

WITH product_segment AS (
SELECT 
	product_key,
	product_name,
	product_cost,
	CASE
		WHEN product_cost<100 THEN 'Below 100'
		WHEN product_cost BETWEEN 100 AND 500 THEN '100-500'
		WHEN product_cost BETWEEN 500 AND 1000 THEN '500-1000'
		ELSE 'Above 1000'
	END cost_range
FROM gold.dim_products
) 
SELECT 
	cost_range,
	COUNT(product_key) number_of_products
FROM product_segment
GROUP BY cost_range;

WITH customer_spending AS (
SELECT 
	c.customer_key,
	SUM(s.sales) total_sales,
	MIN(s.order_date) as first_order,
	MAX(s.order_date) as last_order,
	DATEDIFF(month, MIN(s.order_date), MAX(s.order_date)) as life_span
FROM gold.fact_sales s
LEFT JOIN gold.dim_customer c
	ON s.customer_key = c.customer_key
GROUP BY c.customer_key
)
SELECT 
	customer_class,
	COUNT(customer_key) as number_of_customers
FROM (
	SELECT 
		customer_key,
		CONCAT( '$', total_sales) as total_spendings,
		life_span,
		CASE 
			WHEN life_span >= 12 AND total_sales > 5000 THEN 'VIP'
			WHEN life_span >= 12 AND total_sales <= 5000 THEN 'Regular'
			ELSE 'New'
		END customer_class
	FROM customer_spending
)t
GROUP BY customer_class
ORDER BY number_of_customers
