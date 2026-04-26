USE DataWarehouse;
GO
SELECT * FROM gold.fact_sales

SELECT 
	order_date,
	SUM(sales) total_sales_of_each_day
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY order_date
ORDER BY order_date

SELECT 
	YEAR(order_date) year,
	SUM(sales) total_sales_of_each_year,
	COUNT(DISTINCT customer_key) as total_customers,
	SUM(quantity) total_quantity_sold
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date)
ORDER BY YEAR(order_date)

SELECT 
	MONTH(order_date) month,
	SUM(sales) total_sales_of_each_month,
	COUNT(DISTINCT customer_key) as total_customers,
	SUM(quantity) total_quantity_sold
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY MONTH(order_date)
ORDER BY MONTH(order_date)

SELECT 
	DATETRUNC(MONTH, order_date) as Order_date,
	SUM(sales) total_sales_of_each_month,
	COUNT(DISTINCT customer_key) as total_customers,
	SUM(quantity) total_quantity_sold
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH, order_date)
ORDER BY  DATETRUNC(MONTH, order_date)

SELECT 
	FORMAT(order_date, 'yyyy-MMM') as Order_date,
	SUM(sales) total_sales_of_each_month,
	COUNT(DISTINCT customer_key) as total_customers,
	SUM(quantity) total_quantity_sold
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY FORMAT(order_date, 'yyyy-MMM')
ORDER BY  FORMAT(order_date, 'yyyy-MMM')