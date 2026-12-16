SELECT TOP (1000) prd_id
      ,prd_key
      ,prd_nm
      ,prd_cost
      ,prd_line
      ,prd_start_dt
      ,prd_end_dt
  FROM bronze.crm_prd_info

-- Check for duplicates
-- Expectation: No Results
SELECT
    prd_id,
    COUNT(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- Check for unwanted spaces
-- Expectation: No Results
SELECT prd_nm 
FROM bronze.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- Check for NEGATIVE or NULL numbers
SELECT prd_cost
FROM bronze.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- Check for Invalid Date Orders
SELECT * FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- Data Standardization & Quality
-- Possible: 'M', 'R', 'S' 'T', 'NULL'
-- Expectation: 
SELECT DISTINCT prd_line
FROM bronze.crm_prd_info;

-- Expectation: Table with matching prod_key and sls_prd_key
SELECT prd_id
      ,prd_key
      ,REPLACE(SUBSTRING(prd_key, 1, 5),'-','_') AS cat_key
      ,SUBSTRING(prd_key, 7, LEN(prd_key)) AS prod_key
      ,prd_nm
      ,prd_cost
      ,prd_line
      ,prd_start_dt
      ,prd_end_dt
FROM bronze.crm_prd_info
WHERE SUBSTRING(prd_key, 7, LEN(prd_key)) IN(
SELECT sls_prd_key FROM bronze.crm_sales_details)

-- Expecation: Table with matching cat_key and ID
SELECT prd_id
      ,prd_key
      ,REPLACE(SUBSTRING(prd_key, 1, 5),'-','_') AS cat_key
      ,SUBSTRING(prd_key, 7, LEN(prd_key)) AS prod_key
      ,prd_nm
      ,prd_cost
      ,prd_line
      ,prd_start_dt
      ,prd_end_dt
FROM bronze.crm_prd_info
WHERE REPLACE(SUBSTRING(prd_key, 1, 5),'-','_') IN(
SELECT ID FROM bronze.erp_PX_CAT_G1V2)
