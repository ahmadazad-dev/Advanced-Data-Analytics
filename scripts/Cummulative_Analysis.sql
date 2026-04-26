USE DataWarehouse;
GO

SELECT 
	order_date,
	total_sales,
	SUM(total_sales) OVER(ORDER BY order_date) running_total
FROM (
	SELECT 
		DATETRUNC(MONTH,order_date) order_date,
		SUM(sales) total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(MONTH,order_date)
)t

SELECT 
	order_date,
	total_sales,
	SUM(total_sales) OVER(ORDER BY order_date) running_total
FROM (
	SELECT 
		DATETRUNC(YEAR,order_date) order_date,
		SUM(sales) total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(YEAR,order_date)
)t

SELECT 
	order_date,
	total_sales,
	SUM(total_sales) OVER(ORDER BY order_date) running_total_sales,
	AVG(average_price) OVER(ORDER BY order_date) moving_average_price
FROM (
	SELECT 
		DATETRUNC(MONTH,order_date) order_date,
		SUM(sales) total_sales,
		AVG(price) average_price
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(MONTH,order_date)
)t