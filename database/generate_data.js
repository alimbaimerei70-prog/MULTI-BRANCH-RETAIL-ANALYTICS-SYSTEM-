// Тұрақты тест деректерін қайта шығару: node generate_seed.js
const fs = require('fs');
const rows = [];
const names = ['Айдана','Әлихан','Дана','Нұрсұлтан','Аружан','Ержан','Мадина','Бекзат','Жанар','Темірлан'];
const surnames = ['Ахметова','Серікұлы','Омарова','Қасымов','Төлегенова','Нұрланұлы','Ибраева','Жұмабаев','Ермекова','Сағындық'];
const cities = [
 ['Алматы','Алматы қаласы',2200000],['Астана','Астана қаласы',1400000],['Шымкент','Шымкент қаласы',1200000],
 ['Қарағанды','Қарағанды облысы',500000],['Ақтөбе','Ақтөбе облысы',560000],['Атырау','Атырау облысы',350000],
 ['Өскемен','Шығыс Қазақстан облысы',330000],['Павлодар','Павлодар облысы',360000],['Қостанай','Қостанай облысы',250000],['Қызылорда','Қызылорда облысы',330000]
];
const cats = ['Азық-түлік','Сусындар','Тұрмыстық химия','Гигиена','Киім','Аяқ киім','Электроника','Кеңсе тауарлары','Үй бұйымдары','Балалар тауарлары'];
const brands = ['Алтын Дән','Рахат','Ақсай','Шин-Лайн','Көкшетау Сүт','Баян Сұлу','Технодом','Sulpak','Arbuz','Qazaq Textile'];
const productNames = ['Бидай ұны','Шоколад','Нан','Балмұздақ','Сүт','Кәмпит','Құлаққап','Шәйнек','Алма шырыны','Мақта жейде'];
const q = v => v === null ? 'NULL' : typeof v === 'number' ? String(v) : typeof v === 'boolean' ? (v ? 'TRUE' : 'FALSE') : "'" + String(v).replaceAll("'","''") + "'";
const ins = (table, cols, data) => {
 rows.push(`-- ${table}: ${data.length} жазба`);
 for (let i=0;i<data.length;i+=100) rows.push(`INSERT INTO ${table} (${cols.join(', ')}) VALUES\n${data.slice(i,i+100).map(r=>' ('+r.map(q).join(', ')+')').join(',\n')};`);
 rows.push('');
};
const date = (base, days) => new Date(Date.parse(base+'T00:00:00Z')+days*86400000).toISOString().slice(0,10);
rows.push('-- 2-кезең. Қазақстанға бейімделген, қайталанатын статикалық деректер.');
rows.push('-- Схеманы қайта құрған соң орындаңыз; барлық ақша сомасы KZT.');
rows.push('');
ins('cities',['city_id','city_name','region_name','population','city_code'],cities.map((c,i)=>[i+1,...c,`KZ${String(i+1).padStart(2,'0')}`]));
ins('branches',['branch_id','city_id','branch_name','address','opened_on','phone'],Array.from({length:20},(_,i)=>[i+1,i%10+1,`${cities[i%10][0]} филиалы ${Math.floor(i/10)+1}`,`${cities[i%10][0]}, Абылай хан көшесі, ${10+i}`,'2021-03-01',`+7701000${String(i+1).padStart(4,'0')}`]));
ins('departments',['department_id','department_name','description','budget_kzt'],Array.from({length:10},(_,i)=>[i+1,['Сату','Логистика','Қаржы','Маркетинг','Кадрлар','Қойма','Сатып алу','Қолдау','Сапа','Әкімшілік'][i],`${i+1}-бөлім міндеттері`,5000000+i*500000]));
ins('categories',['category_id','category_name','description'],cats.map((x,i)=>[i+1,x,`${x} санатындағы өнімдер`]));
ins('brands',['brand_id','brand_name','country_name','website'],brands.map((x,i)=>[i+1,x,'Қазақстан',`https://brand${i+1}.kz`]));
ins('suppliers',['supplier_id','supplier_name','city_id','contact_name','phone','rating'],Array.from({length:10},(_,i)=>[i+1,`${cities[i][0]} жеткізушісі`,i+1,`${names[i]} ${surnames[i]}`,`+7702000${String(i+1).padStart(4,'0')}`,4+(i%5)*0.2]));
ins('customers',['customer_id','first_name','last_name','email','phone','registered_on','loyalty_tier'],Array.from({length:150},(_,i)=>[i+1,names[i%10],surnames[Math.floor(i/10)%10],`customer${i+1}@example.kz`,`+7703000${String(i+1).padStart(4,'0')}`,date('2023-01-01',i),['basic','silver','gold'][i%3]]));
ins('customer_addresses',['address_id','customer_id','city_id','street_address','postal_code','is_default'],Array.from({length:150},(_,i)=>[i+1,i+1,i%10+1,`${cities[i%10][0]}, Достық көшесі, ${20+i}`,String(100000+i),true]));
ins('employees',['employee_id','branch_id','department_id','first_name','last_name','email','hired_on','salary_kzt','role_name'],Array.from({length:150},(_,i)=>[i+1,i%20+1,i%10+1,names[(i+3)%10],surnames[(i+6)%10],`employee${i+1}@retail.kz`,date('2022-01-01',i),180000+(i%8)*25000,i%5===0?'manager':'seller']));
ins('products',['product_id','category_id','brand_id','supplier_id','sku','product_name','current_price_kzt','current_cost_kzt','unit_name'],Array.from({length:80},(_,i)=>[i+1,i%10+1,i%10+1,i%10+1,`SKU-${String(i+1).padStart(4,'0')}`,`${productNames[i%10]} ${Math.floor(i/10)+1}`,2000+(i%10)*750+Math.floor(i/10)*100,1100+(i%10)*400+Math.floor(i/10)*60,'дана']));
ins('warehouses',['warehouse_id','branch_id','warehouse_name','address','capacity_units'],Array.from({length:20},(_,i)=>[i+1,i+1,`${cities[i%10][0]} қоймасы ${Math.floor(i/10)+1}`,`${cities[i%10][0]}, Өндіріс көшесі, ${i+1}`,5000]));
ins('discounts',['discount_id','discount_code','description','percent_off','starts_on','ends_on'],Array.from({length:10},(_,i)=>[i+1,`SALE${String(i+1).padStart(2,'0')}`,`${5+i}% маусымдық жеңілдік`,5+i,'2024-01-01','2027-12-31']));
ins('purchase_orders',['purchase_order_id','supplier_id','branch_id','ordered_on','expected_on','status','reference_code'],Array.from({length:400},(_,i)=>[i+1,i%10+1,i%20+1,date('2025-01-01',i%300),date('2025-01-01',i%300+4),'received',`PO-${String(i+1).padStart(5,'0')}`]));
ins('purchase_order_items',['purchase_order_item_id','purchase_order_id','product_id','quantity','unit_cost_kzt','received_quantity'],Array.from({length:800},(_,i)=>{let po=i%400+1,p=(po-1)%80+1+(i>=400?10:0);if(p>80)p-=80;return [i+1,po,p,30,900+(p%10)*400,30]}));
ins('warehouse_stock',['stock_id','warehouse_id','product_id','quantity_on_hand','reorder_level','last_counted_on'],Array.from({length:1600},(_,i)=>[i+1,Math.floor(i/80)+1,i%80+1,40+i%30,15,'2026-10-31']));
ins('stock_movements',['movement_id','warehouse_id','product_id','movement_on','movement_type','quantity_change','reference_code','note'],Array.from({length:800},(_,i)=>[i+1,i%20+1,i%80+1,date('2025-01-01',i%300),i%3===0?'sale':'receipt',i%3===0?-2:30,`MOV-${String(i+1).padStart(5,'0')}`,'Оқу дерегі']));
const orderBranch = i=>i%20+1;
const orderCustomer = i=>i%150+1;
const itemProduct = (o,second) => ((o-1)%80+1+second*10-1)%80+1;
const price = p=>2000+((p-1)%10)*750+Math.floor((p-1)/10)*100;
const cost = p=>1100+((p-1)%10)*400+Math.floor((p-1)/10)*60;
const itemPrice = (o,second)=>price(itemProduct(o,second));
const discount = (o,second)=> (o-1)%4===0 ? Math.round(itemPrice(o,second)*(second?1:2)*(5+(o-1)%10)/100) : 0;
const total = o=>itemPrice(o,0)*2+itemPrice(o,1)-discount(o,0)-discount(o,1);
ins('orders',['order_id','branch_id','customer_id','employee_id','discount_id','ordered_on','status','order_code','channel'],Array.from({length:400},(_,i)=>[i+1,orderBranch(i),orderCustomer(i),orderBranch(i),i%4===0?i%10+1:null,date('2026-01-01',i%300),i<320?'completed':'pending',`ORD-${String(i+1).padStart(5,'0')}`,i%4===0?'online':'store']));
ins('order_items',['order_item_id','order_id','product_id','quantity','unit_price_kzt','unit_cost_at_sale_kzt','discount_amount_kzt'],Array.from({length:800},(_,i)=>{let o=i%400+1,second=i>=400?1:0,p=itemProduct(o,second);return [i+1,o,p,second?1:2,price(p),cost(p),discount(o,second)]}));
ins('payments',['payment_id','order_id','paid_on','amount_kzt','payment_method','status','transaction_code'],Array.from({length:400},(_,i)=>[i+1,i+1,date('2026-01-01',i%300),total(i+1),['card','cash','transfer'][i%3],i<320?'paid':'pending',`PAY-${String(i+1).padStart(5,'0')}`]));
ins('deliveries',['delivery_id','order_id','address_id','shipped_on','delivered_on','status','tracking_code'],Array.from({length:400},(_,i)=>[i+1,i+1,orderCustomer(i),date('2026-01-01',i%300),i<320?date('2026-01-01',i%300+2):null,i<320?'delivered':'in_transit',`DLV-${String(i+1).padStart(5,'0')}`]));
ins('returns',['return_id','order_id','requested_on','status','reason','refund_method','return_code'],Array.from({length:240},(_,i)=>[i+1,i+1,date('2026-01-01',i%300+10),'approved',i%3===0?'Зақымдалған':'Өлшемі сәйкес емес','card',`RET-${String(i+1).padStart(5,'0')}`]));
ins('return_items',['return_item_id','return_id','order_item_id','quantity','refund_amount_kzt','is_resellable','condition_note'],Array.from({length:240},(_,i)=>[i+1,i+1,i+1,1,itemPrice(i+1,0)-discount(i+1,0)/2,i%3!==0,i%3===0?'Қайта сатуға жарамсыз':'Қаптамасы бүтін']));
ins('reviews',['review_id','order_id','customer_id','product_id','rating','reviewed_on','review_text'],Array.from({length:250},(_,i)=>[i+1,i+1,orderCustomer(i),itemProduct(i+1,0),i%5+1,date('2026-01-01',i%300+5),'Сатып алу тәжірибесі']));
ins('employee_shifts',['shift_id','employee_id','branch_id','shift_on','start_hour','end_hour','hours_worked'],Array.from({length:800},(_,i)=>{let e=i%150+1;return [i+1,(e-1)%20+1===0?1:e,(e-1)%20+1,date('2026-01-01',Math.floor(i/150)),9,17,8]}));
ins('expenses',['expense_id','branch_id','expense_on','expense_type','description','amount_kzt','currency_code','reference_code'],Array.from({length:250},(_,i)=>[i+1,i%20+1,date('2026-01-01',i%300),['Жалдау','Коммуналдық','Жарнама','Тасымал'][i%4],`${cities[i%10][0]} операциялық шығыны`,12000+(i%7)*2500,'KZT',`EXP-${String(i+1).padStart(5,'0')}`]));
fs.writeFileSync('database/02_insert_data.sql',rows.join('\n')+'\n','utf8');

