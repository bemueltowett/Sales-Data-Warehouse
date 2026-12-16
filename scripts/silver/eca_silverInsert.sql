INSERT INTO silver.erp_CUST_AZ12 (
    CID
   ,BDATE
   ,GEN
)
SELECT 
		CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(CID, 4, LEN(CID))
			ELSE CID
		END AS cid
	   ,CASE WHEN BDATE > GETDATE() THEN NULL
			 ELSE BDATE
	    END AS birth_date
	   ,CASE WHEN GEN = 'F' THEN 'Female'
			 WHEN GEN = 'M' THEN 'Male'
			 WHEN GEN = '' THEN NULL
			 ELSE GEN
		END AS gender
FROM bronze.erp_CUST_AZ12;