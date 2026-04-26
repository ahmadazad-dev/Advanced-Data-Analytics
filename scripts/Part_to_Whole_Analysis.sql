USE DataWarehouse;
GO

WITH category_sales AS (
SELECT 
	p.category,
	SUM(sales) as total_sales
FROM gold.fact_sales s
LEFT JOIN gold.dim_products p
	on s.product_key = p.product_key
GROUP BY p.category
)
SELECT 
	category,
	total_sales,
	SUM(total_sales) OVER() overall_sales,
	CONCAT(ROUND((CAST(total_sales AS FLOAT) / SUM(total_sales) OVER())*100, 4), '%') percentage_of_total
FROM category_sales