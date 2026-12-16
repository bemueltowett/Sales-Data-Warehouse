CREATE VIEW gold.dim_products AS
SELECT ROW_NUMBER() OVER (ORDER BY cpi.prd_start_dt, cpi.prd_key) AS product_key
	,cpi.prd_id  AS product_id
	,cpi.prd_key AS product_number
	,cpi.prd_nm AS product_name
	,cpi.cat_id AS category_id
	,epcg.CAT AS category
	,epcg.SUBCAT AS subcategory
	,epcg.MAINTENANCE AS maintenance
	,cpi.prd_cost  AS cost
	,cpi.prd_line AS product_line
	,cpi.prd_start_dt  AS start_date
FROM silver.crm_prd_info cpi
LEFT JOIN silver.erp_PX_CAT_G1V2 epcg
	   ON cpi.cat_id = epcg.ID
WHERE prd_end_dt IS NULL -- Filter out all historical data

SELECT * FROM gold.dim_products