-- =====================================================================
-- INF2203 Workshop SQL บน Oracle : ระบบยืม-คืนอุปกรณ์ — ส่วน C : DCL
-- เฉลยสำหรับอาจารย์ · ไฟล์นี้รัน 4 ช่วง ด้วยผู้ใช้ต่างกัน (ดูหัวแต่ละช่วง)
-- External Entity ใน Context Diagram (นักศึกษา, เจ้าหน้าที่) → กลายเป็น ROLE ในฐานข้อมูล
-- =====================================================================

-- ---------------------------------------------------------------------
-- C1  [เชื่อมต่อด้วย SYSTEM]  สร้าง role และผู้ใช้
-- ---------------------------------------------------------------------
CREATE ROLE borrow_staff_role;
CREATE ROLE borrow_student_role;

CREATE USER stf01    IDENTIFIED BY "Lab#Stf2026";
CREATE USER std66001 IDENTIFIED BY "Lab#Std2026";
CREATE USER std66002 IDENTIFIED BY "Lab#Std2026";

GRANT CREATE SESSION TO stf01, std66001, std66002;      -- สิทธิ์ระบบ: ล็อกอินได้
GRANT borrow_staff_role   TO stf01;                       -- สิทธิ์ผ่าน role
GRANT borrow_student_role TO std66001, std66002;

-- ---------------------------------------------------------------------
-- C2  [เชื่อมต่อด้วย BORROW_OWNER]  เจ้าของตารางให้สิทธิ์วัตถุ (Object Privilege)
-- ---------------------------------------------------------------------
-- เจ้าหน้าที่: ดูทุกตาราง, บันทึกการยืม, บันทึกการคืน (เฉพาะ 3 คอลัมน์), เพิ่มอุปกรณ์และเปลี่ยนสถานะ
GRANT SELECT ON student   TO borrow_staff_role;
GRANT SELECT ON staff     TO borrow_staff_role;
GRANT SELECT ON equipment TO borrow_staff_role;
GRANT SELECT ON loan      TO borrow_staff_role;
GRANT SELECT ON v_overdue TO borrow_staff_role;
GRANT INSERT ON loan      TO borrow_staff_role;
GRANT UPDATE (return_date, status, note) ON loan TO borrow_staff_role;
GRANT INSERT, UPDATE (status) ON equipment TO borrow_staff_role;

-- นักศึกษา: ดูอุปกรณ์ที่ว่าง และประวัติการยืมของตัวเองเท่านั้น
GRANT SELECT ON v_equipment_available TO borrow_student_role;
GRANT SELECT ON v_my_loans            TO borrow_student_role;

-- ตรวจสิทธิ์ที่ให้ไป
SELECT grantee, table_name, privilege FROM user_tab_privs_made ORDER BY grantee, table_name, privilege;
SELECT grantee, table_name, column_name, privilege FROM user_col_privs_made ORDER BY grantee, table_name, column_name;

-- ---------------------------------------------------------------------
-- C3  [เชื่อมต่อด้วย STF01 / Lab#Stf2026]  ทดสอบสิทธิ์เจ้าหน้าที่
--     ผู้ใช้อื่นต้องเขียนชื่อเจ้าของนำหน้า: borrow_owner.ชื่อตาราง
-- ---------------------------------------------------------------------
SELECT student_id, student_name, equip_name, days_late FROM borrow_owner.v_overdue;   -- ✅ 2 แถว
-- บันทึกการยืมใหม่ (มณียืมไมโครโฟน)
INSERT INTO borrow_owner.loan (student_id, equip_id, staff_id, due_date)
VALUES ('66004', 'EQ005', 'STF01', TRUNC(SYSDATE) + 3);                                -- ✅
UPDATE borrow_owner.equipment SET status = 'ถูกยืม' WHERE equip_id = 'EQ005';           -- ✅
-- บันทึกการคืน (กานดาคืนโน้ตบุ๊ก)
UPDATE borrow_owner.loan SET return_date = TRUNC(SYSDATE), status = 'คืนแล้ว'
 WHERE student_id = '66001' AND equip_id = 'EQ001' AND return_date IS NULL;           -- ✅
UPDATE borrow_owner.equipment SET status = 'พร้อมใช้' WHERE equip_id = 'EQ001';        -- ✅
COMMIT;
-- ต้อง ERROR ทั้งหมด (รันทีละคำสั่ง):
-- UPDATE borrow_owner.loan SET due_date = TRUNC(SYSDATE) + 30 WHERE student_id = '66003';  -- ORA-01031 แก้กำหนดคืนไม่ได้
-- DELETE FROM borrow_owner.loan WHERE student_id = '66003';                               -- ORA-01031 ลบไม่ได้
-- UPDATE borrow_owner.equipment SET equip_name = 'ชื่อใหม่' WHERE equip_id = 'EQ005';       -- ORA-01031 แก้ได้เฉพาะ status

-- ---------------------------------------------------------------------
-- C4  [เชื่อมต่อด้วย STD66001 / Lab#Std2026]  ทดสอบสิทธิ์นักศึกษา
-- ---------------------------------------------------------------------
SELECT * FROM borrow_owner.v_equipment_available ORDER BY equip_id;   -- ✅ EQ001, EQ003
SELECT * FROM borrow_owner.v_my_loans ORDER BY loan_id;               -- ✅ เห็นเฉพาะของ 66001 (2 แถว)
-- ต้อง ERROR:
-- SELECT * FROM borrow_owner.loan;          -- ORA-00942 table or view does not exist
--   (Oracle ตอบว่า "ไม่มีตาราง" แทน "ไม่มีสิทธิ์" เพื่อไม่บอกด้วยซ้ำว่าตารางนี้มีอยู่)
-- INSERT INTO borrow_owner.loan (student_id, equip_id, staff_id, due_date)
--   VALUES ('66001','EQ003','STF01', TRUNC(SYSDATE)+3);                 -- ORA-00942 ยืมเองไม่ได้

-- ---------------------------------------------------------------------
-- C5  [เชื่อมต่อด้วย BORROW_OWNER]  REVOKE แล้วทดสอบ แล้วคืนสิทธิ์
-- ---------------------------------------------------------------------
REVOKE INSERT ON loan FROM borrow_staff_role;
-- → กลับไปหน้าต่าง STF01 ลอง INSERT การยืม จะได้ ORA-01031
GRANT INSERT ON loan TO borrow_staff_role;

-- ---------------------------------------------------------------------
-- C6  [เชื่อมต่อด้วย SYSTEM]  ล้างทิ้งหลังจบคาบ (เปิดคอมเมนต์เมื่ออาจารย์บอก)
-- ---------------------------------------------------------------------
-- DROP USER stf01 CASCADE;  DROP USER std66001 CASCADE;  DROP USER std66002 CASCADE;
-- DROP ROLE borrow_staff_role;  DROP ROLE borrow_student_role;
-- DROP USER borrow_owner CASCADE;
