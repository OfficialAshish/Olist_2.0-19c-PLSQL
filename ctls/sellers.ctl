OPTIONS (SKIP=1, ERRORS=10000)
load data 
    infile 'csvs\sellers.csv'
    into table sellers
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    (
        seller_id,seller_zip_code_prefix,
        seller_city,seller_state
    )
