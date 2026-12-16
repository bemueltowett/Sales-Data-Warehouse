SELECT TOP(10) * FROM silver.erp_CUST_AZ12;

-- Check for duplicate CID
SELECT CID
	,COUNT(*)
FROM silver.erp_CUST_AZ12
GROUP BY CID
HAVING COUNT(*) > 1 OR CID IS NULL;

-- Check BDATE Quality
SELECT * FROM silver.erp_CUST_AZ12
WHERE YEAR(BDATE) < 1900 
		OR YEAR(BDATE) > 2025 
		OR BDATE IS NULL;

-- Check GEN Quality
SELECT DISTINCT GEN FROM silver.erp_CUST_AZ12;

-- Check unwanted spaces
SELECT GEN FROM silver.erp_CUST_AZ12
WHERE GEN != TRIM(GEN);