OPTIONS (SKIP=1, ERRORS=10000)
load data
    infile 'csvs\order_items.csv'
    into table order_items
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    TRAILING NULLCOLS
    (
        order_id, order_item_id,
        product_id,
        seller_id,
        shipping_limit_date TIMESTAMP "YYYY-MM-DD HH24:MI:SS",
        price,
        freight_value
    )