OPTIONS (SKIP=1, ERRORS=1000000)
LOAD DATA
    INFILE 'csvs\geolocation.csv'
    INTO TABLE geolocation
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    (
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    )

