-- Check for duplicates in the Primary Keys
SELECT
	cst_id,
	COUNT(*)
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Check for unwanted spaces
SELECT cst_firstname
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)

SELECT cst_lastname
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_lastname)

-- Data Standardization & Consistency
-- Expected: 'S', 'M', 'NULL'
SELECT DISTINCT cst_gender
FROM bronze.crm_cust_info

-- Expected: 'S', 'M', 'NULL'
SELECT DISTINCT cst_maritalstatus
FROM bronze.crm_cust_info

