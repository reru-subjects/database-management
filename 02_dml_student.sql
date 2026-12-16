-- =====================================================================
-- INF2203 ใบงาน SQL : CP VIRTUAL RUN — ส่วน B : DML
-- ชื่อ-นามสกุล ______________________  รหัสนักศึกษา _____________
-- รันต่อจาก 01_ddl_student.sql ที่ผ่านแล้ว
-- =====================================================================
SET search_path TO cp_vrun;

-- B1 INSERT ตารางแม่ (ให้ไว้แล้ว) ------------------------------------------------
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

-- B1.1 เขียนเอง: เพิ่มเจ้าหน้าที่ 2 คน
--   ST01 สมใจ ตรวจดี somjai@cp.example.ac.th 043000001 นักวิชาการศึกษา
--   ST02 ประเสริฐ แม่นยำ prasert@cp.example.ac.th 043000002 เจ้าหน้าที่กิจการนักศึกษา



-- B1.2 เติมช่อง: ระบุเฉพาะ 5 คอลัมน์ ที่เหลือใช้ค่า DEFAULT
INSERT INTO activity (activity_id, activity_name, ____, ____, ____)
VALUES ('VR2026','CP VIRTUAL RUN 2026','2026-01-01','2026-02-14','2026-03-30');

-- B1.3 เติมช่อง: รางวัล 500 กม. ขึ้นไป "ไม่มีขอบบน"
INSERT INTO reward VALUES
 ('W1','VR2026','กระเป๋าผ้า',100,200),
 ('W2','VR2026','เสื้อกีฬา',200,500),
 ('W3','VR2026','เสื้อกีฬา',500,____),
 ('W4','VR2026','เสื้อ Finisher 500KM',500,____);

-- B2 INSERT นักศึกษาและการสมัคร (ให้ไว้แล้ว) --------------------------------------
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

-- B3 INSERT ผลการวิ่ง (ให้ไว้แล้ว — ไม่ระบุ status → ได้ DEFAULT) ----------------------
INSERT INTO run_result (student_id, activity_id, submitted_at, run_at, distance_km, duration, image_path, run_location) VALUES
 ('66001','VR2026','2026-04-01 07:00','2026-04-01 05:30',120.0,'01:50','img/66001_1.jpg','บึงพลาญชัย'),
 ('66001','VR2026','2026-04-01 19:00','2026-04-01 17:00', 95.0,'01:55','img/66001_2.jpg','สนามกีฬากลาง'),
 ('66002','VR2026','2026-04-02 07:00','2026-04-02 04:00', 30.0,'02:30','img/66002_1.jpg','รอบหมู่บ้าน'),
 ('66002','VR2026','2026-04-05 07:00','2026-04-05 05:00', 85.5,'01:40','img/66002_2.jpg','บึงพลาญชัย'),
 ('66003','VR2026','2026-04-03 06:30','2026-04-03 05:00',260.0,'01:58','img/66003_1.jpg','มรภ.ร้อยเอ็ด'),
 ('66003','VR2026','2026-04-10 06:30','2026-04-10 05:00',255.0,'01:59','img/66003_2.jpg','มรภ.ร้อยเอ็ด'),
 ('66004','VR2026','2026-04-04 18:00','2026-04-04 17:00', 12.0,'00:55','img/66004_1.jpg',NULL),
 ('67901','VR2026','2026-04-03 07:00','2026-04-03 06:00', 10.0,'01:00','img/67901_1.jpg','สวนสาธารณะ');

-- B3.1 ทดสอบข้อจำกัด: รันทีละคำสั่ง คาดว่าจะ ERROR → บันทึกชื่อข้อจำกัดในใบงาน
INSERT INTO run_result (student_id,activity_id,submitted_at,run_at,distance_km,duration,image_path)
  VALUES ('66005','VR2026','2026-04-01 07:00','2026-04-01 06:00',5,'00:30','x.jpg');
INSERT INTO registration (student_id,activity_id,weight_kg,height_cm) VALUES ('66005','VR2026',-3,170);
INSERT INTO student VALUES ('66009','ทดสอบ','อีเมลผิด','no-at-sign','0','IT',NULL);

-- B4 UPDATE : เจ้าหน้าที่ตรวจผล ---------------------------------------------------
-- B4.1 เติมช่อง: อนุมัติรายการที่วิ่งไม่เกิน 2 ชั่วโมง (ยกเว้น 67901) โดย ST01 เวลา 2026-04-11 10:00
UPDATE run_result
   SET status = ____, checked_by = ____, checked_at = ____
 WHERE status = 'รอตรวจสอบ' AND duration <= INTERVAL '2 hours' AND student_id <> '67901';

-- B4.2 เขียนเอง: ไม่อนุมัติรายการที่เกิน 2 ชั่วโมง โดย ST02 เวลา 2026-04-11 10:05
--      reject_reason = 'ระยะเวลาวิ่งเกิน 2 ชั่วโมง'



-- B4.3 เขียนเอง: AI อ่านระยะของ 67901 (ส่งเมื่อ 2026-04-03 07:00) ผิด แก้เป็น 9.5 กม.


-- B4.4 เขียนเอง: 66001 ปรับปรุงน้ำหนักหลังร่วมกิจกรรมเป็น 60.5 กก.


-- ตรวจ: ไม่อนุมัติ 1, รอตรวจสอบ 1, อนุมัติ 6
SELECT status, COUNT(*) FROM run_result GROUP BY status ORDER BY status;

-- B5 SELECT พื้นฐาน ---------------------------------------------------------------
-- B5.1 นักศึกษาหลักสูตร IT หรือ CS เรียงตามรหัส
SELECT student_id, first_name, last_name FROM student WHERE program_id ____ ('IT','CS') ORDER BY student_id;
-- B5.2 เขียนเอง: นักศึกษาที่อีเมลขึ้นต้นด้วย p (ใช้ LIKE)

-- B5.3 เขียนเอง: ผลการวิ่งที่ส่งระหว่าง 1–4 เม.ย. 2026 (ใช้ BETWEEN) เรียงตามเวลาส่ง


-- B6 JOIN -----------------------------------------------------------------------
-- เติมช่อง: ผลการวิ่ง + ชื่อนักศึกษา + หลักสูตร + ชื่อผู้ตรวจ (รายการที่ยังไม่ตรวจต้องแสดงด้วย)
SELECT s.first_name, p.program_name_th, rr.submitted_at::date AS วันที่ส่ง,
       rr.distance_km, rr.status, st.first_name AS ผู้ตรวจ
FROM run_result rr
JOIN student s     ON s.student_id = rr.student_id
JOIN program p     ON p.program_id = ____
____ JOIN staff st ON st.staff_id  = rr.checked_by
ORDER BY rr.submitted_at;

-- B7 GROUP BY / HAVING / Subquery --------------------------------------------------
-- B7.1 เติมช่อง: ระยะที่อนุมัติรวมต่อคน เฉพาะคนที่เกิน 100 กม.
SELECT student_id, SUM(distance_km) AS approved_km
FROM run_result WHERE status = 'อนุมัติ'
GROUP BY ____ ____ SUM(distance_km) > 100 ORDER BY approved_km DESC;

-- B7.2 เขียนเอง: จำนวนผู้สมัครแยกตามหลักสูตร (หลักสูตรที่ไม่มีผู้สมัครต้องแสดง 0)



-- B7.3 เติมช่อง: นักศึกษาที่ยังไม่ได้สมัคร
SELECT student_id, first_name FROM student s
WHERE ____ EXISTS (SELECT 1 FROM registration r WHERE r.student_id = s.student_id);

-- B7.4 เขียนเอง: ผู้ที่สมัครแล้วแต่ยังไม่มีผลที่ "อนุมัติ" เลย (ใช้ NOT IN)


-- B8 ใช้ VIEW ---------------------------------------------------------------------
SELECT * FROM registration_distance ORDER BY total_km DESC;
SELECT * FROM eligible_reward ORDER BY student_id, reward_id;

-- B9 INSERT ... SELECT : บันทึกการรับรางวัลทุกสิทธิ์ที่มี วันที่ 2026-05-10 ----------------
INSERT INTO reward_claim (student_id, activity_id, reward_id, received_date)
SELECT student_id, activity_id, reward_id, DATE '2026-05-10'
FROM ____;
SELECT * FROM activity_summary;     -- คำตอบ S21

-- B10 Transaction + DELETE ----------------------------------------------------------
-- B10.1 66004 ขอยกเลิกการสมัคร — ทดลองใน Transaction แล้วยกเลิก
____;
  SELECT COUNT(*) AS before_cnt FROM run_result WHERE student_id = '66004';
  DELETE FROM registration WHERE student_id = '66004' AND activity_id = 'VR2026';
  SELECT COUNT(*) AS after_cnt  FROM run_result WHERE student_id = '66004';
____;
SELECT COUNT(*) AS after_rollback FROM run_result WHERE student_id = '66004';

-- B10.2 ลบการสมัครของ 66001 (ได้รับรางวัลแล้ว) → คาดว่าจะ ERROR อธิบายเหตุผลในใบงาน
DELETE FROM registration WHERE student_id = '66001';

-- B10.3 SAVEPOINT: อนุมัติ 67901 แต่ยกเลิกการแก้ staff ที่ทำพลาด
BEGIN;
  UPDATE run_result SET status = 'อนุมัติ', checked_by = 'ST02', checked_at = '2026-04-12 09:00'
   WHERE student_id = '67901';
  ____ sp1;
  UPDATE staff SET position = 'ทดลองแก้ผิด';
  ____ ____ sp1;
COMMIT;
SELECT student_id, status FROM run_result WHERE student_id = '67901';
SELECT DISTINCT position FROM staff ORDER BY position;
