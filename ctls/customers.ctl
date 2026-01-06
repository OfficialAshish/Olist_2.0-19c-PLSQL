OPTIONS (SKIP=1, ERRORS=100000)
load data 
    infile 'csvs\customers_enriched.csv'
    into table customers
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    (
        customer_id,
        customer_zip_code_prefix,customer_city,
        customer_state,customer_first_name,customer_last_name,
        customer_email,customer_phone_number,
        customer_password_hash
    )

 