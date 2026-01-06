OPTIONS (SKIP=1, ERRORS=80000)
load data
    CHARACTERSET UTF8
    infile 'csvs\order_reviews.csv'
    into table order_reviews
    REPLACE
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    TRAILING NULLCOLS
    (
        review_id, order_id,
        review_score,
        review_comment_title CHAR(150),
        review_comment_message CHAR(5000), 
        review_creation_date TIMESTAMP "YYYY-MM-DD HH24:MI:SS",
        review_answer_timestamp TIMESTAMP "YYYY-MM-DD HH24:MI:SS"
    )
    