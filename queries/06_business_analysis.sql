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

-- Сатып алу мен сатудың тарихи бірлік құнын салыстыру; филиал бойынша бөлек жиынтық.
SELECT b.branch_id,b.branch_name,CASE WHEN p.purchase_kzt IS NULL THEN 0 ELSE p.purchase_kzt END AS purchase_kzt,
 CASE WHEN s.sales_kzt IS NULL THEN 0 ELSE s.sales_kzt END AS paid_sales_kzt
FROM branches b
LEFT JOIN (SELECT po.branch_id,SUM(poi.received_quantity*poi.unit_cost_kzt) AS purchase_kzt FROM purchase_orders po INNER JOIN purchase_order_items poi ON poi.purchase_order_id=po.purchase_order_id WHERE po.status='received' GROUP BY po.branch_id) p ON p.branch_id=b.branch_id
LEFT JOIN (SELECT o.branch_id,SUM(oi.quantity*oi.unit_price_kzt-oi.discount_amount_kzt) AS sales_kzt FROM orders o INNER JOIN payments pay ON pay.order_id=o.order_id INNER JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed' AND pay.status='paid' GROUP BY o.branch_id) s ON s.branch_id=b.branch_id
ORDER BY b.branch_id;

-- Қор айналымының оқу индикаторы: сатылған бірлік / ағымдағы қалдық. Бұл мерзімдік орташа қор емес.
SELECT p.product_id,p.product_name,CASE WHEN sold.units_sold IS NULL THEN 0 ELSE sold.units_sold END AS units_sold,
 stock.units_on_hand,CASE WHEN stock.units_on_hand=0 THEN NULL ELSE 1.0*CASE WHEN sold.units_sold IS NULL THEN 0 ELSE sold.units_sold END/stock.units_on_hand END AS sales_to_stock_ratio
FROM products p
LEFT JOIN (SELECT oi.product_id,SUM(oi.quantity) AS units_sold FROM order_items oi INNER JOIN orders o ON o.order_id=oi.order_id INNER JOIN payments pay ON pay.order_id=o.order_id WHERE o.status='completed' AND pay.status='paid' GROUP BY oi.product_id) sold ON sold.product_id=p.product_id
LEFT JOIN (SELECT product_id,SUM(quantity_on_hand) AS units_on_hand FROM warehouse_stock GROUP BY product_id) stock ON stock.product_id=p.product_id
ORDER BY sales_to_stock_ratio DESC LIMIT 20;

-- Филиалдағы шығын түрлері.
SELECT b.branch_name,e.expense_type,SUM(e.amount_kzt) AS expense_kzt FROM branches b INNER JOIN expenses e ON e.branch_id=b.branch_id GROUP BY b.branch_name,e.expense_type ORDER BY b.branch_name,expense_kzt DESC;

