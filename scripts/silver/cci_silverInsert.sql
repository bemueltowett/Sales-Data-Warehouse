INSERT INTO silver.crm_cust_info(
	cst_id,
	cst_key,
	cst_firstname,
	cst_lastname,
	cst_maritalstatus,
	cst_gender,
	cst_create_date
)
SELECT
cst_id,
cst_key,
TRIM(cst_firstname) AS cst_firstname,
TRIM(cst_lastname) AS cst_lastname,
CASE WHEN UPPER(TRIM(cst_maritalstatus)) = 'S' THEN 'Single'
	 WHEN UPPER(TRIM(cst_maritalstatus)) = 'M' THEN 'Married'
	 ELSE 'Unknown'
END AS cst_maritalstatus,
CASE WHEN UPPER(TRIM(cst_gender)) = 'F' THEN 'Female'
	 WHEN UPPER(TRIM(cst_gender)) = 'M' THEN 'Male'
	 ELSE 'Unknown'
END AS cst_gender,
cst_create_date
FROM(
SELECT 
*,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS  flag_last
FROM bronze.crm_cust_info
WHERE cst_id IS NOT NULL
)t WHERE flag_last = 1
