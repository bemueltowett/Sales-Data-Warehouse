INSERT INTO silver.erp_LOC_A101(
	CID
   ,CNTRY
)
SELECT REPLACE(CID,'-','') AS cid
	,CASE WHEN TRIM(CNTRY) = 'DE' THEN 'Denmark'
		  WHEN TRIM(CNTRY) IN ('USA', 'United States', 'US') THEN 'United States'
		  WHEN TRIM(CNTRY) = '' THEN NULL
		  ELSE TRIM(CNTRY)
	 END AS country
FROM bronze.erp_LOC_A101;