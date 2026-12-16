SELECT * FROM silver.erp_LOC_A101;

SELECT DISTINCT CNTRY FROM silver.erp_LOC_A101;

-- Join of `silver.erp_LOC_A101` ON `silver.crm_cust_info`
SELECT CID FROM silver.erp_LOC_A101
WHERE CID NOT IN (SELECT cst_key FROM silver.crm_cust_info);

-- Join of `silver.erp_LOC_A101` ON `silver.erp_CUST_AZ12`
SELECT CID FROM silver.erp_LOC_A101
WHERE CID NOT IN (SELECT CID FROM silver.erp_CUST_AZ12);
