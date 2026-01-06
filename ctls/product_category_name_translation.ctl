OPTIONS (SKIP=1, ERRORS=10000)
load data 
    infile 'csvs\product_category_name_translation.csv'
    into table product_category_name_translation
    REPLACE
    fields terminated by ","
    (
        product_category_name,product_category_name_english
    )