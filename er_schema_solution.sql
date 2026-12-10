-- =====================================================================
-- INF2203 Workshop ER-Diagram — เฉลยการแปลง ERD เป็น Relational Schema
-- กรณีศึกษา: วิสาหกิจชุมชนทอผ้าไหมบ้านแม่บุญมี อ.เสลภูมิ จ.ร้อยเอ็ด
-- ใช้ตรวจงานขั้นที่ 7 หรือสาธิตหลังจบ workshop (ทดสอบแล้วบน PostgreSQL 16)
-- =====================================================================
DROP SCHEMA IF EXISTS ws_er CASCADE;
CREATE SCHEMA ws_er;
SET search_path TO ws_er;

-- กฎ R2: เอนติตี้ปกติ → ตาราง (coordinator_id เพิ่ม FK ภายหลัง เพราะอ้างถึงกันไปมา)
CREATE TABLE village (
    village_id     VARCHAR(4)  PRIMARY KEY,
    village_name   VARCHAR(60) NOT NULL,
    coordinator_id VARCHAR(5)  UNIQUE          -- ความสัมพันธ์ 1:1 "ประสานงาน" (UNIQUE = ฝั่งละไม่เกิน 1)
);

-- Composite attribute (ชื่อ, ที่อยู่) → แตกเป็นคอลัมน์ย่อย
-- Derived attribute (อายุ) → ไม่เก็บ คำนวณใน VIEW
-- Unary 1:N "พี่เลี้ยง" → FK ชี้กลับตารางตัวเอง
CREATE TABLE member (
    member_id   VARCHAR(5)  PRIMARY KEY,
    first_name  VARCHAR(40) NOT NULL,
    last_name   VARCHAR(40) NOT NULL,
    house_no    VARCHAR(10),
    moo         INT,
    tambon      VARCHAR(40),
    birth_date  DATE NOT NULL,
    village_id  VARCHAR(4) NOT NULL REFERENCES village(village_id),  -- Total participation → NOT NULL
    mentor_id   VARCHAR(5) REFERENCES member(member_id)               -- Partial → NULL ได้
);
ALTER TABLE village ADD FOREIGN KEY (coordinator_id) REFERENCES member(member_id);

-- Multivalued attribute (เบอร์โทร) → ตารางใหม่
CREATE TABLE member_phone (
    member_id VARCHAR(5)  REFERENCES member(member_id) ON DELETE CASCADE,
    phone     VARCHAR(15),
    PRIMARY KEY (member_id, phone)
);

CREATE TABLE pattern (
    pattern_id      VARCHAR(4)  PRIMARY KEY,
    pattern_name    VARCHAR(60) NOT NULL,
    price_per_meter NUMERIC(8,2) NOT NULL CHECK (price_per_meter > 0)
);

-- 1:N สองเส้น (ทอ, ใช้ลาย) → FK อยู่ฝั่ง N
CREATE TABLE silk_piece (
    piece_id      VARCHAR(6) PRIMARY KEY,
    length_m      NUMERIC(4,1) NOT NULL,
    sale_price    NUMERIC(9,2),
    finished_date DATE,
    member_id     VARCHAR(5) NOT NULL REFERENCES member(member_id),
    pattern_id    VARCHAR(4) NOT NULL REFERENCES pattern(pattern_id)
);

CREATE TABLE yarn     (yarn_id VARCHAR(4) PRIMARY KEY, yarn_type VARCHAR(40) NOT NULL, color VARCHAR(20));
CREATE TABLE supplier (supplier_id VARCHAR(4) PRIMARY KEY, supplier_name VARCHAR(60) NOT NULL, province VARCHAR(40));

-- Ternary (N-ary) "ซื้อเส้นไหม" → ตารางใหม่ ที่มี FK ครบทั้ง 3 ฝั่ง + แอททริบิวต์ของความสัมพันธ์
CREATE TABLE yarn_purchase (
    member_id     VARCHAR(5) REFERENCES member(member_id),
    yarn_id       VARCHAR(4) REFERENCES yarn(yarn_id),
    supplier_id   VARCHAR(4) REFERENCES supplier(supplier_id),
    purchase_date DATE,
    qty_kg        NUMERIC(6,2) NOT NULL CHECK (qty_kg > 0),
    PRIMARY KEY (member_id, yarn_id, supplier_id, purchase_date)
);

CREATE TABLE customer (customer_id VARCHAR(5) PRIMARY KEY, customer_name VARCHAR(60) NOT NULL, phone VARCHAR(15));

CREATE TABLE orders (
    order_id    VARCHAR(6) PRIMARY KEY,
    order_date  DATE NOT NULL,
    customer_id VARCHAR(5) NOT NULL REFERENCES customer(customer_id)
);

-- M:N "สั่งลาย" → ตารางเชื่อม (Associative table) PK = FK ทั้งสองฝั่ง + แอททริบิวต์ จำนวนเมตร
CREATE TABLE order_item (
    order_id   VARCHAR(6) REFERENCES orders(order_id) ON DELETE CASCADE,
    pattern_id VARCHAR(4) REFERENCES pattern(pattern_id),
    meters     NUMERIC(5,1) NOT NULL CHECK (meters > 0),
    PRIMARY KEY (order_id, pattern_id)
);

-- Weak entity "งวดชำระ" → PK = PK ของเจ้าของ + Partial key (งวดที่)
CREATE TABLE payment (
    order_id       VARCHAR(6) REFERENCES orders(order_id) ON DELETE CASCADE,
    installment_no INT CHECK (installment_no > 0),
    pay_date       DATE NOT NULL,
    amount         NUMERIC(9,2) NOT NULL CHECK (amount > 0),
    PRIMARY KEY (order_id, installment_no)
);

-- Derived attributes → VIEW
CREATE VIEW member_age AS
SELECT member_id, first_name, last_name,
       EXTRACT(YEAR FROM age(CURRENT_DATE, birth_date))::INT AS age
FROM member;

CREATE VIEW order_total AS
SELECT o.order_id, o.order_date, c.customer_name,
       SUM(i.meters * p.price_per_meter) AS total_amount
FROM orders o
JOIN customer c   USING (customer_id)
JOIN order_item i USING (order_id)
JOIN pattern p    USING (pattern_id)
GROUP BY o.order_id, o.order_date, c.customer_name;

-- ---------------------------------------------------------------------
-- ข้อมูลตัวอย่างสำหรับทดสอบ
-- ---------------------------------------------------------------------
INSERT INTO village (village_id, village_name) VALUES ('V01','บ้านหนองแวง'), ('V02','บ้านโพนทอง');
INSERT INTO member VALUES
 ('M001','บุญมี','ทองคำ','12',3,'ขวัญเมือง','1968-04-02','V01',NULL),
 ('M002','สายใจ','ศรีสวัสดิ์','45',3,'ขวัญเมือง','1980-09-15','V01','M001'),
 ('M003','คำปุน','แสงจันทร์','7',5,'นาเลิง','1975-01-20','V02',NULL),
 ('M004','น้ำฝน','ใจดี','88',5,'นาเลิง','2001-06-30','V02','M003');
UPDATE village SET coordinator_id='M001' WHERE village_id='V01';
UPDATE village SET coordinator_id='M003' WHERE village_id='V02';
INSERT INTO member_phone VALUES ('M001','0811111111'),('M001','043555555'),('M002','0822222222');
INSERT INTO pattern VALUES ('P01','ลายนาค',850),('P02','ลายดอกแก้ว',700),('P03','ลายหมี่ขอ',600);
INSERT INTO silk_piece VALUES ('S0001',4.0,3400,'2026-10-20','M002','P01'),('S0002',2.0,1400,'2026-11-01','M004','P02');
INSERT INTO yarn VALUES ('Y01','ไหมพื้นบ้าน','ขาว'),('Y02','ไหมย้อมคราม','น้ำเงิน');
INSERT INTO supplier VALUES ('SP1','สหกรณ์หม่อนไหมสุรินทร์','สุรินทร์'),('SP2','ร้านไหมทองเสลภูมิ','ร้อยเอ็ด');
INSERT INTO yarn_purchase VALUES ('M002','Y01','SP1','2026-09-01',2.5),('M002','Y02','SP2','2026-09-01',1.0);
INSERT INTO customer VALUES ('C01','คุณสายทอง','0899999999'),('C02','ร้าน Roi Et Craft','043512345');
INSERT INTO orders VALUES ('OR001','2026-11-02','C01'),('OR002','2026-11-10','C02');
INSERT INTO order_item VALUES ('OR001','P01',4),('OR001','P03',2),('OR002','P02',10);
INSERT INTO payment VALUES ('OR001',1,'2026-11-02',2000),('OR001',2,'2026-12-02',2600),
                           ('OR002',1,'2026-11-10',3500);   -- งวดที่ 1 ซ้ำได้ เพราะคนละใบสั่งซื้อ

SELECT * FROM member_age ORDER BY member_id;
SELECT * FROM order_total ORDER BY order_id;

-- ทดสอบข้อจำกัด (ทุกคำสั่งต้อง ERROR) — เปิดคอมเมนต์ทีละบรรทัด
-- INSERT INTO member VALUES ('M009','ทดสอบ','ไม่มีหมู่บ้าน',NULL,NULL,NULL,'2000-01-01',NULL,NULL); -- total participation
-- UPDATE village SET coordinator_id='M001' WHERE village_id='V02';                                -- 1:1 (UNIQUE)
-- INSERT INTO payment VALUES ('OR001',1,'2026-12-20',100);                                         -- งวดซ้ำในใบเดียวกัน
-- INSERT INTO order_item VALUES ('OR999','P01',1);                                                 -- FK ใบสั่งซื้อไม่มีจริง
