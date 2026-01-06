OPTIONS (SKIP=1, ERRORS=80000)
load data 
    infile 'csvs\products.csv'
    into table products
    REPLACE
    fields terminated by ","
    (
        product_id,product_category_name,
        product_photos_qty,
        product_weight_g,product_length_cm,
        product_height_cm,product_width_cm
    )