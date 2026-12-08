# Қазақстандағы көп филиалды ритейл аналитикасы — CASE 25

PostgreSQL негізіндегі 25 кестелі оқу жобасы. Барлық түсіндірме мен құжаттама қазақ тілінде; кесте мен баған атаулары ағылшынша `snake_case`. Seed деректері Қазақстанның 10 қаласы, 20 филиал, KZT бағалары және жергілікті атауларды қамтиды.

## Іске қосу

PostgreSQL 18 және `psql` қажет. UTF-8 кодтауы бар **таза дерекқор** жасаңыз, содан кейін репозиторий түбінде:

```powershell
psql -X -v ON_ERROR_STOP=1 -d retail_case25 -f 01_schema_ddl.sql
psql -X -v ON_ERROR_STOP=1 -d retail_case25 -f 02_seed_data.sql
psql -X -v ON_ERROR_STOP=1 -d retail_case25 -f 03_analytical_queries.sql
psql -X -v ON_ERROR_STOP=1 -d retail_case25 -f 04_dml_ddl_operations.sql
```

Алғашқы файл 25 жоба кестесін қайта құрады. Сол себепті **қайта іске қосқанда** алдымен `01_schema_ddl.sql`, одан кейін seed файлын орындаңыз. `03_analytical_queries.sql` тек оқиды; `04_dml_ddl_operations.sql` сынақ кестесін құрып, жаңартып, жояды және негізгі деректерді қозғамайды. Seed-ті қайта шығару қажет болса, `node generate_seed.js` іске қосыңыз.

## Тексеру

Кесте санын және негізгі жазба көлемін тексеріңіз:

```sql
SELECT COUNT(*) AS table_count FROM information_schema.tables
WHERE table_schema='public' AND table_type='BASE TABLE';
SELECT COUNT(*) AS orders_count FROM orders;
SELECT COUNT(*) AS order_items_count FROM order_items;
SELECT COUNT(*) AS returns_count FROM returns;
SELECT COUNT(*) AS expenses_count FROM expenses;
SELECT COUNT(*) AS demo_count FROM information_schema.tables
WHERE table_schema='public' AND table_name='demo_inventory';
```

Күтілетін нәтижелер: **25 кесте**, **400 тапсырыс**, **800 сату жолы**, **240 қайтарым**, **250 шығын**, **0 сынақ кестесі**. Төленген әрі аяқталған тапсырыс саны — **320**. Аналитикадағы жалпы P&L: сатылым **5 366 112**, қайтарым **1 341 564**, сату құны **2 985 600**, жарамды қайтарым құны **497 600**, шығын **4 862 500**, пайда **−3 325 952 KZT**.

## Файлдар

- `01_schema_ddl.sql` — 25 кестенің 3NF сұлбасы және шектеулері.
- `02_seed_data.sql` — тұрақты тест деректері; `generate_seed.js` оларды қайта құрады.
- `03_analytical_queries.sql` — 8 сүзу, 5 жалпы агрегаттау, 5 топтау, 5 `WHERE`/`GROUP BY`/`HAVING`, 8 JOIN, 4 CASE және CASE 25 есебі.
- `04_dml_ddl_operations.sql` — қауіпсіз UPDATE, DELETE, ALTER және DROP үлгілері.
- `erd_diagram.md` — Mermaid ERD, DBML және байланыстар.
- `TECHNICAL_REPORT.md` — деректер сөздігі, SQL түсіндірмесі және 10 нақты қорытынды.
- `PRESENTATION_OUTLINE.md` — 10 слайдтық қорғау жоспары.

Бұл синтетикалық оқу деректері: қайтарым үлесі әдейі жоғары (240/320 = 75%), ал операциялық шығындар зиян сценарийін көрсетеді.

