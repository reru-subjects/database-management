-- =====================================================================
-- INF2203 Workshop SQL บน Oracle : ระบบยืม-คืนอุปกรณ์ — ส่วน C : DCL
-- ชื่อ-นามสกุล ______________________  รหัสนักศึกษา _____________
-- ไฟล์นี้รัน 5 ช่วง ด้วยผู้ใช้ต่างกัน ให้สร้าง Connection ใน SQL Developer ช่วงละ 1 อัน
-- External Entity (นักศึกษา, เจ้าหน้าที่) → ROLE ในฐานข้อมูล
-- =====================================================================

-- ---------------------------------------------------------------------
-- C1  [เชื่อมต่อด้วย SYSTEM]  สร้าง role และผู้ใช้
-- ---------------------------------------------------------------------
-- เติมช่อง: role ของ External Entity ทั้ง 2
CREATE ROLE ____;
CREATE ROLE borrow_student_role;

CREATE USER stf01    IDENTIFIED BY "Lab#Stf2026";
CREATE USER std66001 IDENTIFIED BY "Lab#Std2026";
CREATE USER std66002 IDENTIFIED BY "Lab#Std2026";

-- เติมช่อง: สิทธิ์ระบบที่ทำให้ "ล็อกอินได้"
GRANT ____ ____ TO stf01, std66001, std66002;
GRANT borrow_staff_role   TO ____;
GRANT ____ TO std66001, std66002;

-- ---------------------------------------------------------------------
-- C2  [เชื่อมต่อด้วย BORROW_OWNER]  ให้สิทธิ์ตามตารางสิทธิ์ในใบงาน
-- ---------------------------------------------------------------------
GRANT SELECT ON student   TO borrow_staff_role;
GRANT SELECT ON staff     TO borrow_staff_role;
GRANT SELECT ON equipment TO borrow_staff_role;
GRANT SELECT ON loan      TO borrow_staff_role;
GRANT SELECT ON v_overdue TO borrow_staff_role;
-- C2.1 เติมช่อง: เจ้าหน้าที่บันทึกการยืมได้
GRANT ____ ON loan TO borrow_staff_role;
-- C2.2 เติมช่อง: เจ้าหน้าที่แก้ได้ "เฉพาะ" 3 คอลัมน์ของการคืน
GRANT UPDATE (____, ____, ____) ON loan TO borrow_staff_role;
-- C2.3 เขียนเอง: เจ้าหน้าที่เพิ่มอุปกรณ์ได้ และแก้ได้เฉพาะคอลัมน์ status ของ equipment


-- C2.4 เขียนเอง: นักศึกษาดู v_equipment_available และ v_my_loans ได้



-- ตรวจสิทธิ์ที่ให้ไป
SELECT grantee, table_name, privilege FROM user_tab_privs_made ORDER BY grantee, table_name, privilege;
SELECT grantee, table_name, column_name, privilege FROM user_col_privs_made ORDER BY grantee, table_name, column_name;

-- ---------------------------------------------------------------------
-- C3  [เชื่อมต่อด้วย STF01 / Lab#Stf2026]  ทดสอบสิทธิ์เจ้าหน้าที่ (บันทึกผลในใบงาน)
-- ---------------------------------------------------------------------
SELECT student_id, student_name, equip_name, days_late FROM borrow_owner.v_overdue;            -- C3.1
INSERT INTO borrow_owner.loan (student_id, equip_id, staff_id, due_date)
VALUES ('66004', 'EQ005', 'STF01', TRUNC(SYSDATE) + 3);                                          -- C3.2
UPDATE borrow_owner.equipment SET status = 'ถูกยืม' WHERE equip_id = 'EQ005';
UPDATE borrow_owner.loan SET return_date = TRUNC(SYSDATE), status = 'คืนแล้ว'
 WHERE student_id = '66001' AND equip_id = 'EQ001' AND return_date IS NULL;                     -- C3.3
UPDATE borrow_owner.equipment SET status = 'พร้อมใช้' WHERE equip_id = 'EQ001';
COMMIT;
UPDATE borrow_owner.loan SET due_date = TRUNC(SYSDATE) + 30 WHERE student_id = '66003';         -- C3.4
DELETE FROM borrow_owner.loan WHERE student_id = '66003';                                       -- C3.5
UPDATE borrow_owner.equipment SET equip_name = 'ชื่อใหม่' WHERE equip_id = 'EQ005';              -- C3.6

-- ---------------------------------------------------------------------
-- C4  [เชื่อมต่อด้วย STD66001 / Lab#Std2026]  ทดสอบสิทธิ์นักศึกษา
-- ---------------------------------------------------------------------
SELECT * FROM borrow_owner.v_equipment_available ORDER BY equip_id;                              -- C4.1
SELECT * FROM borrow_owner.v_my_loans ORDER BY loan_id;                                          -- C4.2
SELECT * FROM borrow_owner.loan;                                                                 -- C4.3
INSERT INTO borrow_owner.loan (student_id, equip_id, staff_id, due_date)
VALUES ('66001', 'EQ003', 'STF01', TRUNC(SYSDATE) + 3);                                          -- C4.4

-- ---------------------------------------------------------------------
-- C5  [เชื่อมต่อด้วย BORROW_OWNER]  REVOKE → ทดสอบที่หน้าต่าง STF01 → คืนสิทธิ์
-- ---------------------------------------------------------------------
-- เติมช่อง
____ INSERT ON loan ____ borrow_staff_role;
-- (ไปที่หน้าต่าง STF01 รัน INSERT ข้อ C3.2 ซ้ำ แล้วจดผล = C5.1)
GRANT INSERT ON loan TO borrow_staff_role;

-- ---------------------------------------------------------------------
-- C6  [เชื่อมต่อด้วย SYSTEM]  ล้างทิ้งหลังจบคาบ (เมื่ออาจารย์บอกเท่านั้น)
-- ---------------------------------------------------------------------
-- DROP USER stf01 CASCADE;  DROP USER std66001 CASCADE;  DROP USER std66002 CASCADE;
-- DROP ROLE borrow_staff_role;  DROP ROLE borrow_student_role;
-- DROP USER borrow_owner CASCADE;
