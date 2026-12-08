# Дерекқор құжаттамасы

## Іске қосу реті

`database/01_create_tables.sql` 25 кестені қайта құрады. `database/02_insert_data.sql` оларға тұрақты оқу деректерін енгізеді. `database/03_constraints.sql` сұраныстарды жылдамдататын қайта қолданылатын индекстерді қосады. Негізгі PK, FK, NOT NULL, UNIQUE, DEFAULT және CHECK шектеулері бірінші файлда анықталған.

Seed-ті қайта шығару үшін репозиторий түбінен `node database/generate_data.js` пәрменін орындаңыз. Бұл `database/02_insert_data.sql` файлын бірдей мәндермен қайта жазады.

## Кестелер мен байланыстар

| Кесте | Мақсаты және негізгі FK |
|---|---|
| `cities` | Қазақстан қалалары мен өңірлері |
| `branches` | Филиалдар; `city_id` |
| `warehouses` | Филиал қоймалары; `branch_id` |
| `departments` | Қызмет бөлімдері |
| `employees` | Қызметкерлер; `branch_id`, `department_id` |
| `employee_shifts` | Ауысымдар; `employee_id`, `branch_id` |
| `categories` | Тауар санаттары |
| `brands` | Брендтер |
| `suppliers` | Жеткізушілер; `city_id` |
| `products` | Өнімдер; `category_id`, `brand_id`, `supplier_id` |
| `discounts` | Жеңілдіктер |
| `purchase_orders` | Сатып алу тапсырыстары; `supplier_id`, `branch_id` |
| `purchase_order_items` | Сатып алу жолдары; `purchase_order_id`, `product_id` |
| `warehouse_stock` | Қойма–өнім қалдығы; `warehouse_id`, `product_id` |
| `stock_movements` | Қойма қозғалысы; `warehouse_id`, `product_id` |
| `customers` | Клиенттер |
| `customer_addresses` | Клиент мекенжайлары; `customer_id`, `city_id` |
| `orders` | Сату тапсырыстары; `branch_id`, `customer_id`, `employee_id`, `discount_id` |
| `order_items` | Сату жолдары; `order_id`, `product_id` |
| `payments` | Төлемдер; `order_id` |
| `deliveries` | Жеткізілімдер; `order_id`, `address_id` |
| `returns` | Қайтарымдар; `order_id` |
| `return_items` | Қайтарым жолдары; `return_id`, `order_item_id` |
| `reviews` | Пікірлер; `order_id`, `customer_id`, `product_id` |
| `expenses` | Филиал шығындары; `branch_id` |

## Есептеу қағидасы

Сату жолындағы таза сома: `quantity * unit_price_kzt - discount_amount_kzt`. Тарихи өзіндік құн: `quantity * unit_cost_at_sale_kzt`. Филиал пайдасы: сатылым − қайтарылған ақша − сатылған тауар құны + жарамды қайтарымның тарихи құны − шығын. Әр компонент филиал бойынша жеке топталып, кейін біріктіріледі; бұл JOIN көбейту қатесін болдырмайды.

`WHERE` жолдарды топтауға дейін, `HAVING` топтарды агрегаттаудан кейін сүзеді. `INNER JOIN` сәйкес жолдарды, `LEFT JOIN` сол жақтағы барлық жолдарды көрсетеді. Өндірістік жүйеде төлем сомасы мен тапсырыс жолдарының теңдігін және қайтарылған санның сатылған саннан аспауын қосымша транзакциялық логикамен қорғау керек; осы seed-те екеуі де тексерілген.
