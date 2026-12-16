SELECT * FROM bronze.erp_CUST_AZ12;

-- Check for duplicate CID
SELECT CID
	,COUNT(*)
FROM bronze.erp_CUST_AZ12
GROUP BY CID
HAVING COUNT(*) > 1 OR CID IS NULL;

-- Check BDATE Quality
SELECT * FROM bronze.erp_CUST_AZ12
WHERE YEAR(BDATE) < 1900 
		OR YEAR(BDATE) > 2025 
		OR BDATE IS NULL;

-- Check GEN Quality
SELECT DISTINCT GEN FROM bronze.erp_CUST_AZ12;

-- Check unwanted spaces
SELECT GEN FROM bronze.erp_CUST_AZ12
WHERE GEN != TRIM(GEN);

-- Check integration quality
SELECT * FROM silver.crm_cust_info;

DROP VIEW silver_data;

CREATE VIEW silver_data AS
SELECT 
		CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(CID, 4, LEN(CID))
			ELSE CID
		END AS cid
	   ,BDATE
	   ,CASE WHEN GEN = 'F' THEN 'Female'
			 WHEN GEN = 'M' THEN 'Male'
			 WHEN GEN = '' THEN NULL
			 ELSE GEN
		END AS gender
FROM bronze.erp_CUST_AZ12
WHERE YEAR(BDATE) > 1923 AND YEAR(BDATE) < YEAR(GETDATE());

SELECT * FROM silver_data
WHERE YEAR(BDATE) = 1924
WHERE cid NOT IN (SELECT cst_key FROM silver.crm_cust_info)

SELECT TOP(10) * FROM silver.crm_cust_info;
