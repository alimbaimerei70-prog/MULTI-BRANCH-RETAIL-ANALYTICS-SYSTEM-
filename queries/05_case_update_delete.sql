-- Шартты жіктеу: 4 сұраныс.
-- К1. Клиент деңгейі.
SELECT customer_id,CASE WHEN loyalty_tier='gold' THEN 'Жоғары' WHEN loyalty_tier='silver' THEN 'Орта' ELSE 'Бастапқы' END AS segment FROM customers ORDER BY customer_id LIMIT 30;
-- К2. Қалдық жағдайы.
SELECT stock_id,CASE WHEN quantity_on_hand<reorder_level THEN 'Толықтыру керек' ELSE 'Жеткілікті' END AS stock_state FROM warehouse_stock ORDER BY stock_id LIMIT 30;
-- К3. Қайтарым сапасы.
SELECT return_item_id,CASE WHEN is_resellable THEN 'Қайта сатылады' ELSE 'Шығын болып қалады' END AS return_state FROM return_items ORDER BY return_item_id LIMIT 30;
-- К4. Пайда маржасы.
SELECT product_id,CASE WHEN current_price_kzt-current_cost_kzt>=2000 THEN 'Жоғары' WHEN current_price_kzt-current_cost_kzt>=1000 THEN 'Орта' ELSE 'Төмен' END AS margin_band FROM products ORDER BY product_id LIMIT 30;

-- Төмендегі өзгерістер транзакция соңында қайтарылады.
BEGIN;
SELECT product_id,current_price_kzt FROM products WHERE product_id=1;
UPDATE products SET current_price_kzt=current_price_kzt+100 WHERE product_id=1;
SELECT product_id,current_price_kzt FROM products WHERE product_id=1;
UPDATE customers SET loyalty_tier='silver' WHERE customer_id=1;
SELECT customer_id,loyalty_tier FROM customers WHERE customer_id=1;
DELETE FROM reviews WHERE review_id=1;
SELECT COUNT(*) AS temporary_review_count FROM reviews;
ROLLBACK;
-- Қайтарылған өзгерістерді тексеру.
SELECT product_id,current_price_kzt FROM products WHERE product_id=1;
SELECT COUNT(*) AS restored_review_count FROM reviews;

