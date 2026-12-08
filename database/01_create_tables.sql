-- 1-кезең. Кестелерді тәуелділік ретіне кері бағытта қайта құру.
DROP TABLE IF EXISTS return_items, returns, reviews, expenses, employee_shifts, deliveries, payments, order_items, orders, stock_movements, warehouse_stock, purchase_order_items, purchase_orders, customer_addresses, employees, products, discounts, warehouses, customers, suppliers, brands, categories, departments, branches, cities CASCADE;

CREATE TABLE cities (
 city_id integer PRIMARY KEY, city_name varchar(80) NOT NULL UNIQUE,
 region_name varchar(80) NOT NULL, population integer NOT NULL CHECK (population > 0),
 city_code varchar(8) NOT NULL UNIQUE, is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE branches (
 branch_id integer PRIMARY KEY, city_id integer NOT NULL REFERENCES cities(city_id),
 branch_name varchar(100) NOT NULL UNIQUE, address varchar(160) NOT NULL,
 opened_on date NOT NULL, phone varchar(20) NOT NULL UNIQUE,
 status varchar(12) NOT NULL DEFAULT 'active' CHECK (status IN ('active','closed'))
);
CREATE TABLE departments (
 department_id integer PRIMARY KEY, department_name varchar(80) NOT NULL UNIQUE,
 description varchar(180) NOT NULL, budget_kzt numeric(14,2) NOT NULL DEFAULT 0 CHECK (budget_kzt >= 0),
 is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE categories (
 category_id integer PRIMARY KEY, category_name varchar(80) NOT NULL UNIQUE,
 description varchar(180) NOT NULL, tax_rate numeric(5,2) NOT NULL DEFAULT 12 CHECK (tax_rate BETWEEN 0 AND 100),
 is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE brands (
 brand_id integer PRIMARY KEY, brand_name varchar(80) NOT NULL UNIQUE,
 country_name varchar(80) NOT NULL, website varchar(160) NOT NULL UNIQUE,
 is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE suppliers (
 supplier_id integer PRIMARY KEY, supplier_name varchar(100) NOT NULL UNIQUE,
 city_id integer NOT NULL REFERENCES cities(city_id), contact_name varchar(100) NOT NULL,
 phone varchar(20) NOT NULL UNIQUE, rating numeric(3,2) NOT NULL DEFAULT 4 CHECK (rating BETWEEN 0 AND 5)
);
CREATE TABLE customers (
 customer_id integer PRIMARY KEY, first_name varchar(60) NOT NULL,
 last_name varchar(60) NOT NULL, email varchar(120) NOT NULL UNIQUE,
 phone varchar(20) NOT NULL UNIQUE, registered_on date NOT NULL,
 loyalty_tier varchar(10) NOT NULL DEFAULT 'basic' CHECK (loyalty_tier IN ('basic','silver','gold'))
);
CREATE TABLE customer_addresses (
 address_id integer PRIMARY KEY, customer_id integer NOT NULL REFERENCES customers(customer_id),
 city_id integer NOT NULL REFERENCES cities(city_id), street_address varchar(160) NOT NULL,
 postal_code varchar(6) NOT NULL, is_default boolean NOT NULL DEFAULT false,
 UNIQUE (customer_id, street_address)
);
CREATE TABLE employees (
 employee_id integer PRIMARY KEY, branch_id integer NOT NULL REFERENCES branches(branch_id),
 department_id integer NOT NULL REFERENCES departments(department_id), first_name varchar(60) NOT NULL,
 last_name varchar(60) NOT NULL, email varchar(120) NOT NULL UNIQUE,
 hired_on date NOT NULL, salary_kzt numeric(12,2) NOT NULL CHECK (salary_kzt > 0),
 role_name varchar(30) NOT NULL DEFAULT 'seller'
);
CREATE TABLE products (
 product_id integer PRIMARY KEY, category_id integer NOT NULL REFERENCES categories(category_id),
 brand_id integer NOT NULL REFERENCES brands(brand_id), supplier_id integer NOT NULL REFERENCES suppliers(supplier_id),
 sku varchar(32) NOT NULL UNIQUE, product_name varchar(120) NOT NULL,
 current_price_kzt numeric(12,2) NOT NULL CHECK (current_price_kzt > 0),
 current_cost_kzt numeric(12,2) NOT NULL CHECK (current_cost_kzt >= 0),
 unit_name varchar(12) NOT NULL DEFAULT 'дана',
 CHECK (current_price_kzt >= current_cost_kzt)
);
CREATE TABLE warehouses (
 warehouse_id integer PRIMARY KEY, branch_id integer NOT NULL REFERENCES branches(branch_id),
 warehouse_name varchar(100) NOT NULL UNIQUE, address varchar(160) NOT NULL,
 capacity_units integer NOT NULL CHECK (capacity_units > 0),
 status varchar(12) NOT NULL DEFAULT 'active' CHECK (status IN ('active','closed'))
);
CREATE TABLE discounts (
 discount_id integer PRIMARY KEY, discount_code varchar(30) NOT NULL UNIQUE,
 description varchar(160) NOT NULL, percent_off numeric(5,2) NOT NULL CHECK (percent_off BETWEEN 0 AND 100),
 starts_on date NOT NULL, ends_on date NOT NULL, is_active boolean NOT NULL DEFAULT true,
 CHECK (ends_on >= starts_on)
);
CREATE TABLE purchase_orders (
 purchase_order_id integer PRIMARY KEY, supplier_id integer NOT NULL REFERENCES suppliers(supplier_id),
 branch_id integer NOT NULL REFERENCES branches(branch_id), ordered_on date NOT NULL,
 expected_on date NOT NULL, status varchar(12) NOT NULL DEFAULT 'received' CHECK (status IN ('draft','ordered','received','cancelled')),
 reference_code varchar(32) NOT NULL UNIQUE, CHECK (expected_on >= ordered_on)
);
CREATE TABLE purchase_order_items (
 purchase_order_item_id integer PRIMARY KEY, purchase_order_id integer NOT NULL REFERENCES purchase_orders(purchase_order_id),
 product_id integer NOT NULL REFERENCES products(product_id), quantity integer NOT NULL CHECK (quantity > 0),
 unit_cost_kzt numeric(12,2) NOT NULL CHECK (unit_cost_kzt >= 0),
 received_quantity integer NOT NULL DEFAULT 0 CHECK (received_quantity >= 0),
 UNIQUE (purchase_order_id, product_id), CHECK (received_quantity <= quantity)
);
CREATE TABLE warehouse_stock (
 stock_id integer PRIMARY KEY, warehouse_id integer NOT NULL REFERENCES warehouses(warehouse_id),
 product_id integer NOT NULL REFERENCES products(product_id), quantity_on_hand integer NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
 reorder_level integer NOT NULL DEFAULT 10 CHECK (reorder_level >= 0),
 last_counted_on date NOT NULL, UNIQUE (warehouse_id, product_id)
);
CREATE TABLE stock_movements (
 movement_id integer PRIMARY KEY, warehouse_id integer NOT NULL REFERENCES warehouses(warehouse_id),
 product_id integer NOT NULL REFERENCES products(product_id), movement_on date NOT NULL,
 movement_type varchar(12) NOT NULL CHECK (movement_type IN ('receipt','sale','return','adjustment')),
 quantity_change integer NOT NULL CHECK (quantity_change <> 0),
 reference_code varchar(32) NOT NULL, note varchar(160) NOT NULL DEFAULT ''
);
CREATE TABLE orders (
 order_id integer PRIMARY KEY, branch_id integer NOT NULL REFERENCES branches(branch_id),
 customer_id integer NOT NULL REFERENCES customers(customer_id), employee_id integer NOT NULL REFERENCES employees(employee_id),
 discount_id integer REFERENCES discounts(discount_id), ordered_on date NOT NULL,
 status varchar(12) NOT NULL CHECK (status IN ('completed','pending','cancelled')),
 order_code varchar(32) NOT NULL UNIQUE, channel varchar(10) NOT NULL DEFAULT 'store' CHECK (channel IN ('store','online'))
);
CREATE TABLE order_items (
 order_item_id integer PRIMARY KEY, order_id integer NOT NULL REFERENCES orders(order_id),
 product_id integer NOT NULL REFERENCES products(product_id), quantity integer NOT NULL CHECK (quantity > 0),
 unit_price_kzt numeric(12,2) NOT NULL CHECK (unit_price_kzt >= 0),
 unit_cost_at_sale_kzt numeric(12,2) NOT NULL CHECK (unit_cost_at_sale_kzt >= 0),
 discount_amount_kzt numeric(12,2) NOT NULL DEFAULT 0 CHECK (discount_amount_kzt >= 0),
 UNIQUE (order_id, product_id), CHECK (discount_amount_kzt <= quantity * unit_price_kzt)
);
CREATE TABLE payments (
 payment_id integer PRIMARY KEY, order_id integer NOT NULL UNIQUE REFERENCES orders(order_id),
 paid_on date NOT NULL, amount_kzt numeric(14,2) NOT NULL CHECK (amount_kzt >= 0),
 payment_method varchar(12) NOT NULL CHECK (payment_method IN ('card','cash','transfer')),
 status varchar(12) NOT NULL CHECK (status IN ('paid','pending','refunded')),
 transaction_code varchar(32) NOT NULL UNIQUE
);
CREATE TABLE deliveries (
 delivery_id integer PRIMARY KEY, order_id integer NOT NULL UNIQUE REFERENCES orders(order_id),
 address_id integer NOT NULL REFERENCES customer_addresses(address_id), shipped_on date NOT NULL,
 delivered_on date, status varchar(12) NOT NULL CHECK (status IN ('delivered','in_transit','cancelled')),
 tracking_code varchar(32) NOT NULL UNIQUE,
 CHECK (delivered_on IS NULL OR delivered_on >= shipped_on)
);
CREATE TABLE returns (
 return_id integer PRIMARY KEY, order_id integer NOT NULL REFERENCES orders(order_id),
 requested_on date NOT NULL, status varchar(12) NOT NULL CHECK (status IN ('approved','rejected','pending')),
 reason varchar(100) NOT NULL, refund_method varchar(12) NOT NULL CHECK (refund_method IN ('card','cash','transfer')),
 return_code varchar(32) NOT NULL UNIQUE
);
CREATE TABLE return_items (
 return_item_id integer PRIMARY KEY, return_id integer NOT NULL REFERENCES returns(return_id),
 order_item_id integer NOT NULL REFERENCES order_items(order_item_id), quantity integer NOT NULL CHECK (quantity > 0),
 refund_amount_kzt numeric(12,2) NOT NULL CHECK (refund_amount_kzt >= 0),
 is_resellable boolean NOT NULL DEFAULT false, condition_note varchar(120) NOT NULL DEFAULT '',
 UNIQUE (return_id, order_item_id)
);
CREATE TABLE reviews (
 review_id integer PRIMARY KEY, order_id integer NOT NULL REFERENCES orders(order_id),
 customer_id integer NOT NULL REFERENCES customers(customer_id), product_id integer NOT NULL REFERENCES products(product_id),
 rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5), reviewed_on date NOT NULL,
 review_text varchar(200) NOT NULL DEFAULT '', UNIQUE (order_id, product_id)
);
CREATE TABLE employee_shifts (
 shift_id integer PRIMARY KEY, employee_id integer NOT NULL REFERENCES employees(employee_id),
 branch_id integer NOT NULL REFERENCES branches(branch_id), shift_on date NOT NULL,
 start_hour integer NOT NULL CHECK (start_hour BETWEEN 0 AND 23),
 end_hour integer NOT NULL CHECK (end_hour BETWEEN 1 AND 24),
 hours_worked numeric(4,2) NOT NULL CHECK (hours_worked > 0 AND hours_worked <= 24),
 UNIQUE (employee_id, shift_on), CHECK (end_hour > start_hour)
);
CREATE TABLE expenses (
 expense_id integer PRIMARY KEY, branch_id integer NOT NULL REFERENCES branches(branch_id),
 expense_on date NOT NULL, expense_type varchar(30) NOT NULL,
 description varchar(160) NOT NULL, amount_kzt numeric(14,2) NOT NULL CHECK (amount_kzt > 0),
 currency_code char(3) NOT NULL DEFAULT 'KZT' CHECK (currency_code = 'KZT'),
 reference_code varchar(32) NOT NULL UNIQUE
);

