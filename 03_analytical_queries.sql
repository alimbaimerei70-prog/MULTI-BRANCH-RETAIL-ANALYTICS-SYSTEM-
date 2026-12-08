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

-- Жалпы агрегаттау: 5 сұраныс.
-- А1. Тапсырыс саны.
SELECT COUNT(*) AS order_count FROM orders;
-- А2. Төленген сома.
SELECT SUM(amount_kzt) AS paid_kzt FROM payments WHERE status='paid';
-- А3. Орташа тауар бағасы.
SELECT AVG(current_price_kzt) AS average_price_kzt FROM products;
-- А4. Ең аз шығын.
SELECT MIN(amount_kzt) AS minimum_expense_kzt FROM expenses;
-- А5. Ең көп шығын.
SELECT MAX(amount_kzt) AS maximum_expense_kzt FROM expenses;

-- Топтау: 5 сұраныс.
-- Т1. Қалалардағы филиал саны.
SELECT city_id,COUNT(*) AS branch_count FROM branches GROUP BY city_id ORDER BY city_id;
-- Т2. Тапсырыс мәртебелері.
SELECT status,COUNT(*) AS order_count FROM orders GROUP BY status ORDER BY status;
-- Т3. Өнім санаты бойынша орташа баға.
SELECT category_id,AVG(current_price_kzt) AS average_price_kzt FROM products GROUP BY category_id ORDER BY category_id;
-- Т4. Филиал шығындары.
SELECT branch_id,SUM(amount_kzt) AS expense_kzt FROM expenses GROUP BY branch_id ORDER BY branch_id;
-- Т5. Төлем тәсілдері.
SELECT payment_method,COUNT(*) AS payment_count FROM payments GROUP BY payment_method ORDER BY payment_method;

-- WHERE + GROUP BY + HAVING: 5 сұраныс.
-- Ш1. Аяқталған тапсырысы көп филиалдар.
SELECT branch_id,COUNT(*) AS completed_count FROM orders WHERE status='completed' GROUP BY branch_id HAVING COUNT(*)>=10 ORDER BY completed_count DESC;
-- Ш2. Бағасы жоғары санаттар.
SELECT category_id,AVG(current_price_kzt) AS average_price_kzt FROM products WHERE current_price_kzt>=3000 GROUP BY category_id HAVING AVG(current_price_kzt)>4000 ORDER BY average_price_kzt DESC;
-- Ш3. Қымбат шығыны бар филиалдар.
SELECT branch_id,SUM(amount_kzt) AS expense_kzt FROM expenses WHERE expense_type='Жалдау' GROUP BY branch_id HAVING SUM(amount_kzt)>20000 ORDER BY expense_kzt DESC;
-- Ш4. Қайтарымы көп тапсырыстардың филиалдары.
SELECT o.branch_id,COUNT(*) AS return_count FROM returns r INNER JOIN orders o ON o.order_id=r.order_id WHERE r.status='approved' GROUP BY o.branch_id HAVING COUNT(*)>=10 ORDER BY return_count DESC;
-- Ш5. Жоғары бағалы сатылымы көп қызметкерлер.
SELECT o.employee_id,COUNT(*) AS item_count FROM orders o INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND oi.unit_price_kzt>=3000 GROUP BY o.employee_id HAVING COUNT(*)>=2 ORDER BY item_count DESC;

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

-- Шартты жіктеу: 4 сұраныс.
-- К1. Клиент деңгейі.
SELECT customer_id,CASE WHEN loyalty_tier='gold' THEN 'Жоғары' WHEN loyalty_tier='silver' THEN 'Орта' ELSE 'Бастапқы' END AS segment FROM customers ORDER BY customer_id LIMIT 30;
-- К2. Қалдық жағдайы.
SELECT stock_id,CASE WHEN quantity_on_hand<reorder_level THEN 'Толықтыру керек' ELSE 'Жеткілікті' END AS stock_state FROM warehouse_stock ORDER BY stock_id LIMIT 30;
-- К3. Қайтарым сапасы.
SELECT return_item_id,CASE WHEN is_resellable THEN 'Қайта сатылады' ELSE 'Шығын болып қалады' END AS return_state FROM return_items ORDER BY return_item_id LIMIT 30;
-- К4. Пайда маржасы.
SELECT product_id,CASE WHEN current_price_kzt-current_cost_kzt>=2000 THEN 'Жоғары' WHEN current_price_kzt-current_cost_kzt>=1000 THEN 'Орта' ELSE 'Төмен' END AS margin_band FROM products ORDER BY product_id LIMIT 30;

-- CASE 25: әр компонент филиал ішінде бөлек жиналады. Тек аяқталған әрі төленген тапсырыстар.
-- Қайтарылған бірліктің тарихи құны order_items жолынан алынады; жарамсыз қайтарым құны кері жазылмайды.
SELECT x.branch_id,x.branch_name,x.sales_kzt,x.refund_kzt,x.sold_cost_kzt,x.resellable_cost_kzt,x.expense_kzt,
 x.sales_kzt-x.refund_kzt-x.sold_cost_kzt+x.resellable_cost_kzt-x.expense_kzt AS profit_kzt
FROM (SELECT b.branch_id,b.branch_name,
 CASE WHEN s.sales_kzt IS NULL THEN 0 ELSE s.sales_kzt END AS sales_kzt,
 CASE WHEN r.refund_kzt IS NULL THEN 0 ELSE r.refund_kzt END AS refund_kzt,
 CASE WHEN c.cost_kzt IS NULL THEN 0 ELSE c.cost_kzt END AS sold_cost_kzt,
 CASE WHEN rc.resellable_cost_kzt IS NULL THEN 0 ELSE rc.resellable_cost_kzt END AS resellable_cost_kzt,
 CASE WHEN e.expense_kzt IS NULL THEN 0 ELSE e.expense_kzt END AS expense_kzt
FROM branches b
LEFT JOIN (SELECT o.branch_id,SUM(oi.quantity*oi.unit_price_kzt-oi.discount_amount_kzt) AS sales_kzt FROM orders o INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND p.status='paid' GROUP BY o.branch_id) s ON s.branch_id=b.branch_id
LEFT JOIN (SELECT o.branch_id,SUM(oi.quantity*oi.unit_cost_at_sale_kzt) AS cost_kzt FROM orders o INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND p.status='paid' GROUP BY o.branch_id) c ON c.branch_id=b.branch_id
LEFT JOIN (SELECT o.branch_id,SUM(ri.refund_amount_kzt) AS refund_kzt FROM returns rt INNER JOIN orders o ON o.order_id=rt.order_id INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN return_items ri ON ri.return_id=rt.return_id WHERE rt.status='approved' AND o.status='completed' AND p.status='paid' GROUP BY o.branch_id) r ON r.branch_id=b.branch_id
LEFT JOIN (SELECT o.branch_id,SUM(ri.quantity*oi.unit_cost_at_sale_kzt) AS resellable_cost_kzt FROM returns rt INNER JOIN orders o ON o.order_id=rt.order_id INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN return_items ri ON ri.return_id=rt.return_id INNER JOIN order_items oi ON oi.order_item_id=ri.order_item_id WHERE rt.status='approved' AND o.status='completed' AND p.status='paid' AND ri.is_resellable=true GROUP BY o.branch_id) rc ON rc.branch_id=b.branch_id
LEFT JOIN (SELECT branch_id,SUM(amount_kzt) AS expense_kzt FROM expenses GROUP BY branch_id) e ON e.branch_id=b.branch_id) x
ORDER BY x.branch_id;

-- Қала мен өңірдің орташа чегі: тапсырыс жолдары алдымен тапсырыс бойынша жиналады.
SELECT c.city_name,c.region_name,COUNT(*) AS paid_order_count,AVG(t.order_total_kzt) AS average_check_kzt
FROM (SELECT o.order_id,o.branch_id,SUM(oi.quantity*oi.unit_price_kzt-oi.discount_amount_kzt) AS order_total_kzt FROM orders o INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND p.status='paid' GROUP BY o.order_id,o.branch_id) t
INNER JOIN branches b ON b.branch_id=t.branch_id INNER JOIN cities c ON c.city_id=b.city_id GROUP BY c.city_name,c.region_name ORDER BY average_check_kzt DESC;

-- Үздік сатушылар: сатылған жалпы сома және тапсырыс саны.
SELECT e.employee_id,e.first_name,e.last_name,COUNT(DISTINCT o.order_id) AS paid_order_count,SUM(oi.quantity*oi.unit_price_kzt-oi.discount_amount_kzt) AS gross_sales_kzt
FROM employees e INNER JOIN orders o ON o.employee_id=e.employee_id INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND p.status='paid' GROUP BY e.employee_id,e.first_name,e.last_name ORDER BY gross_sales_kzt DESC LIMIT 10;

-- Жалпы рентабельділік: филиалдық P&L логикасының жиынтық формуласы.
SELECT s.sales_kzt,r.refund_kzt,c.cost_kzt,rc.resellable_cost_kzt,e.expense_kzt,
 s.sales_kzt-r.refund_kzt-c.cost_kzt+rc.resellable_cost_kzt-e.expense_kzt AS profit_kzt,
 100*(s.sales_kzt-r.refund_kzt-c.cost_kzt+rc.resellable_cost_kzt-e.expense_kzt)/(s.sales_kzt-r.refund_kzt) AS net_margin_percent
FROM (SELECT SUM(oi.quantity*oi.unit_price_kzt-oi.discount_amount_kzt) AS sales_kzt FROM orders o INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND p.status='paid') s,
 (SELECT SUM(ri.refund_amount_kzt) AS refund_kzt FROM returns rt INNER JOIN orders o ON o.order_id=rt.order_id INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN return_items ri ON ri.return_id=rt.return_id WHERE rt.status='approved' AND o.status='completed' AND p.status='paid') r,
 (SELECT SUM(oi.quantity*oi.unit_cost_at_sale_kzt) AS cost_kzt FROM orders o INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND p.status='paid') c,
 (SELECT SUM(ri.quantity*oi.unit_cost_at_sale_kzt) AS resellable_cost_kzt FROM returns rt INNER JOIN orders o ON o.order_id=rt.order_id INNER JOIN payments p ON p.order_id=o.order_id INNER JOIN return_items ri ON ri.return_id=rt.return_id INNER JOIN order_items oi ON oi.order_item_id=ri.order_item_id WHERE rt.status='approved' AND o.status='completed' AND p.status='paid' AND ri.is_resellable=true) rc,
 (SELECT SUM(amount_kzt) AS expense_kzt FROM expenses) e;

-- Қайтарым талдауы: жарамдылық бойынша бірлік, ақша және тарихи құн.
SELECT CASE WHEN ri.is_resellable THEN 'Қайта сатуға жарамды' ELSE 'Жарамсыз' END AS condition_group,
 COUNT(*) AS return_line_count,SUM(ri.quantity) AS returned_units,SUM(ri.refund_amount_kzt) AS refunded_kzt,SUM(ri.quantity*oi.unit_cost_at_sale_kzt) AS historical_cost_kzt
FROM return_items ri INNER JOIN returns r ON r.return_id=ri.return_id INNER JOIN order_items oi ON oi.order_item_id=ri.order_item_id WHERE r.status='approved' GROUP BY ri.is_resellable ORDER BY ri.is_resellable;

