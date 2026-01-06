
-- Basic SELECT & Filtering

-- ORDER BY, DISTINCT, LIMIT

-- Built-in Functions

-- Aggregations & GROUP BY

-- Join Types (Inner, Outer, Self, Cross)

-- Subqueries & Real-world logic


------------------------------------------------------

-- CHECK AND COUNT ABOUT DATASET

select count(*) from CUSTOMERS;
select count(*) from GEOLOCATION;
select count(*) from orders;
select count(*) from ORDER_ITEMS;
select count(*) from ORDER_REVIEWS;
select count(*) from sellers;
select count(*) from order_payments ;

select * from order_payments ;
select * from order_items ;
select * from customers;
select * from order_reviews ;
select * from product_category_name_translation ;

select customer_first_name, 
       customer_email, 
       CUSTOMER_PHONE_NUMBER from customers where rownum <= 200;
       
select geolocation_zip_code_prefix,geolocation_lat,geolocation_lng,geolocation_city,geolocation_state from geolocation;

------------------------------------------------------------------

-- I. Basic SELECT & Filtering (1–15)

-- 1. List all customers' names and emails.
select customer_first_name || ' '|| customer_last_name, customer_email from customers ;
select count(*) from customers;

-- 2. Find all sellers located in ZIP code 35530.
select seller_id, seller_zip_code_prefix from sellers where SELLER_ZIP_CODE_PREFIX = 35530;

-- 3. Show all products with more than 5 photos.
select product_category_name, product_photos_qty from products where product_photos_qty > 5 
; 
-- fetch first 20 rows only;

-- 4. Get details of orders placed on or after Jan 1, 2018.
select * from orders
where to_timestamp('2018-01-01', 'yyyy-mm-dd') <= 
order_purchase_timestamp;
-- to_timestamp(order_purchase_timestamp, 'dd/mm/yy HH24:MI:SS.FF');


-- 5. List customers whose names start with 'A'.
select customer_first_name || ' '|| customer_last_name as "Full Name" from customers where customer_first_name like 'A%';

-- 6. Fetch all reviews with ratings 5 or 1 (perfect or worst).
select * from order_reviews where review_score in (1,5);

-- alternative
select e.review_comment_title,decode(review_score,5,'Perfect',0,'Worst') as Review from order_reviews e where review_score in (1,5) and review_comment_title is not null;


-- 7. Display product with sample photos more then 10.
select product_id, product_category_name from products where product_photos_qty >10;

-- 8. Get order items with price greater than 100 and less than 500.
select * from order_items where price between 100 and 500; 


-- 9. Show all unique payment types.
select distinct payment_type from order_payments;

-- 10. Find customers where phone number is missing (null).
select * from customers where customer_phone_number is null;

-- 11. Get customers from cities starting with 'sao'.
select * from customers where customer_city like 'sao%';

-- 12. Identify leads_closed created in the first quarter of the year.
select l.*, extract ( MONTH from to_timestamp(won_date, 'dd/mm/yy HH24:MI:SS.FF')) from leads_closed l where extract ( MONTH from to_timestamp(won_date, 'dd/mm/yy HH24:MI:SS.FF')) in (1,2,3,4);
-- select * from leads_closed where to_char(won_date, 'Q') in (1,2,3,4);

-- 13. Find geolocation records with latitude above -10.
select * from GEOLOCATION where geolocation_lat > -10 ;

-- 14. Find products where any dimension is 0.
select * from PRODUCTS where product_length_cm+product_height_cm+product_width_cm = 0 ;

-- 15. Fetch orders with delivery time between 5 and 10 days.
select o.*,
((order_delivered_customer_date - order_purchase_timestamp)) as Delivery_Days
 from ORDERS o 
where EXTRACT (DAY FROM (order_delivered_customer_date - order_purchase_timestamp) ) BETWEEN 5 and 10 ; 

-- ALTERNATIVES..
-- where (trunc(order_delivered_customer_date) - trunc(order_purchase_timestamp)) BETWEEN 5 and 10 ; 
-- where (CAST(order_delivered_customer_date as DATE) - CAST(order_purchase_timestamp as DATE)) BETWEEN 5 and 10 ; 


-- ---

-- II. ORDER BY, LIMIT, DISTINCT (16–25)

-- 16. List the top 10 most recent orders.
select * from (select * from orders order by order_purchase_timestamp DESC) where rownum<=10;

-- ALTERNATIVE
-- select * from (select o.*, row_number() over(order by order_purchase_timestamp DESC) as topn from orders o) where topn<=10;

-- 17. Get first 5 products sorted by weight (ascending).
select * from PRODUCTS order by product_weight_g FETCH first 5 rows only;

-- 18. List all distinct customer ZIP code prefixes.
select distinct customer_zip_code_prefix from customers;

-- 19. Show sellers sorted by city (A–Z) and then state (Z–A).
select * from sellers order by seller_city,seller_state;

-- 20. Order products by length in descending order.
select * from PRODUCTS order by product_length_cm desc;

-- 21. Display customers ordered by email domain.
-- select distinct customer_email from customers;

select substr(customer_email, instr(customer_email, '@') + 1) as domain, c.* from customers c order by domain;

-- select regexp_substr(customer_email, '@(.+)$', 1, 1, NULL, 1) AS domain, 
    -- c.* from customers c order by domain;


-- 22. List distinct seller cities sorted alphabetically.
select DISTINCT seller_city from sellers order by seller_city;

-- 23. Show products sorted by number of photos, then price.
select p.* , oi.price
from products p join order_items oi 
on p.product_id = oi.product_id
order by p.product_photos_qty, oi.price;

-- 24. List customer IDs with unique city names.
select distinct customer_city, customer_id from customers ;

-- 25. Fetch first 20 rows from the products table.
select * from products fetch first 20 rows only ;

-- ---

-- III. Built-in Functions (26–35)

-- 26. Show product name and its length using LENGTH().
select product_category_name, length(product_category_name) from products;

-- 27. Display order date and day of the week using TO_CHAR().
select order_purchase_timestamp, to_char(order_purchase_timestamp, 'Day') from orders;

-- 28. Format order timestamp to “DD-Mon-YYYY HH24:MI:SSxFF”.
select order_purchase_timestamp, to_char(order_purchase_timestamp, 'DD-Mon-YYYY HH24:MI:SSxFF') from orders;

-- 29. Get average payment value across all orders.
select avg(payment_value) from order_payments;

-- 30. Count total number of orders.
select count(*) from orders;

-- 31. Find highest and lowest product weight.
select max(product_weight_g) "highest(in grams)", min(product_weight_g) lowest from products;

-- 32. Calculate difference in days between order_approved_at and delivered_date.
select o.*,
((order_delivered_customer_date - order_approved_at)) as Days
 from ORDERS o;

-- 33. Round product weight to nearest integer.
select round(product_weight_g) weights from products;

-- 34. Concatenate seller city and state with hyphen.
select seller_city||'-'||seller_state from sellers;

-- 35. Use NVL to replace null review messages with default text.
select nvl(review_comment_title, 'kuch to hai Review') as review_comment_title, ro.*  from order_reviews ro;



-- ---

-- IV. Aggregates & GROUP BY Filtering (36–45)

-- 36. Count how many products each category has.
select product_category_name, count(*) product_count from products group by product_category_name;

-- 37. Find the number of sellers in each city.
select seller_city, count(*) no_of_sellers from sellers group by seller_city;

-- 38. Get number of customers per ZIP code (only ZIPs with >10 customers).
select customer_zip_code_prefix, count(*) as no_of_customers from customers group by customer_zip_code_prefix 
having count(*) > 10;

-- 39. Display total number of leads in leads_closed per seller.
select seller_id , count(*) as QUALIFIED from leads_closed group by seller_id;

-- 40. Find the minimum and maximum freight value per seller.
select seller_id, max(freight_value), min(freight_value), count(order_id) as out_of
from sellers left join order_items
using(seller_id)
group by seller_id;

-- select count(distinct seller_id) from order_items;

-- 41. Top 10 zip codes with the most customers.
select * from (
    select customer_zip_code_prefix , count(*) Most_Customers 
    from customers 
    group by customer_zip_code_prefix 
    order by Most_Customers desc
) 
where rownum <= 10;

-- ALTERNATIVE
select * from
    (select customer_zip_code_prefix,
    count(*) as most_customers,
    row_number() over(order by count(*) desc) as rnk
    from customers 
    group by customer_zip_code_prefix
)
where rnk <=10; 

-- 42. Average review score per seller.
select seller_id, round(avg(review_score),2) Avg_review_score
from order_reviews join order_items 
using (order_id) 
group by seller_id;
-- order by 2 desc;

-- 43. Total revenue per payment type.
select payment_type, sum(payment_value) as Total from order_payments
group by payment_type 
order by 2 desc;

-- select * from (
--     select payment_type, 
--     -- ERROR , CAN'T NEST ANOTHER aggregate inside over()
--     sum(payment_value) over(order by sum(payment_value)) 
--     from order_payments
--     group by payment_type 
-- );

-- 44. Average number of items per order.
select order_id, avg(order_item_id) Avg_no_of_items
from order_items
group by order_id
-- having avg(order_item_id) <> 1 
order by 2 DESC;

-- 45. Most reviewed product category.
select order_id, count(review_id) -- or * == review_id
from order_reviews
group by order_id 
order by 2 desc;


-- ---

-- V. Joins (Inner + Outer + Self + Cross) (46–57)

-- 46. Get customer names and the number of orders they placed.
select customer_id, customer_first_name , count(order_id) No_of_orders
from customers left join orders using(customer_id)
group by customer_id, customer_first_name
-- having count(*) > 1;
order by No_of_orders desc;

-- 47. Show each order and its total payment value.
select customer_id, order_id, order_status, payment_value 
from orders join order_payments 
using (order_id);

-- 48. Display product name and seller location for each item sold.
select seller_id, seller_city, product_category_name_english from products
join order_items using (product_id) 
join product_category_name_translation using (product_category_name)
join sellers using(seller_id);

-- alternative
select s.seller_id, s.seller_city, pc.product_category_name_english 
from products p
join order_items oi on (oi.product_id = p.product_id) 
join product_category_name_translation pc on (pc.product_category_name = p.product_category_name)
join sellers s on (s.seller_id = oi.seller_id) ;

-- 49. List all reviews with customer name and order date.
select customer_first_name, order_purchase_timestamp as order_date, review_comment_title
from order_reviews  
join orders using (order_id)
join customers using(customer_id)
where review_comment_title is not null;

-- 50. Show order details along with product name and category.

select order_id, order_purchase_timestamp as order_date, product_category_name_english
from orders 
join order_items using (order_id) 
join products using (product_id) 
join product_category_name_translation using (product_category_name) ;

-- 51. Find all products and their categories (including null category).
select product_id, product_category_name, product_category_name_english 
from products
join product_category_name_translation using (product_category_name) ;
-- where product_category_name is null;

-- 52. List all customers and their orders (even those without orders).
select customer_id, order_id 
from customers 
LEFT join orders using (customer_id);

select *
from customers 
LEFT join orders using (customer_id);
-- where customer_id is null;

-- 53. Show all orders and their reviews (even if not reviewed).
select order_id, review_id, review_comment_title 
from ORDERS
LEFT JOIN order_reviews using(order_id );

-- 54. Get all sellers and closed leads (including sellers with no leads).
select seller_id, mql_id
from leads_closed
RIGHT JOIN sellers 
using(seller_id);

-- alternative
select s.seller_id, cl.* 
from leads_closed cl 
RIGHT JOIN sellers s
on (s.seller_id = cl.seller_id);

-- 55. List all customers and thier total spends (including zero spends).
select customer_id, sum(payment_value), count(*)
from CUSTOMERS 
LEFT join orders using (customer_id)
LEFT join order_payments using (order_id) 
GROUP by customer_id ; 

-- 56. Find sellers located in the same city as another seller (self join).
select s1.seller_city Seller_City,s1.seller_zip_code_prefix ZipCode, s1.seller_id as seller_1, s2.seller_id as seller_2
from sellers s1 
join sellers s2 
on s1.seller_city = s2.seller_city and s1.seller_zip_code_prefix = s2.seller_zip_code_prefix;

-- alternative question, (total sellers in same city wise)
select seller_city, seller_zip_code_prefix ZipCode, count(*) Total_Sellers
from sellers 
Group by seller_city,seller_zip_code_prefix
order by 3 desc;

-- 57. Average time of delivery for all products that customer orders.
select customer_id , avg(extract(day from delivery_time)) from (
    select customer_id, 
    order_delivered_customer_date-order_purchase_timestamp as delivery_time
    from customers 
    join orders using (customer_id)
)
group by customer_id;


-- ---

-- VI. Subqueries & Advanced Selection (58–68)

-- 58. List orders where payment is above average (subquery).
select order_id, payment_value from order_payments where payment_value >= (
    select avg(payment_value) from order_payments
);

-- 59. Find customers who never placed an order (NOT EXISTS).
select * from customers c where not exists (
    select 1 from orders where orders.customer_id = c.customer_id
);

-- 60. Display top 3 cities with most sellers (using ROWNUM or analytic function).
select * from (
    select seller_city, count(seller_id) 
    from sellers group by seller_city order by 2 desc
) where rownum < 4;

-- alternative
select * from(
    SELECT seller_city , count(seller_id), row_number() over(order by count(seller_id) desc) rnk
    from sellers 
    group by seller_city
) where rnk <= 3 ;


-- 61. Find top 3 customers based on number of orders (ORDER BY + subquery).
select * from (
    select customer_id, count(order_id) no_of_orders, 
    row_number() over(order by count(order_id) desc) rnk
    from orders group by customer_id
) where rnk <= 3;

-- 62. Show total revenue per seller using only active sellers.
select seller_id, sum(payment_value) Revenue
from order_items , order_payments
where (order_payments.order_id = order_items.order_id)
group by seller_id order by 2 desc;


select seller_id, sum(payment_value) Revenue 
from order_items 
join order_payments using (order_id)
group by seller_id order by 2 desc;

-- 63. Each customer’s highest payment order.
select o.customer_id, payment_value
from orders o
join order_payments op using(order_id)
where payment_value = (select max(payment_value) 
                        from orders 
                        join order_payments using(order_id)
                        where customer_id = o.customer_id);

-- 64. Count number of sellers per product using a subquery.
-- select product_id, product_category_name, (
--     select count(distinct seller_id) 
--         from order_items oi,products p 
--         where oi.product_id = p.product_id
--     ) as seller_counts
--     from PRODUCTS
--     order by 3 desc,2;

select product_id, product_category_name, count(distinct seller_id) seller_count
from products
join order_items using(product_id)
group by product_id,product_category_name
order by 3,2 ;

-- 65. Find customers who ordered more than 5 times.
select customer_id, customer_first_name, count(order_id) o_count 
from customers
join orders using(customer_id)
group by customer_id, customer_first_name
order by o_count desc;

-- 66. List all products that have never been sold (LEFT JOIN + WHERE IS NULL).
select product_id ,product_category_name
from products
left join order_items using(product_id)
where order_items.order_id is null;

-- 67. Show all customers who have placed orders in the last month (subquery).
select customer_id, order_purchase_timestamp
from orders
right join customers using (customer_id)
where add_months(trunc(order_purchase_timestamp),-1) > to_char(sysdate,'mm')
;
-- 68. Find all products that have been sold but have no reviews (INNER JOIN + WHERE IS NULL).
select product_id, order_id, review_id
from ORDER_REVIEWS 
inner join order_items using(order_id);

-- rollback;


