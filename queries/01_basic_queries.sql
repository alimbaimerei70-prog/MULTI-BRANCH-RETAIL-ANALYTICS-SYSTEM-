-- Негізгі сұрыптау, бүркеншік атаулар және шектеу.
SELECT city_id, city_name AS city, region_name AS region FROM cities ORDER BY city_name LIMIT 10;
SELECT branch_id, branch_name, opened_on FROM branches ORDER BY opened_on, branch_id LIMIT 20;
SELECT product_id, product_name, current_price_kzt AS price_kzt FROM products ORDER BY current_price_kzt DESC LIMIT 15;
SELECT customer_id, first_name, last_name FROM customers ORDER BY registered_on DESC LIMIT 10;
SELECT order_id, order_code, ordered_on, status FROM orders ORDER BY ordered_on DESC, order_id DESC LIMIT 20;
