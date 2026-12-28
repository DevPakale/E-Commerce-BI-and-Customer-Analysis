USE ecommerce;

-- 1. Customers
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/customers_cleaned.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 2. Geolocation
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/geolocation_cleaned.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 3. Orders
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/orders_cleaned.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    @purchase,
    @approved,
    @carrier,
    @delivered,
    @estimated
)
SET
    order_purchase_timestamp = NULLIF(NULLIF(TRIM(@purchase), ''), 'NaN'),
    order_approved_at = NULLIF(NULLIF(TRIM(@approved), ''), 'NaN'),
    order_delivered_carrier_date = NULLIF(NULLIF(TRIM(@carrier), ''), 'NaN'),
    order_delivered_customer_date = NULLIF(NULLIF(TRIM(@delivered), ''), 'NaN'),
    order_estimated_delivery_date = NULLIF(NULLIF(TRIM(@estimated), ''), 'NaN');


-- 4. Order Items
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/orders_items_cleaned.csv'
INTO TABLE orders_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 5. Payments
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/payments_cleaned.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 6. Reviews
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/reviews_cleaned.csv'
INTO TABLE reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    @title,
    @message,
    @creation,
    @answer
)
SET
    review_comment_title = NULLIF(NULLIF(TRIM(@title), ''), 'NaN'),
    review_comment_message = NULLIF(NULLIF(TRIM(@message), ''), 'NaN'),
    review_creation_date = NULLIF(NULLIF(TRIM(@creation), ''), 'NaN'),
    review_answer_timestamp = NULLIF(NULLIF(TRIM(@answer), ''), 'NaN');


-- 7. Products
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/products_cleaned.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_id,
    @category,
    @name_length,
    @description_length,
    @photos_qty,
    @weight,
    @length,
    @height,
    @width
)
SET
    product_category_name = NULLIF(NULLIF(TRIM(@category), ''), 'NaN'),
    product_name_lenght = NULLIF(NULLIF(TRIM(@name_length), ''), 'NaN'),
    product_description_lenght = NULLIF(NULLIF(TRIM(@description_length), ''), 'NaN'),
    product_photos_qty = NULLIF(NULLIF(TRIM(@photos_qty), ''), 'NaN'),
    product_weight_g = NULLIF(NULLIF(TRIM(@weight), ''), 'NaN'),
    product_length_cm = NULLIF(NULLIF(TRIM(@length), ''), 'NaN'),
    product_height_cm = NULLIF(NULLIF(TRIM(@height), ''), 'NaN'),
    product_width_cm = NULLIF(NULLIF(TRIM(@width), ''), 'NaN');


-- 8. Sellers
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/sellers_cleaned.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 9. Translation
LOAD DATA LOCAL INFILE
'E:/Project/Ecommerce BI and Customer Analytics/Data/Cleaned/translation_cleaned.csv'
INTO TABLE translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;