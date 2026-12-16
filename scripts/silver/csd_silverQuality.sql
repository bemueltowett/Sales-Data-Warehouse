SELECT TOP(100) * FROM silver.crm_sales_details;

-- Check for duplicates
SELECT CONCAT(sls_ord_num, sls_prd_key) AS primary_key
	,COUNT(*) AS key_count
FROM silver.crm_sales_details
GROUP BY CONCAT(sls_ord_num, sls_prd_key)
HAVING COUNT(*) > 1;

-- Check for unwanted spaces
SELECT sls_prd_key
FROM silver.crm_sales_details
WHERE sls_prd_key != TRIM(sls_prd_key);

-- Check for NEGATIVE or NULL values
SELECT sls_sales, sls_quantity, sls_price
FROM silver.crm_sales_details
WHERE sls_sales <= 0 OR sls_sales IS NULL OR sls_sales != sls_quantity * sls_price;

SELECT sls_price, sls_quantity, sls_sales
FROM silver.crm_sales_details
WHERE sls_price <= 0 OR sls_price IS NULL OR sls_price != sls_sales / sls_quantity;

-- Check date correctness
-- Check invalid Order Dates
SELECT sls_order_dt, sls_ship_dt, sls_due_dt
FROM silver.crm_sales_details
WHERE sls_order_dt IS NULL;

SELECT * FROM silver.crm_sales_details
WHERE sls_order_dt > sls_due_dt OR sls_order_dt > sls_ship_dt

SELECT DISTINCT YEAR(CAST(sls_order_dt AS DATETIME)) AS Year_dt
FROM silver.crm_sales_details

SELECT * FROM silver.crm_sales_details
WHERE YEAR(CAST(sls_order_dt AS DATETIME)) = 1900

-- Standardize data and ensure data quality
SELECT * FROM silver.crm_sales_details
WHERE sls_prd_key NOT IN (SELECT prd_key FROM silver.crm_prd_info);

SELECT * FROM silver.crm_sales_details
WHERE sls_cust_id NOT IN (SELECT cst_id FROM silver.crm_cust_info);
