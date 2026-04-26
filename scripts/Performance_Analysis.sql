USE DataWarehouse;
GO

WITH yearly_product_sales AS (
	SELECT
		YEAR(s.order_date) as order_date,
		p.product_name,
		SUM(sales) as current_sales
	FROM gold.fact_sales s
	LEFT JOIN gold.dim_products p
		ON s.product_key = p.product_key
	WHERE order_date IS NOT NULL
	GROUP BY YEAR(s.order_date), p.product_name
)
SELECT 
	order_date,
	product_name,
	current_sales,
	AVG(current_sales) OVER(PARTITION BY product_name) as average_sales,
	current_sales - AVG(current_sales) OVER(PARTITION BY product_name) difference_average,
	CASE 
		WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above Average'
		WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Average'
		ELSE 'Average'
	END average_change,
	LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_date) previous_year_sales,
	current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_date) difference_previous_year,
	CASE 
		WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_date) > 0 THEN 'Increase'
		WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_date) < 0 THEN 'Decrease'
		ELSE 'No Change'
	END previous_year_change
FROM yearly_product_sales
ORDER BY product_name, order_date