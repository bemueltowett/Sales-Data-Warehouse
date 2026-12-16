/*
===================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===================================================================
Script Purpose:
	This stored procedure loads data into the bronze schema from
	external CSV files.
	It performs the following functions
	- Truncates the bronze tables before loading data.
	- Uses the 'BULK INSERT' command to load data from CSV files 
	  to bronze tables.

Parameters:
	None
	This stores procedure does not allow any parameters or return
	any values.

Usage Example:
	EXEC bronze.load_bronze;

*/

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT('=========================================================================');
		PRINT('LOADING THE BRONZE LAYER');
		PRINT('=========================================================================');

		PRINT('*************************************************************************');
		PRINT('Loading CRM Tables');
		PRINT('*************************************************************************');

		SET @start_time = GETDATE();
		PRINT('  Truncating Table: bronze.crm_cust_info');
		TRUNCATE TABLE bronze.crm_cust_info;

		PRINT('  Inserting data into: bronze.crm_cust_info');
		BULK INSERT bronze.crm_cust_info
		FROM 'C:\Users\HomePC\Documents\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '  Load Time: ' + CAST (DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + 'seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT('  Truncating Table: bronze.crm_prd_info');
		TRUNCATE TABLE bronze.crm_prd_info;

		PRINT('  Inserting data into: bronze.crm_prd_info');
		BULK INSERT bronze.crm_prd_info
		FROM 'C:\Users\HomePC\Documents\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '  Load Time: ' + CAST( DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + 'seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT('  Truncating Table: bronze.crm_sales_details');
		TRUNCATE TABLE bronze.crm_sales_details;

		PRINT('  Inserting data into: bronze.crm_sales_details');
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\Users\HomePC\Documents\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '  Load Time: ' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + 'seconds';

		PRINT('*************************************************************************');
		PRINT('Loading ERP Tables');
		PRINT('*************************************************************************');

		SET @start_time = GETDATE();
		PRINT('  Truncating Table: bronze.erp_CUST_AZ12');
		TRUNCATE TABLE bronze.erp_CUST_AZ12;

		PRINT('  Inserting data into: bronze.erp_CUST_AZ12');
		BULK INSERT bronze.erp_CUST_AZ12
		FROM 'C:\Users\HomePC\Documents\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '  Load Time: ' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + 'seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT('  Truncating Table: bronze.erp_LOC_A101');
		TRUNCATE TABLE bronze.erp_LOC_A101;

		PRINT('  Inserting data into: bronze.erp_LOC_A101');
		BULK INSERT bronze.erp_LOC_A101
		FROM 'C:\Users\HomePC\Documents\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '  Load Time: ' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + 'seconds';
		PRINT '---------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT('  Truncate Table: bronze.erp_PX_CAT_G1V2');
		TRUNCATE TABLE bronze.erp_PX_CAT_G1V2;

		PRINT('  Inserting data into: bronze.erp_PX_CAT_G1V2');
		BULK INSERT bronze.erp_PX_CAT_G1V2
		FROM 'C:\Users\HomePC\Documents\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '  Load Time: ' + CAST(DATEDIFF(second, @end_time, @start_time) AS NVARCHAR) + 'seconds';
		SET @batch_end_time = GETDATE();
		PRINT '=========================================================================';
		PRINT '  Total Load Time: ' + CAST(DATEDIFF(second, @batch_end_time, @batch_start_time) AS NVARCHAR) + 'seconds';
	END TRY
	BEGIN CATCH
		PRINT 'ERROR OCCURED DURING LOADING THE BRONZE LAYER';
		PRINT 'Error message: ' + ERROR_MESSAGE() ;
		PRINT 'Error number: ' + CAST (ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error state: ' + CAST (ERROR_STATE() AS VARCHAR);
	END CATCH
END;

EXEC bronze.load_bronze;
