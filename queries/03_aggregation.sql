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

