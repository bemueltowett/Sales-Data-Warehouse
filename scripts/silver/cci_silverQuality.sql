-- Check for duplicates in the Primary Keys
-- Expected: No Result
SELECT
	cst_id,
	COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Check for unwanted spaces
-- Expected: No Result
SELECT cst_firstname
FROM silver.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)

SELECT cst_lastname
FROM silver.crm_cust_info
WHERE cst_lastname != TRIM(cst_lastname)

-- Data Standardization & Consistency
-- Expected: 'Male', 'Female', 'Unknown'
SELECT DISTINCT cst_gender
FROM silver.crm_cust_info

-- Expected: 'Single', 'Married', 'Unknown'
SELECT DISTINCT cst_maritalstatus
FROM silver.crm_cust_info

