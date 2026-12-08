# TechMarket E-Commerce Analytics

Қазақстандағы 10 қала, 20 филиал және 20 қоймаға арналған PostgreSQL оқу жобасы. 25 кесте сатылымды, сатып алуды, қорды, төлемді, қайтарымды және шығынды біріктіреді. Барлық ақша сомасы KZT.

## Құрылым

- `database/` — 25 кестенің DDL сұлбасы, толық seed, қосымша индекстер және қайталанатын генератор.
- `queries/` — алты тақырыптық SQL файлы.
- `results/query_results/` — PostgreSQL-де орындалған алты файлдың нақты мәтіндік нәтижелері.
- `results/analysis_summary.md` — негізгі көрсеткіштер.
- `docs/` — жоба сипаттамасы, дерекқор құжаттамасы, ERD, қорытынды есеп және оларды қайта жасайтын скрипттер.
- `presentation/` — алты беттік қазақша таныстырылым PDF.

## Таза базада іске қосу

UTF-8 кодтауымен бос PostgreSQL базасын жасаңыз. Репозиторий түбінен:

```powershell
psql -X -v ON_ERROR_STOP=1 -d techmarket -f database/01_create_tables.sql
psql -X -v ON_ERROR_STOP=1 -d techmarket -f database/02_insert_data.sql
psql -X -v ON_ERROR_STOP=1 -d techmarket -f database/03_constraints.sql
Get-ChildItem queries/*.sql | Sort-Object Name | ForEach-Object {
  psql -X -v ON_ERROR_STOP=1 -P pager=off -d techmarket -f $_.FullName
}
```

Сұлба файлы кестелерді қайта құрады, сондықтан деректерді қайта енгізер алдында алдымен оны орындаңыз. Seed файлын қайта шығару үшін `node database/generate_data.js` қолданыңыз. `queries/05_case_update_delete.sql` өзгерістерді транзакция ішінде көрсетіп, `ROLLBACK` арқылы қайтарады.

## Тексеру

```sql
SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE';
SELECT COUNT(*) FROM warehouse_stock;
SELECT warehouse_id, COUNT(DISTINCT product_id) FROM warehouse_stock GROUP BY warehouse_id ORDER BY warehouse_id;
SELECT COUNT(*) FROM stock_movements;
SELECT COUNT(*) FROM returns;
```

Күтілетін нәтиже: 25 кесте; 1 600 қойма қалдығы, әр қоймада 80 өнім; 800 қор қозғалысы; 240 қайтарым. Толық қаржылық талдау [қорытындыда](results/analysis_summary.md) және [бизнес сұраныстарында](queries/06_business_analysis.sql) берілген.

## Құжаттарды қайта жасау

`pwsh -File docs/build_erd.ps1` ERD PNG файлын қайта жасайды. ReportLab орнатылған Python ортасында `python docs/build_pdfs.py` екі PDF файлын қайта жасайды; Windows жүйесінде `C:/Windows/Fonts/DejaVuSans.ttf` және қалың қаріп нұсқасы қажет.

Seed синтетикалық: қайтарым үлесі мен операциялық шығындар әдейі жоғары. Оларды нақты бизнес болжамы ретінде қолданбаңыз.
