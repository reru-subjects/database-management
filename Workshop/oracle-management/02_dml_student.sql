-- =====================================================================
-- INF2203 Workshop SQL บน Oracle : ระบบยืม-คืนอุปกรณ์ — ส่วน B : DML
-- ชื่อ-นามสกุล ______________________  รหัสนักศึกษา _____________
-- เชื่อมต่อด้วยผู้ใช้ BORROW_OWNER ต่อจาก 01_ddl_student.sql
-- ⚠ Oracle ไม่ COMMIT ให้อัตโนมัติ ถ้าไม่ COMMIT ผู้ใช้อื่นจะไม่เห็นข้อมูล
-- =====================================================================

-- B1 INSERT ข้อมูลจาก External Entity ---------------------------------------
INSERT INTO staff VALUES ('STF01', 'สมศักดิ์', 'ใจดี',   'นักวิชาการโสตทัศนศึกษา');
-- B1.1 เขียนเอง: เพิ่มเจ้าหน้าที่ STF02 มาลัย ขยันยิ่ง เจ้าหน้าที่ห้องปฏิบัติการ


INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66001', 'กานดา', 'ใจงาม', 'เทคโนโลยีสารสนเทศ', '0811111111', 'kanda@borrow.example.ac.th');
INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66002', 'ธนพล', 'รักเรียน', 'มัลติมีเดีย', '0822222222', 'thanaphon@borrow.example.ac.th');
-- B1.2 เติมช่อง: ปิยะยังไม่มีเบอร์โทร
INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66003', 'ปิยะ', 'ตั้งใจ', 'วิทยาการคอมพิวเตอร์', ____, 'piya@borrow.example.ac.th');
INSERT INTO student (student_id, first_name, last_name, major, phone, email)
VALUES ('66004', 'มณี', 'สดใส', 'เทคโนโลยีสารสนเทศ', '0844444444', 'manee@borrow.example.ac.th');

-- B2 INSERT อุปกรณ์ (ไม่ระบุ status → ได้ DEFAULT) ------------------------------
-- B2.1 เติมช่อง: วันที่ใน Oracle เขียนแบบ DATE 'ปปปป-ดด-วว'
INSERT INTO equipment (equip_id, equip_name, category, serial_no, purchase_date)
VALUES ('EQ001', 'โน้ตบุ๊ก Acer Aspire 5', 'คอมพิวเตอร์', 'NB-2024-001', ____ '2024-06-01');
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

-- B3 INSERT การยืม (ไม่ต้องใส่ loan_id — IDENTITY สร้างให้) ---------------------------
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66001', 'EQ001', 'STF01', TRUNC(SYSDATE) - 10, TRUNC(SYSDATE) - 3);
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66002', 'EQ003', 'STF01', TRUNC(SYSDATE) - 5,  TRUNC(SYSDATE) + 2);
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66002', 'EQ004', 'STF02', TRUNC(SYSDATE) - 5,  TRUNC(SYSDATE) + 2);
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date)
VALUES ('66003', 'EQ002', 'STF02', TRUNC(SYSDATE) - 8,  TRUNC(SYSDATE) - 1);
-- B3.1 เขียนเอง: กานดา (66001) ยืม EQ006 วันนี้ (ไม่ระบุ loan_date) กำหนดคืนอีก 7 วัน เจ้าหน้าที่ STF01


-- B3.2 เติมช่อง: เปลี่ยนสถานะอุปกรณ์ที่ถูกยืมทั้ง 5 ชิ้น แล้วยืนยันข้อมูล
UPDATE equipment SET status = ____ WHERE equip_id ____ ('EQ001','EQ002','EQ003','EQ004','EQ006');
____;

-- B4 ทดสอบข้อจำกัด : รันทีละคำสั่ง จดรหัส ORA- และชื่อข้อจำกัดลงใบงาน ---------------
INSERT INTO loan (student_id, equip_id, staff_id, due_date) VALUES ('66001','EQ999','STF01', TRUNC(SYSDATE)+3);
INSERT INTO loan (student_id, equip_id, staff_id, loan_date, due_date) VALUES ('66004','EQ005','STF01', TRUNC(SYSDATE), TRUNC(SYSDATE)-1);
UPDATE equipment SET status = 'หาย' WHERE equip_id = 'EQ005';
INSERT INTO staff VALUES ('STF01', 'ซ้ำ', 'ซ้ำ', NULL);

-- B5 บันทึกการคืน : 2 คำสั่งต้องสำเร็จพร้อมกัน ---------------------------------------
-- B5.1 เติมช่อง: ธนพล (66002) คืนกล้อง EQ003 วันนี้ หมายเหตุ 'สภาพปกติ'
UPDATE loan
   SET return_date = ____, status = ____, note = 'สภาพปกติ'
 WHERE student_id = '66002' AND equip_id = 'EQ003' AND return_date ____ NULL;
-- B5.2 เขียนเอง: เปลี่ยนสถานะ EQ003 กลับเป็น 'พร้อมใช้' แล้ว COMMIT



-- B6 SELECT ---------------------------------------------------------------
-- B6.1 อุปกรณ์ที่ว่าง
SELECT * FROM v_equipment_available ORDER BY equip_id;

-- B6.2 เติมช่อง: รายการยืมพร้อมชื่อนักศึกษา อุปกรณ์ และเจ้าหน้าที่
SELECT l.loan_id, s.first_name AS student, e.equip_name, st.first_name AS staff,
       l.loan_date, l.due_date, l.status
FROM loan l
JOIN student   s  ON s.student_id = ____
JOIN equipment e  ON e.equip_id   = l.equip_id
JOIN staff     st ON st.staff_id  = ____
ORDER BY l.loan_id;

-- B6.3 เติมช่อง: จำนวนครั้งที่ยืมของนักศึกษาทุกคน (คนที่ไม่เคยยืมต้องได้ 0)
SELECT s.student_id, s.first_name, COUNT(l.loan_id) AS loans
FROM student s
____ JOIN loan l ON l.student_id = s.student_id
GROUP BY s.student_id, s.first_name
ORDER BY s.student_id;

-- B6.4 เขียนเอง: รหัสนักศึกษาที่ยืมมากกว่า 1 ครั้ง (GROUP BY + HAVING)


-- B6.5 รายการค้างคืนเกินกำหนด
SELECT student_id, student_name, equip_name, days_late FROM v_overdue ORDER BY days_late DESC;

-- B6.6 เติมช่อง: ประเภทอุปกรณ์ที่มีจำนวนมากที่สุด 1 อันดับ
SELECT category, COUNT(*) AS n
FROM equipment
GROUP BY category
ORDER BY n DESC
____ ____ 1 ROWS ONLY;

-- B7 DELETE + ROLLBACK ----------------------------------------------------
-- B7.1 คาดว่าจะ ERROR: ลบนักศึกษาที่มีประวัติการยืม
DELETE FROM student WHERE student_id = '66001';
-- B7.2 ลบนักศึกษาที่ไม่เคยยืม แล้วยกเลิก
DELETE FROM student WHERE student_id = '66004';
SELECT COUNT(*) AS students_after_delete FROM student;
____;
SELECT COUNT(*) AS students_after_rollback FROM student;

-- B8 ลืม WHERE แล้วกู้คืน -----------------------------------------------------
UPDATE equipment SET status = 'ส่งซ่อม';
SELECT status, COUNT(*) FROM equipment GROUP BY status;
ROLLBACK;
SELECT status, COUNT(*) FROM equipment GROUP BY status ORDER BY status;
