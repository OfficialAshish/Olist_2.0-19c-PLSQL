OPTIONS (SKIP = 1)
load data
    infile 'csvs\leads_qualified.csv'
    into table leads_qualified
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    TRAILING NULLCOLS
    (
        mql_id,
        first_contact_date DATE "YYYY-MM-DD",
        landing_page_id,origin

    )