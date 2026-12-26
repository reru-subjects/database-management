-- =====================================================================
-- INF2203 Workshop SQL บน Oracle : ระบบยืม-คืนอุปกรณ์ — ส่วน B : DML
-- เฉลยสำหรับอาจารย์ · รันด้วยผู้ใช้ BORROW_OWNER ต่อจาก 01_ddl.sql
-- ⚠ Oracle ไม่ COMMIT ให้อัตโนมัติ (SQL Developer ปิด Auto-commit เป็นค่าเริ่มต้น)
-- =====================================================================

-- B1 INSERT : ข้อมูลจาก External Entity -------------------------------------
INSERT INTO staff VALUES ('STF01', 'สมศักดิ์', 'ใจดี',   'นักวิชาการโสตทัศนศึกษา');
INSERT INTO staff VALUES ('STF02', 'มาลัย',  'ขยันยิ่ง', 'เจ้าหน้าที่ห้องปฏิบัติการ');

INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66001', 'กานดา', 'ใจงาม', 'เทคโนโลยีสารสนเทศ', '0811111111', 'kanda@borrow.example.ac.th');
INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66002', 'ธนพล', 'รักเรียน', 'มัลติมีเดีย', '0822222222', 'thanaphon@borrow.example.ac.th');
INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66003', 'ปิยะ', 'ตั้งใจ', 'วิทยาการคอมพิวเตอร์', NULL, 'piya@borrow.example.ac.th');
INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66004', 'มณี', 'สดใส', 'เทคโนโลยีสารสนเทศ', '0844444444', 'manee@borrow.example.ac.th');

-- B2 INSERT : อุปกรณ์ (ไม่ระบุ status → ได้ DEFAULT 'พร้อมใช้') -----------------------
INSERT INTO equipment (equip_id, equip_name, category, serial_no, purchase_date)
VALUES ('EQ001', 'โน้ตบุ๊ก Acer Aspire 5', 'คอมพิวเตอร์', 'NB-2024-001', DATE '2024-06-01');
INSERT INTO equipment (equip_id, equip_name, category, serial_no, purchase_date)
VALUES ('EQ002', 'โปรเจกเตอร์ Epson EB-X51', 'ภาพและเสียง', 'PJ-2023-014', DATE '2023-08-15');
INSERT INTO equipment (equip_id, equip_name, category, serial_no, purchase_date)
VALUES ('EQ003', 'กล้อง Canon EOS M50', 'ภาพและเสียง', 'CM-2022-007', DATE '2022-11-20');
INSERT INTO equipment (equip_id, equip_name, category, serial_no, purchase_date)
VALUES ('EQ004', 'ขาตั้งกล้อง', 'ภาพและเสียง', 'TP-2022-010', DATE '2022-11-20');
INSERT INTO equipment (equip_id, equip_name, category, serial_no, purchase_date)
VALUES ('EQ005', 'ไมโครโฟนไร้สาย', 'ภาพและเสียง', 'MC-2025-003', DATE '2025-01-10');
INSERT INTO equipment (equip_id, equip_name, category, serial_no, purchase_date)
VALUES ('EQ006', 'ชุดบอร์ด Arduino', 'อิเล็กทรอนิกส์', 'AR-2025-021', DATE '2025-03-05');

-- B3 INSERT : บันทึกการยืม (loan_id สร้างอัตโนมัติจาก IDENTITY) -----------------
-- ใช้วันที่ "เทียบกับวันนี้" เพื่อให้ผลเหมือนกันไม่ว่าจะทำใบงานวันไหน
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66001', 'EQ001', 'STF01', TRUNC(SYSDATE) - 10, TRUNC(SYSDATE) - 3);   -- เกินกำหนด 3 วัน
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66002', 'EQ003', 'STF01', TRUNC(SYSDATE) - 5,  TRUNC(SYSDATE) + 2);   -- ยังไม่ถึงกำหนด
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66002', 'EQ004', 'STF02', TRUNC(SYSDATE) - 5,  TRUNC(SYSDATE) + 2);
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66003', 'EQ002', 'STF02', TRUNC(SYSDATE) - 8,  TRUNC(SYSDATE) - 1);   -- เกินกำหนด 1 วัน
-- ไม่ระบุ loan_date → ได้ DEFAULT วันนี้
INSERT INTO loan (student_id, equip_id, staff_id, due_date)
VALUES ('66001', 'EQ006', 'STF01', TRUNC(SYSDATE) + 7);

-- อุปกรณ์ที่ถูกยืมต้องเปลี่ยนสถานะ
UPDATE equipment SET status = 'ถูกยืม' WHERE equip_id IN ('EQ001','EQ002','EQ003','EQ004','EQ006');

COMMIT;   -- ยืนยันข้อมูลชุดแรก (ผู้ใช้อื่นจะเห็นข้อมูลหลัง COMMIT เท่านั้น)

-- B4 ทดสอบข้อจำกัด : รันทีละคำสั่ง คาดว่าจะ ERROR ทุกข้อ ---------------------------
-- INSERT INTO loan (student_id, equip_id, staff_id, due_date) VALUES ('66001','EQ999','STF01', TRUNC(SYSDATE)+3);   -- ORA-02291 (FK_LOAN_EQUIP)
-- INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date) VALUES ('66004','EQ005','STF01', TRUNC(SYSDATE), TRUNC(SYSDATE)-1);  -- ORA-02290 (CHK_LOAN_DUE)
-- UPDATE equipment SET status = 'หาย' WHERE equip_id = 'EQ005';                                                     -- ORA-02290 (CHK_EQUIP_STATUS)
-- INSERT INTO staff VALUES ('STF01', 'ซ้ำ', 'ซ้ำ', NULL);                                                            -- ORA-00001 (PK_STAFF)

-- B5 UPDATE + Transaction : บันทึกการคืน (2 ตารางต้องสำเร็จพร้อมกัน) ---------------
UPDATE loan
   SET return_date = TRUNC(SYSDATE), status = 'คืนแล้ว', note = 'สภาพปกติ'
 WHERE student_id = '66002' AND equip_id = 'EQ003' AND return_date IS NULL;
UPDATE equipment SET status = 'พร้อมใช้' WHERE equip_id = 'EQ003';
COMMIT;

-- B6 SELECT ---------------------------------------------------------------
-- 6.1 อุปกรณ์ที่ว่าง (ผ่าน VIEW)  → EQ003, EQ005
SELECT * FROM v_equipment_available ORDER BY equip_id;

-- 6.2 รายการยืมทั้งหมด พร้อมชื่อนักศึกษา อุปกรณ์ และเจ้าหน้าที่ผู้บันทึก
SELECT l.loan_id, s.first_name AS student, e.equip_name, st.first_name AS staff,
       l.loan_date, l.due_date, l.status
FROM loan l
JOIN student   s  ON s.student_id = l.student_id
JOIN equipment e  ON e.equip_id   = l.equip_id
JOIN staff     st ON st.staff_id  = l.staff_id
ORDER BY l.loan_id;

-- 6.3 จำนวนครั้งที่ยืมของนักศึกษาแต่ละคน (คนที่ไม่เคยยืมต้องแสดง 0)
SELECT s.student_id, s.first_name, COUNT(l.loan_id) AS loans
FROM student s
LEFT JOIN loan l ON l.student_id = s.student_id
GROUP BY s.student_id, s.first_name
ORDER BY s.student_id;
-- 66001=2, 66002=2, 66003=1, 66004=0

-- 6.4 นักศึกษาที่ยืมมากกว่า 1 ครั้ง (HAVING)  → 66001, 66002
SELECT student_id, COUNT(*) AS loans
FROM loan
GROUP BY student_id
HAVING COUNT(*) > 1
ORDER BY student_id;

-- 6.5 รายการค้างคืนเกินกำหนด (ผ่าน VIEW)  → 66001 (3 วัน), 66003 (1 วัน)
SELECT student_id, student_name, equip_name, days_late FROM v_overdue ORDER BY days_late DESC;

-- 6.6 ประเภทอุปกรณ์ที่มีจำนวนมากที่สุด 1 อันดับ (FETCH FIRST แทน LIMIT ของ PostgreSQL/MySQL)
SELECT category, COUNT(*) AS n
FROM equipment
GROUP BY category
ORDER BY n DESC
FETCH FIRST 1 ROWS ONLY;
-- ภาพและเสียง = 4

-- B7 DELETE ---------------------------------------------------------------
-- 7.1 ลบนักศึกษาที่มีประวัติการยืม → ERROR ORA-02292 (child record found)
-- DELETE FROM student WHERE student_id = '66001';
-- 7.2 ลบนักศึกษาที่ไม่เคยยืม แล้วยกเลิกด้วย ROLLBACK
DELETE FROM student WHERE student_id = '66004';
SELECT COUNT(*) AS students_after_delete FROM student;     -- 3
ROLLBACK;
SELECT COUNT(*) AS students_after_rollback FROM student;   -- 4

-- B8 ลืม WHERE แล้วกู้คืน ---------------------------------------------------------
UPDATE equipment SET status = 'ส่งซ่อม';                    -- พลาด! ทุกเครื่องเป็นส่งซ่อม
SELECT status, COUNT(*) FROM equipment GROUP BY status;     -- ส่งซ่อม 6
ROLLBACK;                                                   -- กู้คืน
SELECT status, COUNT(*) FROM equipment GROUP BY status ORDER BY status;   -- ถูกยืม 4, พร้อมใช้ 2
-- ⚠ ถ้ารันคำสั่ง DDL (เช่น CREATE/ALTER) ก่อน ROLLBACK จะกู้ไม่ได้ เพราะ DDL สั่ง COMMIT ให้เอง
