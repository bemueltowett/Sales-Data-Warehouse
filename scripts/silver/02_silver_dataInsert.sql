/*
=================================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
=================================================================================
Script Purpose:
	 This stored procedure performs the ETL (Extract, Transform, Load) process to
	 populate the 'silver' schema tables from the 'bronze' schema.
	Actions Performed:
	 - Truncates Silver tables.
	 - Inserts transformed and cleansed data from Bronze into Silver tables.

Parameters:

	None.

	This stored procedure does not accept any parameters or return any values.

Usage Example:
EXEC Silver.load_silver;

*/


CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME,  @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE()
		PRINT '================================================';
		PRINT 'LOADING THE SILVER LAYER';
		PRINT '================================================';
		PRINT '************************************************';
		PRINT 'LOADING THE CRM TABLE';
		PRINT '************************************************';

		SET @start_time = GETDATE()
		PRINT '------------------------------------------------';
		PRINT 'Truncate Table: silver.crm_cust_info';
		TRUNCATE TABLE silver.crm_cust_info

		PRINT 'Insert data into table: silver.crm_cust_info';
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
		SET @end_time = GETDATE()
		PRINT 'Execution Time:' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + ' seconds';
		
		SET @start_time = GETDATE()
		PRINT '------------------------------------------------';
		PRINT 'Truncate Table: silver.crm_prd_info';
		TRUNCATE TABLE silver.crm_prd_info

		PRINT 'Insert data into table: silver.crm_prd_info';
		INSERT INTO silver.crm_prd_info(
			prd_id,
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)
		SELECT prd_id
			  ,REPLACE(SUBSTRING(prd_key, 1, 5),'-','_') AS cat_id
			  ,SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key
			  ,prd_nm
			  ,ISNULL(prd_cost, 0) AS prd_cost
			  ,CASE UPPER(TRIM(prd_line))
					WHEN 'R' THEN 'Road'
					WHEN 'S' THEN 'Other Sales'
					WHEN 'M' THEN 'Mountain'
					WHEN 'T' THEN 'Touring'
					ELSE 'Unknown'
				END AS prd_line
			  ,prd_start_dt
			  ,DATEADD(DAY, -1, LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)) AS prd_end_dt
		FROM bronze.crm_prd_info
		SET @end_time = GETDATE()
		PRINT 'Execution Time:' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + ' seconds';

		SET @start_time = GETDATE()
		PRINT '------------------------------------------------';
		PRINT 'Truncate Table: silver.crm_sales_details';
		TRUNCATE TABLE silver.crm_sales_details

		PRINT 'Insert data into table: silver.crm_sales_details';
		INSERT INTO silver.crm_sales_details(
			sls_ord_num,
			sls_prd_key,
			sls_cust_id,
			sls_order_dt,
			sls_ship_dt,
			sls_due_dt,
			sls_sales,
			sls_quantity,
			sls_price
		)
		SELECT sls_ord_num
			,sls_prd_key
			,sls_cust_id
			,CASE WHEN sls_order_dt = '1900-01-01' THEN NULL
				  ELSE sls_order_dt
			END AS sls_order_dt
			,sls_ship_dt
			,sls_due_dt
			,CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
					THEN sls_quantity * ABS(sls_price)
				  ELSE sls_sales
			 END AS sls_sales
			,sls_quantity
			,CASE WHEN sls_price IS NULL OR sls_price <= 0 
					THEN sls_sales / NULLIF(sls_quantity, 0)
				  ELSE sls_price
			 END AS sls_price
		FROM bronze.crm_sales_details
		SET @end_time = GETDATE()
		PRINT 'Execution Time:' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + ' seconds';

		PRINT '************************************************';
		PRINT 'LOADING ERP TABLES'
		PRINT '************************************************';
		SET @start_time = GETDATE()
		PRINT '------------------------------------------------';
		PRINT 'Truncate Table: silver.erp_CUST_AZ12';
		TRUNCATE TABLE silver.erp_CUST_AZ12

		PRINT 'Insert data into table: silver.erp_CUST_AZ12';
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
		SET @end_time = GETDATE()
		PRINT 'Execution Time:' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + ' seconds';

		SET @start_time = GETDATE()
		PRINT '------------------------------------------------';
		PRINT 'Truncate Table: silver.erp_LOC_A101';
		TRUNCATE TABLE silver.erp_LOC_A101

		PRINT 'Insert data into table: silver.erp_LOC_A101';
		INSERT INTO silver.erp_LOC_A101(
			CID
		   ,CNTRY
		)
		SELECT REPLACE(CID,'-','') AS cid
			,CASE WHEN TRIM(CNTRY) = 'DE' THEN 'Germany'
				  WHEN TRIM(CNTRY) IN ('USA', 'United States', 'US') THEN 'United States'
				  WHEN TRIM(CNTRY) = '' THEN NULL
				  ELSE TRIM(CNTRY)
			 END AS country
		FROM bronze.erp_LOC_A101;
		SET @end_time = GETDATE()
		PRINT 'Execution Time:' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + ' seconds';

		SET @start_time = GETDATE()
		PRINT '------------------------------------------------';
		PRINT 'Truncate Table: silver.erp_PX_CAT_G1V2';
		TRUNCATE TABLE silver.erp_PX_CAT_G1V2

		PRINT 'Insert data into table: ';
		INSERT INTO silver.erp_PX_CAT_G1V2(
			ID,
			CAT,
			SUBCAT,
			MAINTENANCE
		)
		SELECT ID
			,CAT
			,SUBCAT
			,MAINTENANCE
		FROM bronze.erp_PX_CAT_G1V2;
		SET @end_time = GETDATE()
		PRINT 'Execution Time:' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + ' seconds';
		PRINT '------------------------------------------------';
		PRINT '================================================';
		SET @batch_end_time = GETDATE()
		PRINT 'Total Execution Time:' + CAST(DATEDIFF(second, @batch_end_time, @batch_start_time) AS NVARCHAR) + ' seconds';
	END TRY
	BEGIN CATCH
		PRINT 'ERROR OCCURED DURING LOADING THE SILVER LAYER';
		PRINT 'ERROR MESSAGE: ' + ERROR_MESSAGE();
		PRINT 'ERROR NUMBER: ' + CAST(ERROR_NUMBER() AS NVARCHAR)
		PRINT 'ERROR STATE: ' + CAST(ERROR_STATE() AS NVARCHAR)
	END CATCH
END;

