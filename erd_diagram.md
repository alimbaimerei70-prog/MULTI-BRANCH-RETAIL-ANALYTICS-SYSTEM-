# Дерекқор байланыстары

Барлық кесте 3NF қағидасымен бөлінген: қала, санат, бренд, жеткізуші және клиент деректері транзакция жолдарында қайталанбайды. Ақша мен тарихи құн транзакция сәтінің фактісі ретінде сақталады. `orders` пен `products` арасындағы M:M байланыс `order_items` арқылы, `purchase_orders` пен `products` арасындағысы `purchase_order_items` арқылы, `warehouses` пен `products` арасындағысы `warehouse_stock` арқылы ашылады. Бір тапсырыста бірнеше қайтарым болуы мүмкін; қайтарым жолы нақты сату жолына сілтейді.

## Mermaid ERD

```mermaid
erDiagram
 cities ||--o{ branches : орналасады
 cities ||--o{ suppliers : орналасады
 cities ||--o{ customer_addresses : орналасады
 branches ||--o{ employees : жұмыс_істейді
 departments ||--o{ employees : жатады
 customers ||--o{ customer_addresses : мекенжайы
 categories ||--o{ products : жіктейді
 brands ||--o{ products : таңбалайды
 suppliers ||--o{ products : жеткізеді
 suppliers ||--o{ purchase_orders : алады
 branches ||--o{ purchase_orders : тапсырады
 purchase_orders ||--o{ purchase_order_items : қамтиды
 products ||--o{ purchase_order_items : сатып_алынады
 branches ||--o{ warehouses : иеленеді
 warehouses ||--o{ warehouse_stock : сақтайды
 products ||--o{ warehouse_stock : қалдығы
 warehouses ||--o{ stock_movements : қозғалысы
 products ||--o{ stock_movements : қозғалады
 branches ||--o{ orders : рәсімдейді
 customers ||--o{ orders : береді
 employees ||--o{ orders : сатады
 discounts |o--o{ orders : қолданылады
 orders ||--o{ order_items : қамтиды
 products ||--o{ order_items : сатылады
 orders ||--o| payments : төленеді
 orders ||--o| deliveries : жеткізіледі
 customer_addresses ||--o{ deliveries : жеткізу_мекені
 orders ||--o{ returns : қайтарылады
 returns ||--o{ return_items : қамтиды
 order_items ||--o{ return_items : қайтарылған_жол
 orders ||--o{ reviews : бағаланады
 customers ||--o{ reviews : жазады
 products ||--o{ reviews : бағаланады
 employees ||--o{ employee_shifts : істейді
 branches ||--o{ employee_shifts : өтеді
 branches ||--o{ expenses : жұмсайды
```

## DBML

Төмендегі ықшам DBML барлық 25 кестенің негізгі және сыртқы кілттерін көрсетеді. Бағандардың толық типтері мен шектеулері `01_schema_ddl.sql` ішінде.

```dbml
Table cities {
 city_id int [pk]
 city_name varchar [unique]
}
Table branches {
 branch_id int [pk]
 city_id int [ref: > cities.city_id]
 branch_name varchar [unique]
}
Table departments {
 department_id int [pk]
 department_name varchar [unique]
}
Table employees {
 employee_id int [pk]
 branch_id int [ref: > branches.branch_id]
 department_id int [ref: > departments.department_id]
 email varchar [unique]
}
Table customers {
 customer_id int [pk]
 email varchar [unique]
}
Table customer_addresses {
 address_id int [pk]
 customer_id int [ref: > customers.customer_id]
 city_id int [ref: > cities.city_id]
}
Table categories {
 category_id int [pk]
 category_name varchar [unique]
}
Table brands {
 brand_id int [pk]
 brand_name varchar [unique]
}
Table suppliers {
 supplier_id int [pk]
 city_id int [ref: > cities.city_id]
 supplier_name varchar [unique]
}
Table products {
 product_id int [pk]
 category_id int [ref: > categories.category_id]
 brand_id int [ref: > brands.brand_id]
 supplier_id int [ref: > suppliers.supplier_id]
 sku varchar [unique]
}
Table purchase_orders {
 purchase_order_id int [pk]
 supplier_id int [ref: > suppliers.supplier_id]
 branch_id int [ref: > branches.branch_id]
}
Table purchase_order_items {
 purchase_order_item_id int [pk]
 purchase_order_id int [ref: > purchase_orders.purchase_order_id]
 product_id int [ref: > products.product_id]
}
Table warehouses {
 warehouse_id int [pk]
 branch_id int [ref: > branches.branch_id]
 warehouse_name varchar [unique]
}
Table warehouse_stock {
 stock_id int [pk]
 warehouse_id int [ref: > warehouses.warehouse_id]
 product_id int [ref: > products.product_id]
}
Table stock_movements {
 movement_id int [pk]
 warehouse_id int [ref: > warehouses.warehouse_id]
 product_id int [ref: > products.product_id]
}
Table discounts {
 discount_id int [pk]
 discount_code varchar [unique]
}
Table orders {
 order_id int [pk]
 branch_id int [ref: > branches.branch_id]
 customer_id int [ref: > customers.customer_id]
 employee_id int [ref: > employees.employee_id]
 discount_id int [ref: > discounts.discount_id]
}
Table order_items {
 order_item_id int [pk]
 order_id int [ref: > orders.order_id]
 product_id int [ref: > products.product_id]
}
Table payments {
 payment_id int [pk]
 order_id int [unique, ref: > orders.order_id]
}
Table deliveries {
 delivery_id int [pk]
 order_id int [unique, ref: > orders.order_id]
 address_id int [ref: > customer_addresses.address_id]
}
Table returns {
 return_id int [pk]
 order_id int [ref: > orders.order_id]
}
Table return_items {
 return_item_id int [pk]
 return_id int [ref: > returns.return_id]
 order_item_id int [ref: > order_items.order_item_id]
}
Table reviews {
 review_id int [pk]
 order_id int [ref: > orders.order_id]
 customer_id int [ref: > customers.customer_id]
 product_id int [ref: > products.product_id]
}
Table employee_shifts {
 shift_id int [pk]
 employee_id int [ref: > employees.employee_id]
 branch_id int [ref: > branches.branch_id]
}
Table expenses {
 expense_id int [pk]
 branch_id int [ref: > branches.branch_id]
}
```

`orders` → `payments` және `orders` → `deliveries` байланыстары 1:0..1; қалған көрсетілген байланыстар 1:M. DBML-дегі ықшам жазба визуализацияға арналған, орындалатын сұлба ретінде SQL файлы қолданылады.

