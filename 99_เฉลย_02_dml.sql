-- =====================================================================
-- INF2203 ใบงาน SQL : CP VIRTUAL RUN — ส่วน B : DML (Data Manipulation Language)
-- เฉลยสำหรับอาจารย์ · รันต่อจาก 01_ddl.sql
-- =====================================================================
SET search_path TO cp_vrun;

-- B1 INSERT ข้อมูลตารางแม่ -------------------------------------------------
INSERT INTO program VALUES
 ('CS','วิทยาการคอมพิวเตอร์','Computer Science','ปริญญาตรี'),
 ('IT','เทคโนโลยีสารสนเทศ','Information Technology','ปริญญาตรี'),
 ('GI','ภูมิสารสนเทศศาสตร์','Geo-informatics','ปริญญาตรี'),
 ('AI','ปัญญาประดิษฐ์','Artificial Intelligence','ปริญญาตรี'),
 ('CY','ความมั่นคงปลอดภัยไซเบอร์','Cybersecurity','ปริญญาตรี'),
 ('MCS','วิทยาการคอมพิวเตอร์ (ป.โท)','Computer Science (M.Sc.)','บัณฑิตศึกษา');

INSERT INTO research_group VALUES
 ('RG1','กลุ่มวิจัยการประมวลผลภาพ'),
 ('RG2','กลุ่มวิจัยปัญญาประดิษฐ์เพื่อชุมชน');

INSERT INTO staff VALUES
 ('ST01','สมใจ','ตรวจดี','somjai@cp.example.ac.th','043000001','นักวิชาการศึกษา'),
 ('ST02','ประเสริฐ','แม่นยำ','prasert@cp.example.ac.th','043000002','เจ้าหน้าที่กิจการนักศึกษา');

INSERT INTO activity (activity_id, activity_name, reg_open_date, reg_close_date, result_open_date)
VALUES ('VR2026','CP VIRTUAL RUN 2026','2026-01-01','2026-02-14','2026-03-30');
-- สังเกต: ไม่ระบุ max_run_minutes ฯลฯ → ได้ค่า DEFAULT

INSERT INTO reward VALUES
 ('W1','VR2026','กระเป๋าผ้า',100,200),
 ('W2','VR2026','เสื้อกีฬา',200,500),
 ('W3','VR2026','เสื้อกีฬา',500,NULL),
 ('W4','VR2026','เสื้อ Finisher 500KM',500,NULL);

-- B2 INSERT ข้อมูลนักศึกษาและการสมัคร ---------------------------------------
INSERT INTO student VALUES
 ('66001','กานดา','ใจดี','kanda@cp.example.ac.th','0811111111','IT',NULL),
 ('66002','ธนพล','รักวิ่ง','thanaphon@cp.example.ac.th','0822222222','CS',NULL),
 ('66003','ปิยะ','เร็วจริง','piya@cp.example.ac.th','0833333333','AI',NULL),
 ('66004','มณี','ใจสู้','manee@cp.example.ac.th','0844444444','CY',NULL),
 ('66005','อนุชา','ไม่ท้อ','anucha@cp.example.ac.th','0855555555','GI',NULL),
 ('67901','วิภา','ศรีสุข','wipa@cp.example.ac.th','0866666666','MCS','RG1');

INSERT INTO registration (student_id, activity_id, registered_at, weight_kg, height_cm) VALUES
 ('66001','VR2026','2026-01-05 10:00',62,165),
 ('66002','VR2026','2026-01-07 09:00',70,172),
 ('66003','VR2026','2026-01-10 20:15',58,160),
 ('66004','VR2026','2026-02-01 08:30',75,168),
 ('67901','VR2026','2026-02-10 19:00',55,158);
-- 66005 ไม่ได้สมัคร (ใช้ในข้อ B7)

-- B3 INSERT ผลการวิ่ง (สถานะเริ่มต้น = รอตรวจสอบ จาก DEFAULT) --------------------
INSERT INTO run_result (student_id, activity_id, submitted_at, run_at, distance_km, duration, image_path, run_location) VALUES
 ('66001','VR2026','2026-04-01 07:00','2026-04-01 05:30',120.0,'01:50','img/66001_1.jpg','บึงพลาญชัย'),
 ('66001','VR2026','2026-04-01 19:00','2026-04-01 17:00', 95.0,'01:55','img/66001_2.jpg','สนามกีฬากลาง'),
 ('66002','VR2026','2026-04-02 07:00','2026-04-02 04:00', 30.0,'02:30','img/66002_1.jpg','รอบหมู่บ้าน'),
 ('66002','VR2026','2026-04-05 07:00','2026-04-05 05:00', 85.5,'01:40','img/66002_2.jpg','บึงพลาญชัย'),
 ('66003','VR2026','2026-04-03 06:30','2026-04-03 05:00',260.0,'01:58','img/66003_1.jpg','มรภ.ร้อยเอ็ด'),
 ('66003','VR2026','2026-04-10 06:30','2026-04-10 05:00',255.0,'01:59','img/66003_2.jpg','มรภ.ร้อยเอ็ด'),
 ('66004','VR2026','2026-04-04 18:00','2026-04-04 17:00', 12.0,'00:55','img/66004_1.jpg',NULL),
 ('67901','VR2026','2026-04-03 07:00','2026-04-03 06:00', 10.0,'01:00','img/67901_1.jpg','สวนสาธารณะ');

-- ทดสอบข้อจำกัด (ต้อง ERROR) — เปิดคอมเมนต์ทีละบรรทัด
-- INSERT INTO run_result (student_id,activity_id,submitted_at,run_at,distance_km,duration,image_path)
--   VALUES ('66005','VR2026','2026-04-01 07:00','2026-04-01 06:00',5,'00:30','x.jpg');  -- FK: ยังไม่สมัคร
-- INSERT INTO registration (student_id,activity_id,weight_kg,height_cm) VALUES ('66005','VR2026',-3,170); -- CHECK
-- INSERT INTO student VALUES ('66009','ทดสอบ','อีเมลผิด','no-at-sign','0','IT',NULL);                 -- chk_student_email

-- B4 UPDATE : เจ้าหน้าที่ตรวจผล -------------------------------------------------
-- อนุมัติรายการที่วิ่งไม่เกิน 2 ชั่วโมง ยกเว้น 67901
UPDATE run_result
   SET status = 'อนุมัติ', checked_by = 'ST01', checked_at = '2026-04-11 10:00'
 WHERE status = 'รอตรวจสอบ' AND duration <= INTERVAL '2 hours' AND student_id <> '67901';
-- ไม่อนุมัติรายการที่เกิน 2 ชั่วโมง พร้อมเหตุผล
UPDATE run_result
   SET status = 'ไม่อนุมัติ', checked_by = 'ST02', checked_at = '2026-04-11 10:05',
       reject_reason = 'ระยะเวลาวิ่งเกิน 2 ชั่วโมง'
 WHERE status = 'รอตรวจสอบ' AND duration > INTERVAL '2 hours';
-- AI อ่านระยะผิด เจ้าหน้าที่แก้ค่า
UPDATE run_result SET distance_km = 9.5
 WHERE student_id = '67901' AND submitted_at = '2026-04-03 07:00';
-- นักศึกษาปรับปรุงน้ำหนักหลังร่วมกิจกรรม
UPDATE registration SET weight_after_kg = 60.5 WHERE student_id = '66001' AND activity_id = 'VR2026';

SELECT status, COUNT(*) FROM run_result GROUP BY status ORDER BY status;
-- ไม่อนุมัติ 1, รอตรวจสอบ 1, อนุมัติ 6

-- B5 SELECT พื้นฐาน : WHERE / ORDER BY / LIKE / BETWEEN ----------------------------
SELECT student_id, first_name, last_name FROM student WHERE program_id IN ('IT','CS') ORDER BY student_id;
SELECT * FROM student WHERE email LIKE 'p%';
SELECT student_id, submitted_at, distance_km FROM run_result
 WHERE submitted_at BETWEEN '2026-04-01' AND '2026-04-04 23:59' ORDER BY submitted_at;

-- B6 JOIN : ผลการวิ่งพร้อมชื่อนักศึกษา หลักสูตร และผู้ตรวจ --------------------------
SELECT s.first_name, p.program_name_th, rr.submitted_at::date AS วันที่ส่ง,
       rr.distance_km, rr.status, st.first_name AS ผู้ตรวจ
FROM run_result rr
JOIN student s       ON s.student_id = rr.student_id
JOIN program p       ON p.program_id = s.program_id
LEFT JOIN staff st   ON st.staff_id  = rr.checked_by
ORDER BY rr.submitted_at;

-- B7 GROUP BY / HAVING / Subquery ----------------------------------------------
-- ระยะทางที่อนุมัติรวมต่อคน เฉพาะคนที่เกิน 100 กม.
SELECT student_id, SUM(distance_km) AS approved_km
FROM run_result WHERE status = 'อนุมัติ'
GROUP BY student_id HAVING SUM(distance_km) > 100 ORDER BY approved_km DESC;
-- จำนวนผู้สมัครแยกตามหลักสูตร (รวมหลักสูตรที่ยังไม่มีผู้สมัคร)
SELECT p.program_name_th, COUNT(r.student_id) AS ผู้สมัคร
FROM program p
LEFT JOIN student s      ON s.program_id = p.program_id
LEFT JOIN registration r ON r.student_id = s.student_id
GROUP BY p.program_name_th ORDER BY ผู้สมัคร DESC, p.program_name_th;
-- นักศึกษาที่ยังไม่ได้สมัคร (NOT EXISTS)
SELECT student_id, first_name FROM student s
WHERE NOT EXISTS (SELECT 1 FROM registration r WHERE r.student_id = s.student_id);
-- ผู้ที่สมัครแล้วแต่ยังไม่มีผลที่ "อนุมัติ" เลย (Subquery กับ NOT IN)
SELECT r.student_id FROM registration r
WHERE r.student_id NOT IN (SELECT student_id FROM run_result WHERE status = 'อนุมัติ');
-- ได้ 67901 (ยังรอตรวจ)

-- B8 ใช้ VIEW ตอบโจทย์ --------------------------------------------------------
SELECT * FROM registration_distance ORDER BY total_km DESC;
-- 66003 = 515, 66001 = 215, 66002 = 85.5, 66004 = 12, 67901 = 0
SELECT * FROM eligible_reward ORDER BY student_id, reward_id;
-- 66001 → W2 · 66003 → W3, W4

-- B9 INSERT ... SELECT : บันทึกการรับรางวัลจากสิทธิ์ที่มี -----------------------------
INSERT INTO reward_claim (student_id, activity_id, reward_id, received_date)
SELECT student_id, activity_id, reward_id, DATE '2026-05-10'
FROM eligible_reward;
SELECT * FROM activity_summary;    -- สมัคร 5 คน ได้รับรางวัล 2 คน (ตอบ S21)

-- B10 Transaction + DELETE ---------------------------------------------------
-- 66004 ขอยกเลิกการสมัคร: ผลการวิ่งต้องหายตาม (ON DELETE CASCADE)
BEGIN;
  SELECT COUNT(*) AS before_cnt FROM run_result WHERE student_id = '66004';   -- 1
  DELETE FROM registration WHERE student_id = '66004' AND activity_id = 'VR2026';
  SELECT COUNT(*) AS after_cnt  FROM run_result WHERE student_id = '66004';   -- 0
ROLLBACK;   -- ยกเลิกทั้งหมด ข้อมูลกลับมาเหมือนเดิม
SELECT COUNT(*) AS after_rollback FROM run_result WHERE student_id = '66004'; -- 1

-- ลบการสมัครที่มีการรับรางวัลแล้ว → ต้อง ERROR เพราะ reward_claim ไม่ได้ตั้ง CASCADE
-- DELETE FROM registration WHERE student_id = '66001';

-- SAVEPOINT : ยกเลิกเฉพาะบางส่วน
BEGIN;
  UPDATE run_result SET status = 'อนุมัติ', checked_by = 'ST02', checked_at = '2026-04-12 09:00'
   WHERE student_id = '67901';
  SAVEPOINT sp1;
  UPDATE staff SET position = 'ทดลองแก้ผิด';
  ROLLBACK TO sp1;          -- ยกเลิกเฉพาะการแก้ staff
COMMIT;                     -- การอนุมัติของ 67901 ยังอยู่
SELECT student_id, status FROM run_result WHERE student_id = '67901';
SELECT DISTINCT position FROM staff ORDER BY position;
