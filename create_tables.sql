-- GEOLOCATION
CREATE TABLE geolocation (
    geolocation_zip_code_prefix NUMBER(8) CONSTRAINT GEO_PK PRIMARY KEY,
    geolocation_lat NUMBER(14,10),
    geolocation_lng NUMBER(14,10),
    geolocation_city VARCHAR2(30),
    geolocation_state VARCHAR2(5)
);

-- CUSTOMERS
CREATE TABLE customers (
    customer_id VARCHAR2(35) CONSTRAINT CUST_PK PRIMARY KEY,
    customer_zip_code_prefix NUMBER(8) ,
    customer_city NVARCHAR2(100) NOT NULL,
    customer_state VARCHAR2(50) NOT NULL,
    -- new columns
    customer_first_name VARCHAR2(100) NOT NULL,
    customer_last_name VARCHAR2(100) NOT NULL,
    customer_email VARCHAR2(100) CONSTRAINT EMAIL_UNIQ UNIQUE NOT NULL ,
    customer_phone_number VARCHAR2(20) ,
    customer_password_hash VARCHAR2(100) INVISIBLE NOT NULL
);

ALTER TABLE customers ADD (
    CONSTRAINT CUST_GEO_FK FOREIGN KEY (customer_zip_code_prefix) REFERENCES geolocation(geolocation_zip_code_prefix)
);


CREATE TABLE sellers (
    seller_id VARCHAR2(35) constraint SELLER_PK PRIMARY KEY,
    seller_zip_code_prefix NUMBER(8) ,
    seller_city VARCHAR2(40) NOT NULL,
    seller_state VARCHAR2(5) NOT NULL
);

ALTER TABLE sellers ADD (
    CONSTRAINT SELLER_GEO_FK FOREIGN KEY (seller_zip_code_prefix) REFERENCES geolocation(geolocation_zip_code_prefix)
);

-- PRODUCT CATEGORY NAME TRANSLATION
CREATE TABLE product_category_name_translation (
    product_category_name VARCHAR2(50) PRIMARY KEY,
    product_category_name_english VARCHAR2(50)
);

-- PRODUCTS table
CREATE TABLE products (
    product_id VARCHAR2(35) PRIMARY KEY,
    product_category_name VARCHAR2(50) not null,
    product_photos_qty NUMBER(8) CHECK (product_photos_qty >= 0),
    product_weight_g NUMBER(7,2) CHECK (product_weight_g >= 0),
    product_length_cm NUMBER(7,2) CHECK (product_length_cm >= 0),
    product_height_cm NUMBER(7,2) CHECK (product_height_cm >= 0),
    product_width_cm NUMBER(7,2) CHECK (product_width_cm >= 0)
);
ALTER TABLE products ADD (
    CONSTRAINT PRODUCT_NAME_FK FOREIGN KEY (product_category_name) REFERENCES product_category_name_translation(product_category_name)
);

-- ORDERS
CREATE TABLE orders (
    order_id VARCHAR2(35) PRIMARY KEY,
    customer_id VARCHAR2(35) NOT NULL ,
    order_status VARCHAR2(14) NOT NULL,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    constraint ORDERS_CUST_FK FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ORDER PAYMENTS
CREATE TABLE order_payments (
    order_id VARCHAR2(35) NOT NULL REFERENCES orders(order_id),
    payment_sequential NUMBER(2) NOT NULL,
    payment_type VARCHAR2(14) NOT NULL,
    payment_installments NUMBER(3) CONSTRAINT INSTALLMENTS_CHK CHECK (payment_installments BETWEEN 0 and 200),
    payment_value NUMBER(10,2) CHECK (payment_value >= 0),
    CONSTRAINT COMPOS_ORDER_PAY_PK PRIMARY KEY (order_id, payment_sequential)
);

-- ORDER ITEMS
CREATE TABLE order_items (
    order_id VARCHAR2(35) NOT NULL REFERENCES orders(order_id),
    order_item_id NUMBER(4) NOT NULL,
    product_id VARCHAR2(35) REFERENCES products(product_id),
    seller_id VARCHAR2(35) REFERENCES sellers(seller_id),
    shipping_limit_date TIMESTAMP,
    price NUMBER(10,2) CHECK (price >= 0),
    freight_value NUMBER(10,2) CHECK (freight_value >= 0),
    PRIMARY KEY (order_id, order_item_id)
);

-- ORDER REVIEWS
CREATE TABLE order_reviews (
    review_id VARCHAR2(35) PRIMARY KEY,
    order_id VARCHAR2(35) REFERENCES orders(order_id),
    review_score NUMBER(1) CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title NVARCHAR2(150),
    review_comment_message NCLOB,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- LEADS QUALIFIED
CREATE TABLE leads_qualified (
    mql_id VARCHAR2(35) PRIMARY KEY,
    first_contact_date DATE,
    landing_page_id VARCHAR2(35),
    origin VARCHAR2(20)
);
-- LEADS CLOSED
CREATE TABLE leads_closed (
    mql_id VARCHAR2(35) PRIMARY KEY REFERENCES leads_qualified(mql_id),
    seller_id VARCHAR2(35) REFERENCES sellers(seller_id),
    sdr_id VARCHAR2(35),
    sr_id VARCHAR2(35),
    won_date TIMESTAMP,
    business_segment VARCHAR2(40),
    lead_type VARCHAR2(20),
    lead_behaviour_profile VARCHAR2(40),
    has_company NUMBER(1) CHECK (has_company IN (0, 1)),
    has_gtin NUMBER(1) CHECK (has_gtin IN (0, 1)),
    average_stock VARCHAR2(10),
    business_type VARCHAR2(20),
    declared_product_catalog_size NUMBER(8,1),
    declared_monthly_revenue NUMBER(10,1) 
);


create table customer_status(
    customer_id VARCHAR2(35) NOT NULL ,
    status varchar2(10),
    last_updated date
);

merge into customer_status cs 
using (
    select customer_id, 
    CASE WHEN MAX(order_purchase_timestamp) < ADD_MONTHS(TRUNC(SYSDATE), -12) 
            THEN 'INACTIVE' 
        ELSE 'ACTIVE'  
    END AS new_status
    from customers LEFT join orders using(customer_id)
    group by customer_id
) src
on (src.customer_id = cs.customer_id)
WHEN MATCHED THEN 
    UPDATE SET cs.status = src.new_status, cs.last_updated = SYSDATE
when NOT MATCHED then 
    INSERT VALUES(src.customer_id, src.new_status, SYSDATE) 
;

-- select count(*) FROM  customer_status WHERE STATUS='INACTIVE'; 

ALTER TABLE customers ENABLE ROW MOVEMENT;