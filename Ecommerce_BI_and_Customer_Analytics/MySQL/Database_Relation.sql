use ecommerce;
alter table customers add primary key(customer_id);
alter table orders add primary key(order_id);
alter table orders_items add primary key(order_id,order_item_id);
alter table payments add primary key(order_id,payment_sequential);
alter table reviews add primary key(review_id,order_id);
alter table products add primary key(product_id);
alter table sellers add primary key(seller_id);
alter table translation add primary key(product_category_name);


-- 1. Orders → Customers
ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

-- 2. Order Items → Orders
ALTER TABLE orders_items
ADD CONSTRAINT fk_items_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

-- 3. Order Items → Products
ALTER TABLE orders_items
ADD CONSTRAINT fk_items_products
FOREIGN KEY (product_id)
REFERENCES products(product_id);

-- 4. Order Items → Sellers
ALTER TABLE orders_items
ADD CONSTRAINT fk_items_sellers
FOREIGN KEY (seller_id)
REFERENCES sellers(seller_id);

-- 5. Payments → Orders
ALTER TABLE payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

-- 6. Reviews → Orders
ALTER TABLE reviews
ADD CONSTRAINT fk_reviews_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);
