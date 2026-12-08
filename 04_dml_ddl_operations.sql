-- 4-кезең. Оқу операциялары жеке уақытша кестеде орындалады; негізгі деректер өзгермейді.
DROP TABLE IF EXISTS demo_inventory;
CREATE TABLE demo_inventory (
 demo_id integer PRIMARY KEY,
 product_name varchar(80) NOT NULL,
 quantity integer NOT NULL CHECK (quantity >= 0),
 unit_price_kzt numeric(12,2) NOT NULL CHECK (unit_price_kzt > 0),
 status varchar(12) NOT NULL DEFAULT 'active'
);
INSERT INTO demo_inventory (demo_id,product_name,quantity,unit_price_kzt) VALUES
 (1,'Алматы алмасы',15,1200),(2,'Қазақ балы',8,2800),(3,'Ақтөбе ұны',20,1600);

-- Бірінші UPDATE: қорды толықтыру.
UPDATE demo_inventory SET quantity=quantity+5 WHERE demo_id=1;
-- Екінші UPDATE: бір тауардың бағасын түзету.
UPDATE demo_inventory SET unit_price_kzt=3000 WHERE demo_id=2;
-- Бірінші ALTER TABLE: жаңа баған қосу.
ALTER TABLE demo_inventory ADD COLUMN note varchar(100) NOT NULL DEFAULT 'Оқу үлгісі';
-- Екінші ALTER TABLE: шектеу қосу.
ALTER TABLE demo_inventory ADD CONSTRAINT demo_status_check CHECK (status IN ('active','archived'));
-- DELETE: тек сынақ жолы.
DELETE FROM demo_inventory WHERE demo_id=3;
SELECT demo_id,product_name,quantity,unit_price_kzt,note FROM demo_inventory ORDER BY demo_id;
-- DROP TABLE: сынақ кестесін тазалау.
DROP TABLE demo_inventory;

