-- Байланыстар: 8 сұраныс, оның ішінде көп кестелі мысалдар және UNION арқылы толық біріктіру.
-- Б1. INNER JOIN: филиал және қала.
SELECT b.branch_name,c.city_name FROM branches b INNER JOIN cities c ON c.city_id=b.city_id ORDER BY b.branch_id;
-- Б2. LEFT JOIN: барлық клиент және мекенжай.
SELECT c.customer_id,a.street_address FROM customers c LEFT JOIN customer_addresses a ON a.customer_id=c.customer_id ORDER BY c.customer_id;
-- Б3. RIGHT JOIN: барлық тауар және қор.
SELECT p.product_id,s.quantity_on_hand FROM warehouse_stock s RIGHT JOIN products p ON p.product_id=s.product_id ORDER BY p.product_id LIMIT 30;
-- Б4. Толық сыртқы біріктірудің оқу үлгісі.
SELECT c.customer_id,a.address_id FROM customers c LEFT JOIN customer_addresses a ON a.customer_id=c.customer_id
UNION
SELECT c.customer_id,a.address_id FROM customers c RIGHT JOIN customer_addresses a ON a.customer_id=c.customer_id ORDER BY customer_id,address_id;
-- Б5. Үш кесте: сатушы, тапсырыс, филиал.
SELECT e.employee_id,e.first_name,b.branch_name,o.order_code FROM employees e INNER JOIN orders o ON o.employee_id=e.employee_id INNER JOIN branches b ON b.branch_id=o.branch_id ORDER BY o.order_id LIMIT 30;
-- Б6. Төрт кесте: тапсырыс жолы, тауар, санат, бренд.
SELECT oi.order_item_id,p.product_name,c.category_name,b.brand_name FROM order_items oi INNER JOIN products p ON p.product_id=oi.product_id INNER JOIN categories c ON c.category_id=p.category_id INNER JOIN brands b ON b.brand_id=p.brand_id ORDER BY oi.order_item_id LIMIT 30;
-- Б7. Қайтарымның тауарлық ізі.
SELECT r.return_code,o.order_code,p.product_name,ri.quantity FROM returns r INNER JOIN orders o ON o.order_id=r.order_id INNER JOIN return_items ri ON ri.return_id=r.return_id INNER JOIN order_items oi ON oi.order_item_id=ri.order_item_id INNER JOIN products p ON p.product_id=oi.product_id ORDER BY r.return_id LIMIT 30;
-- Б8. Жеткізілім және клиент мекенжайы.
SELECT d.tracking_code,c.first_name,a.street_address FROM deliveries d INNER JOIN orders o ON o.order_id=d.order_id INNER JOIN customers c ON c.customer_id=o.customer_id INNER JOIN customer_addresses a ON a.address_id=d.address_id ORDER BY d.delivery_id LIMIT 30;

