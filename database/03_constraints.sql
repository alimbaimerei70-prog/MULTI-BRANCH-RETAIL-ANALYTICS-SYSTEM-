-- Қосымша индекстерді қайталап қолдануға болады; негізгі PK, FK, UNIQUE және CHECK 01 файлында.
CREATE INDEX IF NOT EXISTS idx_orders_branch_status_date ON orders(branch_id, status, ordered_on);
CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_returns_order_status ON returns(order_id, status);
CREATE INDEX IF NOT EXISTS idx_expenses_branch_date ON expenses(branch_id, expense_on);
CREATE INDEX IF NOT EXISTS idx_stock_warehouse_product ON warehouse_stock(warehouse_id, product_id);
CREATE INDEX IF NOT EXISTS idx_purchase_orders_supplier ON purchase_orders(supplier_id);
CREATE INDEX IF NOT EXISTS idx_movements_product_date ON stock_movements(product_id, movement_on);
