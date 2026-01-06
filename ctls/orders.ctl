OPTIONS (SKIP=1, ERRORS=100000)
load data
    infile 'csvs\orders.csv'
    into table orders
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    TRAILING NULLCOLS
    (
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp TIMESTAMP "YYYY-MM-DD HH24:MI:SS",
        order_approved_at TIMESTAMP "YYYY-MM-DD HH24:MI:SS",
        order_delivered_carrier_date TIMESTAMP "YYYY-MM-DD HH24:MI:SS",
        order_delivered_customer_date TIMESTAMP "YYYY-MM-DD HH24:MI:SS",
        order_estimated_delivery_date TIMESTAMP "YYYY-MM-DD HH24:MI:SS"
    )