OPTIONS (SKIP=1, ERRORS=80000)
load data
    infile 'csvs\order_payments.csv'
    into table order_payments
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    TRAILING NULLCOLS
    (
        order_id,payment_sequential,
        payment_type,
        payment_installments,
        payment_value
    )