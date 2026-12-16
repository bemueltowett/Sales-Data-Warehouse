CREATE VIEW gold.dim_customers AS
SELECT	ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key
	    ,cci.cst_id AS customer_id
		,cci.cst_key AS customer_number
		,cci.cst_firstname AS first_name
		,cci.cst_lastname AS last_name
		,COALESCE(ela.CNTRY, 'n/a') AS country
		,cci.cst_maritalstatus AS maritalstatus
		,CASE WHEN cci.cst_gender = 'Unknown' THEN COALESCE(eca.GEN, 'n/a')
			  ELSE cci.cst_gender
		 END AS gender
		 ,cci.cst_create_date
		,eca.BDATE AS birthdate
	FROM silver.crm_cust_info cci
	LEFT JOIN silver.erp_CUST_AZ12 eca
		   ON cci.cst_key = eca.CID
	LEFT JOIN silver.erp_LOC_A101 ela
		   ON cci.cst_key = ela.CID

-- SELECT * FROM gold.dim_customers