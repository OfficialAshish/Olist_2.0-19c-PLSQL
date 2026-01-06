OPTIONS (SKIP = 1)
load data
    infile 'csvs\leads_closed.csv'
    into table leads_closed
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    TRAILING NULLCOLS
    (
        mql_id,seller_id,sdr_id,sr_id,
        won_date TIMESTAMP "YYYY-MM-DD HH24:MI:SS",
        business_segment,lead_type,
        lead_behaviour_profile,has_company,
        has_gtin,average_stock,business_type,
        declared_product_catalog_size,
        declared_monthly_revenue
    )