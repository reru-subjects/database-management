-- =====================================================================
-- INF2203 ใบงาน SQL : CP VIRTUAL RUN — ส่วน C : DCL (Data Control Language)
-- เฉลยสำหรับอาจารย์ · รันต่อจาก 02_dml.sql ด้วยผู้ใช้ postgres (superuser)
-- ⚠ ถ้าใช้เซิร์ฟเวอร์ร่วมกันทั้งห้อง ให้เติมรหัสนักศึกษาต่อท้ายชื่อ role ทุกตัว
-- =====================================================================
SET search_path TO cp_vrun;

-- C0 ล้าง role เก่า (ให้รันไฟล์นี้ซ้ำได้) ---------------------------------------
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

-- C1 สร้าง role กลุ่ม (ไม่ล็อกอิน) และผู้ใช้จริง (ล็อกอินได้) --------------------------
CREATE ROLE vr_staff   NOLOGIN;     -- เจ้าหน้าที่ตรวจผล
CREATE ROLE vr_student NOLOGIN;     -- นักศึกษา
CREATE ROLE vr_report  NOLOGIN;     -- ผู้บริหารดูรายงาน

CREATE ROLE staff_somjai LOGIN PASSWORD 'Lab#Staff2026'  IN ROLE vr_staff;
CREATE ROLE report_dean  LOGIN PASSWORD 'Lab#Report2026' IN ROLE vr_report;
CREATE ROLE s66001       LOGIN PASSWORD 'Lab#Std2026'    IN ROLE vr_student;
CREATE ROLE s66003       LOGIN PASSWORD 'Lab#Std2026'    IN ROLE vr_student;

-- C2 GRANT : ให้สิทธิ์ตามหน้าที่ (Least Privilege) ----------------------------------
GRANT USAGE ON SCHEMA cp_vrun TO vr_staff, vr_student, vr_report;

-- ผู้บริหาร: ดูได้เฉพาะ VIEW สรุป ไม่เห็นตารางจริง
GRANT SELECT ON activity_summary, v_leaderboard TO vr_report;

-- เจ้าหน้าที่: อ่านทุกตาราง, แก้เฉพาะคอลัมน์ที่เกี่ยวกับการตรวจ, บันทึกการรับรางวัล
GRANT SELECT ON ALL TABLES IN SCHEMA cp_vrun TO vr_staff;
GRANT UPDATE (status, checked_by, checked_at, reject_reason, distance_km) ON run_result TO vr_staff;
GRANT INSERT ON reward_claim TO vr_staff;

-- นักศึกษา: ดูข้อมูลกิจกรรม/รางวัล, สมัคร, ส่งผล, ดูตารางคะแนน
GRANT SELECT ON program, activity, reward, v_leaderboard TO vr_student;
GRANT SELECT, INSERT ON registration TO vr_student;
GRANT SELECT, INSERT (student_id, activity_id, submitted_at, run_at, distance_km,
                      duration, image_path, run_location) ON run_result TO vr_student;
GRANT UPDATE (weight_after_kg) ON registration TO vr_student;

-- C3 ทดสอบสิทธิ์ด้วย SET ROLE ------------------------------------------------
-- 3.1 เจ้าหน้าที่อนุมัติได้
SET ROLE staff_somjai;
UPDATE run_result SET status = 'อนุมัติ', checked_by = 'ST01', checked_at = '2026-04-12 10:00'
 WHERE student_id = '66004';                                   -- สำเร็จ
-- 3.2 เจ้าหน้าที่แก้รูปภาพไม่ได้ / ลบไม่ได้  (ต้อง ERROR: permission denied)
-- UPDATE run_result SET image_path = 'fake.jpg' WHERE student_id = '66004';
-- DELETE FROM run_result WHERE student_id = '66004';
RESET ROLE;

-- 3.3 ผู้บริหารเห็น VIEW แต่ไม่เห็นน้ำหนักในตารางจริง
SET ROLE report_dean;
SELECT * FROM v_leaderboard ORDER BY total_km DESC;            -- สำเร็จ
-- SELECT weight_kg FROM registration;                         -- ERROR: permission denied
RESET ROLE;

-- C4 REVOKE : ถอนสิทธิ์ ----------------------------------------------------------
REVOKE INSERT ON reward_claim FROM vr_staff;
SET ROLE staff_somjai;
-- INSERT INTO reward_claim VALUES ('66002','VR2026','W1','2026-05-11');  -- ERROR หลัง REVOKE
RESET ROLE;
GRANT INSERT ON reward_claim TO vr_staff;     -- คืนสิทธิ์

-- C5 ดูสิทธิ์ทั้งหมดที่ให้ไว้ ------------------------------------------------------
SELECT grantee, table_name, string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.role_table_grants
WHERE table_schema = 'cp_vrun' AND grantee LIKE 'vr_%'
GROUP BY grantee, table_name ORDER BY grantee, table_name;

SELECT grantee, column_name, privilege_type
FROM information_schema.column_privileges
WHERE table_schema = 'cp_vrun' AND table_name = 'run_result'
  AND grantee = 'vr_staff' AND privilege_type = 'UPDATE'
ORDER BY column_name;

-- C6 โบนัส: Row-Level Security — นักศึกษาเห็นเฉพาะแถวของตัวเอง -------------------
DELETE FROM run_result WHERE student_id = '66001' AND submitted_at = '2026-04-20 07:00';  -- ให้รันซ้ำได้
ALTER TABLE run_result   ENABLE ROW LEVEL SECURITY;
ALTER TABLE registration ENABLE ROW LEVEL SECURITY;

CREATE POLICY p_run_student ON run_result FOR ALL TO vr_student
  USING ('s' || student_id = current_user) WITH CHECK ('s' || student_id = current_user);
CREATE POLICY p_run_staff   ON run_result FOR ALL TO vr_staff USING (true) WITH CHECK (true);
CREATE POLICY p_reg_student ON registration FOR ALL TO vr_student
  USING ('s' || student_id = current_user) WITH CHECK ('s' || student_id = current_user);
CREATE POLICY p_reg_staff   ON registration FOR SELECT TO vr_staff USING (true);

SET ROLE s66001;
SELECT student_id, submitted_at, distance_km, status FROM run_result;   -- เห็นแค่ 2 แถวของ 66001
INSERT INTO run_result (student_id, activity_id, submitted_at, run_at, distance_km, duration, image_path)
VALUES ('66001','VR2026','2026-04-20 07:00','2026-04-20 06:00',10,'00:50','img/66001_3.jpg');  -- สำเร็จ
-- ส่งผลแทนเพื่อน → ERROR: new row violates row-level security policy
-- INSERT INTO run_result (student_id, activity_id, submitted_at, run_at, distance_km, duration, image_path)
-- VALUES ('66003','VR2026','2026-04-20 07:00','2026-04-20 06:00',99,'00:50','fake.jpg');
-- อนุมัติผลตัวเอง → ERROR: permission denied (ไม่มีสิทธิ์ UPDATE คอลัมน์ status)
-- UPDATE run_result SET status = 'อนุมัติ' WHERE student_id = '66001';
RESET ROLE;

SET ROLE staff_somjai;
SELECT COUNT(*) AS staff_sees FROM run_result;                     -- เห็นทุกแถว (9)
RESET ROLE;

-- C7 ล้างทิ้งหลังจบคาบ (เปิดคอมเมนต์เมื่อต้องการ) -----------------------------------
-- DROP SCHEMA cp_vrun CASCADE;
-- DROP ROLE staff_somjai, report_dean, s66001, s66003, vr_staff, vr_student, vr_report;
