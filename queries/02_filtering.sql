-- 3-кезең. Әр сұраныс жеке орындалады; ақша бірлігі KZT.
-- Сүзу және шығару: 8 сұраныс.
-- С1. Алматыдағы белсенді филиалдар.
SELECT b.branch_name, b.address FROM branches b INNER JOIN cities c ON c.city_id=b.city_id WHERE c.city_name='Алматы' AND b.status='active' ORDER BY b.branch_name;
-- С2. Таңдалған қалалардағы ірі филиалдар.
SELECT DISTINCT c.city_name, b.branch_name FROM cities c INNER JOIN branches b ON b.city_id=c.city_id WHERE c.city_name IN ('Астана','Шымкент','Қарағанды') AND b.opened_on BETWEEN '2020-01-01' AND '2025-12-31' ORDER BY c.city_name,b.branch_name;
-- С3. Баға және санат бойынша көп шартты сүзу.
SELECT product_name,current_price_kzt FROM products WHERE current_price_kzt BETWEEN 2500 AND 6000 AND category_id IN (1,2,3) AND NOT product_name LIKE '%8' ORDER BY current_price_kzt DESC LIMIT 10;
-- С4. Алтын клиенттер.
SELECT customer_id,first_name,last_name FROM customers WHERE loyalty_tier='gold' AND (first_name LIKE 'А%' OR last_name LIKE 'А%') ORDER BY customer_id LIMIT 20;
-- С5. Қоймадағы төмен қалдық.
SELECT warehouse_id,product_id,quantity_on_hand,reorder_level FROM warehouse_stock WHERE quantity_on_hand < reorder_level OR quantity_on_hand=0 ORDER BY quantity_on_hand LIMIT 20;
-- С6. Белгілі мерзімдегі төленген тапсырыстар.
SELECT o.order_code,o.ordered_on,p.amount_kzt FROM orders o INNER JOIN payments p ON p.order_id=o.order_id WHERE o.status='completed' AND p.status='paid' AND o.ordered_on BETWEEN '2026-03-01' AND '2026-05-31' ORDER BY o.ordered_on LIMIT 20;
-- С7. Қайта сатуға жарамсыз қайтарымдар.
SELECT ri.return_item_id,ri.refund_amount_kzt FROM return_items ri WHERE NOT ri.is_resellable AND ri.refund_amount_kzt>3000 ORDER BY ri.refund_amount_kzt DESC LIMIT 20;
-- С8. Онлайн тапсырыстар.
SELECT order_code,ordered_on FROM orders WHERE channel='online' AND status IN ('completed','pending') ORDER BY ordered_on DESC LIMIT 20;

