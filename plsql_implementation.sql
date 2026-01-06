
-- PL/SQL IMPLEMENTATION 

-- 1. SEQUENCES FOR AUTO-GENERATION
-- ============================================================================


CREATE SEQUENCE seq_order_item_id
START WITH 1 NOCACHE;

CREATE SEQUENCE seq_payment_sequential
START WITH 1 NOCACHE;


--  -    -   -   -   -   -   -   -   -   
-- 2. CUSTOM TYPES AND COLLECTIONS
--  -    -   -   -   -   -   -   -   -   

-- Object type for order summary 
CREATE OR REPLACE TYPE t_order_summary AS OBJECT (
    order_id VARCHAR2(35),
    customer_name VARCHAR2(60),
    order_total NUMBER(12,2),
    order_status VARCHAR2(14),
    item_count NUMBER
);
/

-- Collection of order summaries
CREATE OR REPLACE TYPE t_order_summary_table AS TABLE OF t_order_summary;
/

-- Record type for customer info
CREATE OR REPLACE TYPE t_customer_info AS OBJECT (
    customer_id VARCHAR2(35),
    full_name VARCHAR2(200),
    email VARCHAR2(100),
    city VARCHAR2(100),
    state VARCHAR2(50),
    total_orders NUMBER,
    total_spent NUMBER(12,2)
);
/

-- ============================================================================
-- 3. EXCEPTION DEFINITIONS
-- ============================================================================

-- Custom exceptions
DECLARE
    -- Business rule exceptions
    invalid_order_status EXCEPTION;
    PRAGMA EXCEPTION_INIT(invalid_order_status, -20001);
    
    insufficient_stock EXCEPTION;
    PRAGMA EXCEPTION_INIT(insufficient_stock, -20002);
    
    invalid_payment_data EXCEPTION;
    PRAGMA EXCEPTION_INIT(invalid_payment_data, -20003);
    
    customer_not_found EXCEPTION;
    PRAGMA EXCEPTION_INIT(customer_not_found, -20004);
BEGIN
    NULL;
END;
/


CREATE OR REPLACE PACKAGE pkg_exceptions AS
    -- Custom exception declarations
    invalid_email EXCEPTION;
    invalid_phone EXCEPTION;
    invalid_order_status EXCEPTION;
    invalid_payment_amount EXCEPTION;
    customer_not_found EXCEPTION;
    order_not_found EXCEPTION;
    product_not_found EXCEPTION;
    insufficient_stock EXCEPTION;
    delivery_date_error EXCEPTION;
    
    -- Exception codes
    PRAGMA EXCEPTION_INIT(invalid_email, -20001);
    PRAGMA EXCEPTION_INIT(invalid_phone, -20002);
    PRAGMA EXCEPTION_INIT(invalid_order_status, -20003);
    PRAGMA EXCEPTION_INIT(invalid_payment_amount, -20004);
    PRAGMA EXCEPTION_INIT(customer_not_found, -20005);
    PRAGMA EXCEPTION_INIT(order_not_found, -20006);
    PRAGMA EXCEPTION_INIT(product_not_found, -20007);
    PRAGMA EXCEPTION_INIT(insufficient_stock, -20008);
    PRAGMA EXCEPTION_INIT(delivery_date_error, -20009);
END pkg_exceptions;
/

-- 3. UTILITY FUNCTIONS PACKAGE
-- -------------------------------------

CREATE OR REPLACE PACKAGE pkg_utilities AS

    -- Utility functions
    FUNCTION generate_customer_id RETURN VARCHAR2;
    FUNCTION generate_order_id RETURN VARCHAR2;
    FUNCTION encrypt_password(p_password VARCHAR2) RETURN VARCHAR2;

    FUNCTION is_valid_email(p_email VARCHAR2) RETURN BOOLEAN;
    FUNCTION format_phone(p_phone VARCHAR2) RETURN VARCHAR2;
    FUNCTION calculate_shipping_cost(p_weight NUMBER, p_distance NUMBER) RETURN NUMBER;
    
    -- Function to get business days between dates
    FUNCTION get_business_days(p_start_date DATE, p_end_date DATE) RETURN NUMBER;
    
    -- Function to calculate distance between two points (Haversine formula)
    FUNCTION calculate_distance(
        p_lat1 NUMBER, p_lng1 NUMBER,
        p_lat2 NUMBER, p_lng2 NUMBER
    ) RETURN NUMBER;
    
    
    -- Utility procedures
    PROCEDURE log_activity(p_table_name VARCHAR2, p_operation VARCHAR2, p_record_id VARCHAR2);
    PROCEDURE send_notification(p_customer_id VARCHAR2, p_message VARCHAR2);
    

END pkg_utilities;
/

CREATE OR REPLACE PACKAGE BODY pkg_utilities AS
    
    FUNCTION generate_customer_id RETURN VARCHAR2 IS
    BEGIN
        RETURN LOWER(RAWTOHEX(SYS_GUID()));
    END generate_customer_id;
    
    FUNCTION generate_order_id RETURN VARCHAR2 IS
    BEGIN
        RETURN LOWER(RAWTOHEX(SYS_GUID()));
    END generate_order_id;

    FUNCTION encrypt_password(p_password VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        -- RETURN RAWTOHEX(UTL_RAW.CAST_TO_RAW(UPPER(p_password || 'SALT123')));

        RETURN RAWTOHEX(DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW(p_password), DBMS_CRYPTO.HASH_SH256));
    END encrypt_password;

    
    FUNCTION is_valid_email(p_email VARCHAR2) RETURN BOOLEAN IS
    BEGIN
        RETURN REGEXP_LIKE(p_email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
    END is_valid_email;
    

    FUNCTION format_phone(p_phone VARCHAR2) RETURN VARCHAR2 IS
        v_clean_phone VARCHAR2(20);
    BEGIN
        -- Remove all non-numeric characters
        v_clean_phone := REGEXP_REPLACE(p_phone, '[^0-9]', '');
        
        -- Format as (XX) XXXXX-XXXX for Brazilian phones
        IF LENGTH(v_clean_phone) = 11 THEN
            RETURN '(' || SUBSTR(v_clean_phone, 1, 2) || ') ' || 
                   SUBSTR(v_clean_phone, 3, 5) || '-' || 
                   SUBSTR(v_clean_phone, 8, 4);
        ELSE
            RETURN v_clean_phone;
        END IF;
    END format_phone;
    
    FUNCTION get_business_days(p_start_date DATE, p_end_date DATE) RETURN NUMBER IS
        v_days NUMBER := 0;
        v_current_date DATE := p_start_date;
    BEGIN
        WHILE v_current_date <= p_end_date LOOP
            IF TO_CHAR(v_current_date, 'D') NOT IN ('1', '7') THEN -- Not Sunday or Saturday
                v_days := v_days + 1;
            END IF;
            v_current_date := v_current_date + 1;
        END LOOP;
        
        RETURN v_days;
    END get_business_days;
    
    
    FUNCTION calculate_distance(
        p_lat1 NUMBER, p_lng1 NUMBER,
        p_lat2 NUMBER, p_lng2 NUMBER
    ) RETURN NUMBER IS
        v_earth_radius CONSTANT NUMBER := 6371; -- Earth radius in km
        v_dlat NUMBER;
        v_dlng NUMBER;
        v_a NUMBER;
        v_c NUMBER;
    BEGIN
        v_dlat := (p_lat2 - p_lat1) * 3.14159265359 / 180;
        v_dlng := (p_lng2 - p_lng1) * 3.14159265359 / 180;
        
        v_a := SIN(v_dlat/2) * SIN(v_dlat/2) +
               COS(p_lat1 * 3.14159265359 / 180) * COS(p_lat2 * 3.14159265359 / 180) *
               SIN(v_dlng/2) * SIN(v_dlng/2);
        
        v_c := 2 * ATAN2(SQRT(v_a), SQRT(1-v_a));
        
        RETURN v_earth_radius * v_c;
    END calculate_distance;

    FUNCTION calculate_shipping_cost(p_weight NUMBER, p_distance NUMBER) RETURN NUMBER IS
        v_base_cost NUMBER := 5.00;
        v_weight_factor NUMBER := 0.50;
        v_distance_factor NUMBER := 0.02;
    BEGIN
        RETURN v_base_cost + (p_weight * v_weight_factor) + (p_distance * v_distance_factor);
    END calculate_shipping_cost;
    
    -- Utility procedures implementation

    PROCEDURE log_activity(p_table_name VARCHAR2, p_operation VARCHAR2, p_record_id VARCHAR2) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        -- In real scenario, insert into audit table
        INSERT INTO user_audit_log VALUES (
            SYSDATE, USER, p_table_name, p_operation, p_record_id
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            -- Log error but don't fail main transaction
            NULL;
    END log_activity;
    
    PROCEDURE send_notification(p_customer_id VARCHAR2, p_message VARCHAR2) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        -- Simulate notification sending
        DBMS_OUTPUT.PUT_LINE('Notification sent to customer ' || p_customer_id || ': ' || p_message);
        COMMIT;
    END send_notification;
    
END pkg_utilities;
/


-- 5. CUSTOMER MANAGEMENT PACKAGE
-- ------------------------------------------------

CREATE OR REPLACE PACKAGE pkg_customer_mgmt AS
    
    -- Customer procedures
    PROCEDURE register_customer(
        p_first_name VARCHAR2,
        p_last_name VARCHAR2,
        p_email VARCHAR2,
        p_phone VARCHAR2,
        p_password VARCHAR2,
        p_zip_code NUMBER,
        p_city VARCHAR2,
        p_state VARCHAR2,
        p_customer_id OUT VARCHAR2
    );
    
    PROCEDURE update_customer_info(
        p_customer_id VARCHAR2,
        p_first_name VARCHAR2 DEFAULT NULL,
        p_last_name VARCHAR2 DEFAULT NULL,
        p_email VARCHAR2 DEFAULT NULL,
        p_phone VARCHAR2 DEFAULT NULL
    );
    
    PROCEDURE deactivate_customer(p_customer_id VARCHAR2);
    
    -- Customer functions
    FUNCTION authenticate_customer(p_email VARCHAR2, p_password VARCHAR2) RETURN VARCHAR2;
    FUNCTION get_customer_info(p_customer_id VARCHAR2) RETURN t_customer_info;
    FUNCTION get_customer_orders_count(p_customer_id VARCHAR2) RETURN NUMBER;
    FUNCTION get_customer_total_spent(p_customer_id VARCHAR2) RETURN NUMBER;
    FUNCTION is_premium_customer(p_customer_id VARCHAR2) RETURN BOOLEAN;
    
END pkg_customer_mgmt;
/

CREATE OR REPLACE PACKAGE BODY pkg_customer_mgmt AS
    
    PROCEDURE register_customer(
        p_first_name VARCHAR2,
        p_last_name VARCHAR2,
        p_email VARCHAR2,
        p_phone VARCHAR2,
        p_password VARCHAR2,
        p_zip_code NUMBER,
        p_city VARCHAR2,
        p_state VARCHAR2,
        p_customer_id OUT VARCHAR2
    ) IS
        v_email_exists NUMBER;
    BEGIN
        -- Validate email format
        IF NOT pkg_utilities.is_valid_email(p_email) THEN
            RAISE_APPLICATION_ERROR(-20001, 'Invalid email format');
        END IF;
        
        -- Check if email already exists
        SELECT COUNT(*)
        INTO v_email_exists
        FROM customers
        WHERE customer_email = UPPER(p_email);
        
        IF v_email_exists > 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Email already registered');
        END IF;

        
        -- Generate customer ID
        p_customer_id := pkg_utilities.generate_customer_id;
        
        -- Insert customer
        INSERT INTO customers (
            customer_id,
            customer_first_name,
            customer_last_name,
            customer_email,
            customer_phone_number,
            customer_password_hash,
            customer_zip_code_prefix,
            customer_city,
            customer_state
        ) VALUES (
            p_customer_id,
            INITCAP(p_first_name),
            INITCAP(p_last_name),
            UPPER(p_email),
            pkg_utilities.format_phone(p_phone),
            pkg_utilities.encrypt_password(p_password),
            p_zip_code,
            INITCAP(p_city),
            UPPER(p_state)
        );
        
        -- Log activity(autonomous transaction)
        pkg_utilities.log_activity('CUSTOMERS', 'INSERT', p_customer_id);
        
        -- Send welcome notification
        pkg_utilities.send_notification(p_customer_id, 'Welcome to Olist!');
        
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20003, 'Customer registration failed - duplicate data');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20999, 'Customer registration failed: ' || SQLERRM);
    END register_customer;
    
    PROCEDURE update_customer_info(
        p_customer_id VARCHAR2,
        p_first_name VARCHAR2 DEFAULT NULL,
        p_last_name VARCHAR2 DEFAULT NULL,
        p_email VARCHAR2 DEFAULT NULL,
        p_phone VARCHAR2 DEFAULT NULL
    ) IS
        v_count NUMBER;
    BEGIN
        -- Check if customer exists
        SELECT COUNT(*)
        INTO v_count
        FROM customers
        WHERE customer_id = p_customer_id;
        
        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'Customer not found');
        END IF;
        
        -- Update only provided fields
        UPDATE customers
        SET customer_first_name = NVL(INITCAP(p_first_name), customer_first_name),
            customer_last_name = NVL(INITCAP(p_last_name), customer_last_name),
            customer_email = NVL(UPPER(p_email), customer_email),
            customer_phone_number = NVL(pkg_utilities.format_phone(p_phone), customer_phone_number)
        WHERE customer_id = p_customer_id;
        
        pkg_utilities.log_activity('CUSTOMERS', 'UPDATE', p_customer_id);
        
    END update_customer_info;
    
    PROCEDURE deactivate_customer(p_customer_id VARCHAR2) IS
    BEGIN

        UPDATE customers
        SET customer_email = customer_email || '_DEACTIVATED_' || TO_CHAR(SYSDATE, 'YYYYMMDD')
        WHERE customer_id = p_customer_id;
        
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'Customer not found');
        END IF;
        
        pkg_utilities.log_activity('CUSTOMERS', 'DEACTIVATE', p_customer_id);
    END deactivate_customer;
    
    FUNCTION authenticate_customer(p_email VARCHAR2, p_password VARCHAR2) RETURN VARCHAR2 IS
        v_customer_id VARCHAR2(35);
        v_stored_hash VARCHAR2(100);
        v_input_hash VARCHAR2(100);
    BEGIN
        SELECT customer_id, customer_password_hash
        INTO v_customer_id, v_stored_hash
        FROM customers
        WHERE customer_email = UPPER(p_email);
        
        v_input_hash := pkg_utilities.encrypt_password(p_password);
        
        IF v_stored_hash = v_input_hash THEN
            RETURN v_customer_id;
        ELSE
            RETURN NULL;
        END IF;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END authenticate_customer;
    
    FUNCTION get_customer_info(p_customer_id VARCHAR2) RETURN t_customer_info IS
        v_info t_customer_info;
    BEGIN
        SELECT t_customer_info(
            customer_id,
            customer_first_name || ' ' || customer_last_name,
            customer_email,
            customer_city,
            customer_state,
            get_customer_orders_count(customer_id),
            get_customer_total_spent(customer_id)
        )
        INTO v_info
        FROM customers
        WHERE customer_id = p_customer_id;
        
        RETURN v_info;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20004, 'Customer not found');
    END get_customer_info;
    
    FUNCTION get_customer_orders_count(p_customer_id VARCHAR2) RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM orders
        WHERE customer_id = p_customer_id;
        
        RETURN v_count;
    END get_customer_orders_count;
    
    FUNCTION get_customer_total_spent(p_customer_id VARCHAR2) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(payment_value), 0)
        INTO v_total
        FROM order_payments op
        JOIN orders o ON op.order_id = o.order_id
        WHERE o.customer_id = p_customer_id;
        
        RETURN v_total;
    END get_customer_total_spent;
    
    FUNCTION is_premium_customer(p_customer_id VARCHAR2) RETURN BOOLEAN IS
        v_total_spent NUMBER;
        v_order_count NUMBER;
    BEGIN
        v_total_spent := get_customer_total_spent(p_customer_id);
        v_order_count := get_customer_orders_count(p_customer_id);
        
        -- Premium if spent > 1000 or has > 10 orders
        RETURN (v_total_spent > 1000 OR v_order_count > 10);
    END is_premium_customer;
    
END pkg_customer_mgmt;
/

-- 6. ORDER MANAGEMENT PACKAGE
-- ----------------------

CREATE OR REPLACE PACKAGE pkg_order_mgmt AS
    
    -- Order procedures
    PROCEDURE create_order(
        p_customer_id VARCHAR2,
        p_order_id OUT VARCHAR2
    );
    
    PROCEDURE add_order_item(
        p_order_id VARCHAR2,
        p_product_id VARCHAR2,
        p_seller_id VARCHAR2,
        p_quantity NUMBER DEFAULT 1,
        p_price NUMBER,
        p_freight_value NUMBER DEFAULT 0
    );
    
    PROCEDURE process_payment(
        p_order_id VARCHAR2,
        p_payment_type VARCHAR2,
        p_payment_value NUMBER,
        p_installments NUMBER DEFAULT 1
    );
    
    PROCEDURE update_order_status(
        p_order_id VARCHAR2,
        p_new_status VARCHAR2
    );
    
    PROCEDURE cancel_order(p_order_id VARCHAR2);
    
    -- Order functions
    FUNCTION get_order_total(p_order_id VARCHAR2) RETURN NUMBER;
    FUNCTION get_order_items_count(p_order_id VARCHAR2) RETURN NUMBER;
    FUNCTION get_orders_by_customer(p_customer_id VARCHAR2) RETURN t_order_summary_table PIPELINED;
    FUNCTION calculate_delivery_estimate(p_seller_zip NUMBER, p_customer_zip NUMBER) RETURN DATE;
    
END pkg_order_mgmt;
/

CREATE OR REPLACE PACKAGE BODY pkg_order_mgmt AS
    
    PROCEDURE create_order(
        p_customer_id VARCHAR2,
        p_order_id OUT VARCHAR2
    ) IS
        v_customer_exists NUMBER;
    BEGIN
        -- Verify customer exists
        SELECT COUNT(*)
        INTO v_customer_exists
        FROM customers
        WHERE customer_id = p_customer_id;
        
        IF v_customer_exists = 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'Customer not found');
        END IF;
        
        -- Generate order ID
        p_order_id := pkg_utilities.generate_order_id;
        
        -- Create order
        INSERT INTO orders (
            order_id,
            customer_id,
            order_status,
            order_purchase_timestamp
        ) VALUES (
            p_order_id,
            p_customer_id,
            'created',
            SYSTIMESTAMP
        );
        
        pkg_utilities.log_activity('ORDERS', 'INSERT', p_order_id);
        
    END create_order;
    
    PROCEDURE add_order_item(
        p_order_id VARCHAR2,
        p_product_id VARCHAR2,
        p_seller_id VARCHAR2,
        p_quantity NUMBER DEFAULT 1,
        p_price NUMBER,
        p_freight_value NUMBER DEFAULT 0
    ) IS
        v_item_id NUMBER;
        v_order_status VARCHAR2(14);
    BEGIN
        -- Check order status
        SELECT order_status
        INTO v_order_status
        FROM orders
        WHERE order_id = p_order_id;
        
        IF v_order_status NOT IN ('created', 'processing') THEN
            RAISE_APPLICATION_ERROR(-20005, 'Cannot add items to order in status: ' || v_order_status);
        END IF;
        
        -- Get next item ID for this order
        SELECT NVL(MAX(order_item_id), 0) + 1
        INTO v_item_id
        FROM order_items
        WHERE order_id = p_order_id;
        
        -- Add item (simulate multiple quantities as separate items)
        FOR i IN 1..p_quantity LOOP
            INSERT INTO order_items (
                order_id,
                order_item_id,
                product_id,
                seller_id,
                price,
                freight_value,
                shipping_limit_date
            ) VALUES (
                p_order_id,
                v_item_id + i - 1,
                p_product_id,
                p_seller_id,
                p_price,
                p_freight_value,
                SYSDATE + 7 -- 7 days shipping limit
            );
        END LOOP;
        
        pkg_utilities.log_activity('ORDER_ITEMS', 'INSERT', p_order_id);
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20006, 'Order not found');
    END add_order_item;
    
    PROCEDURE process_payment(
        p_order_id VARCHAR2,
        p_payment_type VARCHAR2,
        p_payment_value NUMBER,
        p_installments NUMBER DEFAULT 1
    ) IS
        v_payment_seq NUMBER;
        v_order_total NUMBER;
        v_payments_total NUMBER;
    BEGIN
        -- Validate installments
        IF p_installments > pkg_utilities.c_max_installments THEN
            RAISE_APPLICATION_ERROR(-20007, 'Maximum installments exceeded');
        END IF;
        
        -- Get next payment sequence
        SELECT NVL(MAX(payment_sequential), 0) + 1
        INTO v_payment_seq
        FROM order_payments
        WHERE order_id = p_order_id;
        
        -- Add payment
        INSERT INTO order_payments (
            order_id,
            payment_sequential,
            payment_type,
            payment_installments,
            payment_value
        ) VALUES (
            p_order_id,
            v_payment_seq,
            p_payment_type,
            p_installments,
            p_payment_value
        );
        
        -- Check if order is fully paid
        v_order_total := get_order_total(p_order_id);
        
        SELECT SUM(payment_value)
        INTO v_payments_total
        FROM order_payments
        WHERE order_id = p_order_id;
        
        IF v_payments_total >= v_order_total THEN
            UPDATE orders
            SET order_status = 'approved',
                order_approved_at = SYSTIMESTAMP
            WHERE order_id = p_order_id;
            
            pkg_utilities.send_notification(
                (SELECT customer_id FROM orders WHERE order_id = p_order_id),
                'Your order has been approved and is being processed.'
            );
        END IF;
        
        pkg_utilities.log_activity('ORDER_PAYMENTS', 'INSERT', p_order_id);
        
    END process_payment;
    
    PROCEDURE update_order_status(
        p_order_id VARCHAR2,
        p_new_status VARCHAR2
    ) IS
        v_customer_id VARCHAR2(35);
    BEGIN
        UPDATE orders
        SET order_status = p_new_status,
            order_delivered_customer_date = CASE 
                WHEN p_new_status = 'delivered' THEN SYSTIMESTAMP
                ELSE order_delivered_customer_date
            END
        WHERE order_id = p_order_id
        RETURNING customer_id INTO v_customer_id;
        
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20006, 'Order not found');
        END IF;
        
        -- Send notification for important status changes
        IF p_new_status IN ('shipped', 'delivered') THEN
            pkg_utilities.send_notification(
                v_customer_id,
                'Order status updated to: ' || p_new_status
            );
        END IF;
        
        pkg_utilities.log_activity('ORDERS', 'UPDATE_STATUS', p_order_id);
        
    END update_order_status;
    
    PROCEDURE cancel_order(p_order_id VARCHAR2) IS
        v_order_status VARCHAR2(14);
        v_customer_id VARCHAR2(35);
    BEGIN
        SELECT order_status, customer_id
        INTO v_order_status, v_customer_id
        FROM orders
        WHERE order_id = p_order_id;
        
        IF v_order_status IN ('shipped', 'delivered') THEN
            RAISE_APPLICATION_ERROR(-20008, 'Cannot cancel order in status: ' || v_order_status);
        END IF;
        
        UPDATE orders
        SET order_status = 'canceled'
        WHERE order_id = p_order_id;
        
        pkg_utilities.send_notification(v_customer_id, 'Your order has been canceled.');
        pkg_utilities.log_activity('ORDERS', 'CANCEL', p_order_id);
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20006, 'Order not found');
    END cancel_order;
    
    FUNCTION get_order_total(p_order_id VARCHAR2) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(price + freight_value), 0)
        INTO v_total
        FROM order_items
        WHERE order_id = p_order_id;
        
        RETURN v_total;
    END get_order_total;
    
    FUNCTION get_order_items_count(p_order_id VARCHAR2) RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM order_items
        WHERE order_id = p_order_id;
        
        RETURN v_count;
    END get_order_items_count;
    
    FUNCTION get_orders_by_customer(p_customer_id VARCHAR2) RETURN t_order_summary_table PIPELINED IS
        v_order t_order_summary;
    BEGIN
        FOR rec IN (
            SELECT o.order_id,
                   c.customer_first_name || ' ' || c.customer_last_name AS customer_name,
                   get_order_total(o.order_id) AS order_total,
                   o.order_status,
                   get_order_items_count(o.order_id) AS item_count
            FROM orders o
            JOIN customers c ON o.customer_id = c.customer_id
            WHERE o.customer_id = p_customer_id
            ORDER BY o.order_purchase_timestamp DESC
        ) LOOP
            v_order := t_order_summary(
                rec.order_id,
                rec.customer_name,
                rec.order_total,
                rec.order_status,
                rec.item_count
            );
            PIPE ROW(v_order);
        END LOOP;
        
        RETURN;
    END get_orders_by_customer;
    
    FUNCTION calculate_delivery_estimate(p_seller_zip NUMBER, p_customer_zip NUMBER) RETURN DATE IS
        v_distance NUMBER;
        v_days NUMBER;
    BEGIN
        -- Simplified distance calculation based on zip code difference
        v_distance := ABS(p_seller_zip - p_customer_zip);
        
        -- Estimate delivery days based on distance
        CASE
            WHEN v_distance < 1000 THEN v_days := 2;
            WHEN v_distance < 5000 THEN v_days := 5;
            WHEN v_distance < 10000 THEN v_days := 7;
            ELSE v_days := 10;
        END CASE;
        
        RETURN SYSDATE + v_days;
    END calculate_delivery_estimate;
    
END pkg_order_mgmt;
/

-- 7. ANALYTICS AND REPORTING PACKAGE
-- --------------------------------------------

CREATE OR REPLACE PACKAGE pkg_analytics AS
    
    -- Analytics functions
    FUNCTION get_monthly_sales_report(p_year NUMBER, p_month NUMBER) RETURN SYS_REFCURSOR;
    FUNCTION get_top_customers(p_limit NUMBER DEFAULT 10) RETURN SYS_REFCURSOR;
    
END pkg_analytics;
/

CREATE OR REPLACE PACKAGE BODY pkg_analytics AS
    
    FUNCTION get_monthly_sales_report(p_year NUMBER, p_month NUMBER) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
            SELECT 
                TO_CHAR(o.order_purchase_timestamp, 'DD') AS day_of_month,
                COUNT(DISTINCT o.order_id) AS total_orders,
                SUM(op.payment_value) AS total_revenue,
                COUNT(DISTINCT o.customer_id) AS unique_customers,
                AVG(op.payment_value) AS avg_order_value
            FROM orders o
            JOIN order_payments op ON o.order_id = op.order_id
            WHERE EXTRACT(YEAR FROM o.order_purchase_timestamp) = p_year
              AND EXTRACT(MONTH FROM o.order_purchase_timestamp) = p_month
              AND o.order_status != 'canceled'
            GROUP BY TO_CHAR(o.order_purchase_timestamp, 'DD')
            ORDER BY TO_CHAR(o.order_purchase_timestamp, 'DD');
            
        RETURN v_cursor;
    END get_monthly_sales_report;
    
    FUNCTION get_top_customers(p_limit NUMBER DEFAULT 10) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
            SELECT * FROM (
                SELECT 
                    c.customer_id,
                    c.customer_first_name || ' ' || c.customer_last_name AS customer_name,
                    c.customer_city,
                    c.customer_state,
                    COUNT(DISTINCT o.order_id) AS total_orders,
                    SUM(op.payment_value) AS total_spent,
                    AVG(op.payment_value) AS avg_order_value,
                    MAX(o.order_purchase_timestamp) AS last_order_date
                FROM customers c
                JOIN orders o ON c.customer_id = o.customer_id
                JOIN order_payments op ON o.order_id = op.order_id
                WHERE o.order_status != 'canceled'
                GROUP BY c.customer_id, c.customer_first_name, c.customer_last_name, 
                         c.customer_city, c.customer_state
                ORDER BY SUM(op.payment_value) DESC
            )
            WHERE ROWNUM <= p_limit;
            
        RETURN v_cursor;
    END get_top_customers;
end;
/