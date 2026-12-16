SELECT TOP(100) * FROM bronze.erp_LOC_A101;

-- Check for DUPLICATES
SELECT CID
	,COUNT(*) AS id_count
FROM bronze.erp_LOC_A101
GROUP BY CID
HAVING COUNT(*) > 1;

-- Check CNTRY quality
SELECT DISTINCT CNTRY FROM bronze.erp_LOC_A101

SELECT CNTRY FROM bronze.erp_LOC_A101
WHERE CNTRY != TRIM(CNTRY);


-- Check integration quality
SELECT CID FROM bronze.erp_LOC_A101
WHERE CID NOT IN (SELECT cst_key FROM silver.crm_cust_info)

SELECT TOP(10) * FROM silver.crm_cust_info;

DROP VIEW ela_silver_data

CREATE VIEW ela_silver_data AS
SELECT REPLACE(CID,'-','') AS cid
	,CASE WHEN TRIM(CNTRY) = 'DE' THEN 'Denmark'
		  WHEN TRIM(CNTRY) IN ('USA', 'United States', 'US') THEN 'United States'
		  WHEN TRIM(CNTRY) = '' THEN NULL
		  ELSE TRIM(CNTRY)
	 END AS country
FROM bronze.erp_LOC_A101;

SELECT cid FROM ela_silver_data
WHERE cid NOT IN (SELECT cst_key FROM silver.crm_cust_info);

SELECT DISTINCT country FROM ela_silver_data;
