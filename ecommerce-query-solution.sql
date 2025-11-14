-- Question 1: Total Sales Revenue by Product
SELECT
  products.id AS product_id,
  products.name AS product_name,
  SUM(oi.quantity * oi.price), 0) AS revenue
FROM products
LEFT JOIN order_items oi ON oi.product_id = products.id
GROUP BY products.id, products.name
ORDER BY revenue DESC;

-- Question 2: Top Customers by Spending
SELECT
  customers.id AS customer_id,
  customers.name AS customer_name,
   FORMAT(SUM(oi.quantity * oi.price), 2) AS total_spending
FROM customers
JOIN orders ON orders.customer_id = customers.id
JOIN order_items oi ON oi.order_id = orders.id
GROUP BY customers.id, customers.name
ORDER BY total_spending DESC
LIMIT 5;

-- Question 3: Average Order Value per Customer
-- Stored first temporary order_total_details based on order & cust. then use it into the main query.
WITH ord_totals_cte AS (
  SELECT
    orders.id AS order_id,
    orders.customer_id,
    SUM(oi.quantity * oi.price) AS order_total
  FROM orders
  JOIN order_items oi ON oi.order_id = orders.id
  GROUP BY orders.customer_id
)
SELECT
  customers.id AS customer_id,
  customers.name,
  FORMAT(AVG(order_total), 2) AS avg_ord_val
FROM customers
JOIN ord_totals_cte ot ON customers.id = ot.customer_id
GROUP BY customers.id, customers.name
ORDER BY avg_ord_val DESC;

-- Question 4: Recent Orders
SELECT
  orders.id AS order_id,
  customers.name AS customer_name,
  orders.order_date,
  orders.status
FROM orders
JOIN customers ON orders.customer_id = customers.id
WHERE orders.order_date >= NOW() - INTERVAL 30 DAY
ORDER BY orders.order_date DESC;

-- Question 5: Running Total of Customer Spending
WITH order_totals AS (
  SELECT
    orders.id AS order_id,
    orders.customer_id,
    orders.order_date,
    SUM(oi.quantity * oi.price) AS order_total
  FROM orders
  JOIN order_items oi ON orders.id = oi.order_id
  GROUP BY orders.id, orders.customer_id, orders.order_date
)
SELECT
  customer_id,
  order_id,
  order_date,
  FORMAT(order_total, 2) AS order_total
FROM order_totals
ORDER BY customer_id, order_date;

-- Question 6: Product Review Summary
SELECT
  products.id AS product_id,
  products.name AS product_name,
  FORMAT(AVG(reviews.rating), 0) AS avg_rating,
  COUNT(reviews.id) AS total_reviews
FROM products
LEFT JOIN reviews ON products.id = reviews.product_id
GROUP BY products.id
ORDER BY avg_rating DESC, total_reviews DESC;

-- Question 7: Customers Without Orders
SELECT
  customers.id AS customer_id,
  customers.name AS customer_name
FROM customers
LEFT JOIN orders ON customers.id = orders.customer_id
WHERE orders.id IS NULL;

-- Question 8: Update Last Purchased Date
-- get p-id and order_date from order_items and orders to update products table
UPDATE products
LEFT JOIN (
  SELECT
    oi.product_id,
    MAX(orders.order_date) AS last_order_date
  FROM order_items oi
  JOIN orders ON orders.id = oi.order_id
  GROUP BY oi.product_id
) latest ON products.id = latest.product_id
SET products.last_purchased = latest.last_order_date;

-- Question 9: Transaction Scenario
START TRANSACTION;
SET @customer_id = 1;
SET @product_id = 2;
SET @qty = 3;

-- check the stock from product table for commit or rollback Transaction
SELECT stock INTO @current_stock FROM products WHERE id = @product_id FOR UPDATE;

IF @current_stock >= @qty THEN
    INSERT INTO orders (customer_id, order_date, status)
    VALUES (@customer_id, NOW(), 'placed');

    INSERT INTO order_items (order_id, product_id, quantity, price)
    SELECT @order_id, id, @qty, price FROM products WHERE id = @product_id;

    UPDATE products SET stock = stock - @qty, last_purchased = NOW() WHERE id = @product_id;
    COMMIT;
ELSE
    ROLLBACK;
END IF;

-- Question 10: Query Optimization and Indexing (Short Answer
Q2: Query::-
A1: EXPLAIN SELECT
  customers.id AS customer_id,
  customers.name AS customer_name,
  FORMAT(SUM(oi.quantity * oi.price), 2) AS total_spending
FROM customers
JOIN orders ON orders.customer_id = customers.id
JOIN order_items oi ON oi.order_id = orders.id
GROUP BY customers.id, customers.name
ORDER BY total_spending DESC
LIMIT 5;
 - EXPLAIN used to see how joins the customers, orders, and order_items tables, check which indexes are used, and how many rows are scanned.

A2: To optimize, Create indexes on foreign key columns to speed up joins. Select only necessary columns instead of using SELECT * to reduce data load.

-- Question 11: Query Optimization Challenge
SELECT
  customers.id AS customer_id,
  customers.name,
  SUM(oi.quantity * oi.price) AS total_spent
FROM customers
JOIN orders ON orders.customer_id = customers.id
JOIN order_items oi ON oi.order_id = orders.id
GROUP BY customers.id, customers.name
ORDER BY total_spent DESC;