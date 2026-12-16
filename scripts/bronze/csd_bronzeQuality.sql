SELECT TOP(100) * FROM bronze.crm_sales_details;

-- Check for duplicates
SELECT sls_ord_num,
	COUNT(*)
FROM bronze.crm_sales_details
GROUP BY sls_ord_num
HAVING COUNT(*) > 1 OR sls_ord_num IS NULL;

SELECT * FROM bronze.crm_sales_details
WHERE sls_ord_num = 'SO55367';

-- Check for unwanted spaces
SELECT sls_prd_key
FROM bronze.crm_sales_details
WHERE sls_prd_key != TRIM(sls_prd_key);

-- Check for NEGATIVE or NULL values
SELECT sls_sales, sls_quantity, sls_price
FROM bronze.crm_sales_details
WHERE sls_sales <= 0 OR sls_sales IS NULL OR sls_sales != sls_quantity * sls_price;

SELECT sls_price, sls_quantity, sls_sales
FROM bronze.crm_sales_details
WHERE sls_price <= 0 OR sls_price IS NULL;

-- Check date correctness
-- Check invalid Order Dates
SELECT sls_order_dt, sls_ship_dt, sls_due_dt
FROM bronze.crm_sales_details
WHERE sls_order_dt IS NULL;

SELECT * FROM bronze.crm_sales_details
WHERE sls_order_dt > sls_due_dt OR sls_order_dt > sls_ship_dt

SELECT MAX(sls_ship_dt) AS max_dt
FROM bronze.crm_sales_details

SELECT MIN(sls_ship_dt) AS max_dt
FROM bronze.crm_sales_details

SELECT DISTINCT YEAR(CAST(sls_order_dt AS DATETIME)) AS Year_dt
FROM bronze.crm_sales_details

SELECT sls_ship_dt, YEAR(CAST(sls_ship_dt AS DATETIME)) AS Year_dt
FROM bronze.crm_sales_details
WHERE YEAR(CAST(sls_order_dt AS DATETIME)) < 2011;

SELECT * FROM bronze.crm_sales_details
WHERE YEAR(CAST(sls_order_dt AS DATETIME)) = 1900

-- Standardize data and ensure data quality
SELECT * FROM bronze.crm_sales_details
WHERE sls_prd_key NOT IN (SELECT prd_key FROM silver.crm_prd_info);

SELECT * FROM bronze.crm_sales_details
WHERE sls_cust_id NOT IN (SELECT cst_id FROM silver.crm_cust_info);
