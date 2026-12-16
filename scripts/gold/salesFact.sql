CREATE VIEW gold.fact_sales AS 
SELECT csd.sls_ord_num AS order_number
	,dp.product_key
	,dc.customer_key
	,csd.sls_sales AS sales
	,csd.sls_quantity AS quantity
	,csd.sls_price AS price
	,csd.sls_order_dt AS order_date
	,csd.sls_ship_dt AS ship_date
	,csd.sls_due_dt AS due_date
FROM silver.crm_sales_details csd
LEFT JOIN gold.dim_products dp
	   ON csd.sls_prd_key = dp.product_number
LEFT JOIN gold.dim_customers dc
	   ON csd.sls_cust_id = dc.customer_id

SELECT * FROM gold.fact_sales