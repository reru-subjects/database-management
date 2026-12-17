-- =====================================================================
-- INF2203 ใบงาน SQL : CP VIRTUAL RUN — ส่วน C : DCL
-- ชื่อ-นามสกุล ______________________  รหัสนักศึกษา _____________
-- รันด้วยผู้ใช้ postgres ต่อจาก 02_dml_student.sql
-- ⚠ ถ้าใช้เซิร์ฟเวอร์ร่วมกันทั้งห้อง ให้เติมรหัสนักศึกษาต่อท้ายชื่อ role ทุกตัว
--   เช่น vr_staff_66001 (ชื่อ role ใช้ร่วมกันทั้งเซิร์ฟเวอร์ ไม่ได้แยกตาม schema)
-- =====================================================================
SET search_path TO cp_vrun;

-- C0 ล้าง role เก่า (ให้ไว้แล้ว — ทำให้รันไฟล์นี้ซ้ำได้) --------------------------------
DO $$
DECLARE r TEXT;
BEGIN
  FOREACH r IN ARRAY ARRAY['staff_somjai','report_dean','s66001','s66003','vr_staff','vr_student','vr_report'] LOOP
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('DROP OWNED BY %I', r);
      EXECUTE format('DROP ROLE %I', r);
    END IF;
  END LOOP;
END $$;

-- C1 สร้าง role ----------------------------------------------------------------
-- C1.1 เติมช่อง: role กลุ่ม (ล็อกอินไม่ได้)
CREATE ROLE vr_staff   ____;
CREATE ROLE vr_student ____;
CREATE ROLE vr_report  ____;

-- C1.2 เติมช่อง: ผู้ใช้จริง (ล็อกอินได้) และเป็นสมาชิกของ role กลุ่ม
CREATE ROLE staff_somjai ____ PASSWORD 'Lab#Staff2026'  IN ROLE ____;
CREATE ROLE report_dean  LOGIN PASSWORD 'Lab#Report2026' IN ROLE ____;
CREATE ROLE s66001       LOGIN PASSWORD 'Lab#Std2026'    IN ROLE vr_student;
CREATE ROLE s66003       LOGIN PASSWORD 'Lab#Std2026'    IN ROLE vr_student;

-- C2 GRANT ตามหน้าที่ (Least Privilege) --------------------------------------------
-- ทุก role ต้องได้สิทธิ์ "เข้า" schema ก่อน
GRANT ____ ON SCHEMA cp_vrun TO vr_staff, vr_student, vr_report;

-- C2.1 ผู้บริหาร: SELECT เฉพาะ activity_summary และ v_leaderboard
GRANT ____ ON activity_summary, v_leaderboard TO ____;

-- C2.2 เจ้าหน้าที่: SELECT ทุกตาราง + UPDATE เฉพาะ 5 คอลัมน์ของการตรวจ + INSERT การรับรางวัล
GRANT SELECT ON ____ ____ ____ SCHEMA cp_vrun TO vr_staff;
GRANT UPDATE (status, checked_by, checked_at, reject_reason, distance_km) ON ____ TO vr_staff;
-- เขียนเอง: ให้ vr_staff INSERT ตาราง reward_claim


-- C2.3 เขียนเอง: นักศึกษา (vr_student)
--   - SELECT : program, activity, reward, v_leaderboard
--   - SELECT, INSERT : registration
--   - SELECT ทั้งตาราง และ INSERT เฉพาะคอลัมน์ที่นักศึกษากรอกเองของ run_result
--     (student_id, activity_id, submitted_at, run_at, distance_km, duration, image_path, run_location)
--   - UPDATE เฉพาะ weight_after_kg ของ registration





-- C3 ทดสอบสิทธิ์ด้วย SET ROLE (รันทีละคำสั่ง บันทึกผลในใบงาน) --------------------------
SET ROLE staff_somjai;
UPDATE run_result SET status = 'อนุมัติ', checked_by = 'ST01', checked_at = '2026-04-12 10:00'
 WHERE student_id = '66004';                                     -- C3.1 คาดว่า ?
UPDATE run_result SET image_path = 'fake.jpg' WHERE student_id = '66004';   -- C3.2 คาดว่า ?
DELETE FROM run_result WHERE student_id = '66004';               -- C3.3 คาดว่า ?
RESET ROLE;

SET ROLE report_dean;
SELECT * FROM v_leaderboard ORDER BY total_km DESC;              -- C3.4 คาดว่า ?
SELECT weight_kg FROM registration;                              -- C3.5 คาดว่า ?
RESET ROLE;

-- C4 REVOKE -----------------------------------------------------------------------
-- เติมช่อง: ถอนสิทธิ์ INSERT reward_claim จาก vr_staff แล้วทดสอบ จากนั้นคืนสิทธิ์
____ INSERT ON reward_claim ____ vr_staff;
SET ROLE staff_somjai;
INSERT INTO reward_claim VALUES ('66002','VR2026','W1','2026-05-11');   -- C4.1 คาดว่า ?
RESET ROLE;
GRANT INSERT ON reward_claim TO vr_staff;

-- C5 ตรวจสิทธิ์ที่ให้ไว้ทั้งหมด (ให้ไว้แล้ว) -------------------------------------------
SELECT grantee, table_name, string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.role_table_grants
WHERE table_schema = 'cp_vrun' AND grantee LIKE 'vr_%'
GROUP BY grantee, table_name ORDER BY grantee, table_name;

SELECT grantee, column_name, privilege_type
FROM information_schema.column_privileges
WHERE table_schema = 'cp_vrun' AND table_name = 'run_result'
  AND grantee = 'vr_staff' AND privilege_type = 'UPDATE'
ORDER BY column_name;

-- C6 โบนัส: Row-Level Security — นักศึกษาเห็นเฉพาะแถวของตัวเอง --------------------
DELETE FROM run_result WHERE student_id = '66001' AND submitted_at = '2026-04-20 07:00';
ALTER TABLE run_result   ENABLE ROW LEVEL SECURITY;
ALTER TABLE registration ENABLE ROW LEVEL SECURITY;

-- เติมช่อง: ชื่อผู้ใช้คือ 's' + รหัสนักศึกษา
CREATE POLICY p_run_student ON run_result FOR ALL TO vr_student
  USING ('s' || student_id = ____) WITH CHECK ('s' || student_id = ____);
CREATE POLICY p_run_staff   ON run_result FOR ALL TO vr_staff USING (true) WITH CHECK (true);
CREATE POLICY p_reg_student ON registration FOR ALL TO vr_student
  USING ('s' || student_id = current_user) WITH CHECK ('s' || student_id = current_user);
CREATE POLICY p_reg_staff   ON registration FOR SELECT TO vr_staff USING (true);

SET ROLE s66001;
SELECT student_id, submitted_at, distance_km, status FROM run_result;   -- C6.1 เห็นกี่แถว ?
INSERT INTO run_result (student_id, activity_id, submitted_at, run_at, distance_km, duration, image_path)
VALUES ('66001','VR2026','2026-04-20 07:00','2026-04-20 06:00',10,'00:50','img/66001_3.jpg');   -- C6.2
INSERT INTO run_result (student_id, activity_id, submitted_at, run_at, distance_km, duration, image_path)
VALUES ('66003','VR2026','2026-04-20 07:00','2026-04-20 06:00',99,'00:50','fake.jpg');          -- C6.3 ส่งแทนเพื่อน
UPDATE run_result SET status = 'อนุมัติ' WHERE student_id = '66001';                          -- C6.4 อนุมัติตัวเอง
RESET ROLE;

SET ROLE staff_somjai;
SELECT COUNT(*) AS staff_sees FROM run_result;                     -- C6.5 เห็นกี่แถว ?
RESET ROLE;

-- C7 ล้างทิ้งหลังจบคาบ (เปิดคอมเมนต์เมื่ออาจารย์บอก) ------------------------------------
-- DROP SCHEMA cp_vrun CASCADE;
-- DROP ROLE staff_somjai, report_dean, s66001, s66003, vr_staff, vr_student, vr_report;
