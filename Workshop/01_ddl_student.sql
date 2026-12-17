-- =====================================================================
-- INF2203 ใบงาน SQL : CP VIRTUAL RUN — ส่วน A : DDL
-- ชื่อ-นามสกุล ______________________  รหัสนักศึกษา _____________
-- เติมช่อง ____ และเขียนคำสั่งในส่วนที่ระบุว่า "เขียนเอง" ตาม Data Dictionary ในใบงาน
-- รันทีละช่วง (เลือกข้อความ → F5 ใน pgAdmin) แล้วบันทึกผลลงใบงาน
-- =====================================================================

-- A0 สร้างพื้นที่ทำงาน ----------------------------------------------------------
DROP SCHEMA IF EXISTS cp_vrun CASCADE;
CREATE SCHEMA cp_vrun;
SET search_path TO cp_vrun;

-- A1 ตารางแม่ (ไม่มี FK) --------------------------------------------------------
-- ตัวอย่าง (ให้ไว้แล้ว): สังเกต PRIMARY KEY, NOT NULL, CHECK
CREATE TABLE program (
    program_id      VARCHAR(10)  PRIMARY KEY,
    program_name_th VARCHAR(120) NOT NULL,
    program_name_en VARCHAR(120) NOT NULL,
    edu_level       VARCHAR(20)  NOT NULL
                    CHECK (edu_level IN ('ปริญญาตรี','บัณฑิตศึกษา'))
);

-- A1.1 เติมช่อง: ชื่อกลุ่มวิจัยต้องไม่ซ้ำกัน
CREATE TABLE research_group (
    group_id   VARCHAR(10)  ____ ____,
    group_name VARCHAR(120) NOT NULL ____
);

-- A1.2 เขียนเอง: ตาราง staff ตาม Data Dictionary (email ห้ามว่างและห้ามซ้ำ)



-- A1.3 เติมช่อง: ค่าเริ่มต้นของกติกา และวันปิดรับสมัครต้องไม่ก่อนวันเปิด
CREATE TABLE activity (
    activity_id        VARCHAR(10)  PRIMARY KEY,
    activity_name      VARCHAR(120) NOT NULL,
    reg_open_date      DATE NOT NULL,
    reg_close_date     DATE NOT NULL,
    result_open_date   DATE NOT NULL,
    result_close_date  DATE,
    max_run_minutes    INT NOT NULL ____ 120,
    max_submit_per_day INT NOT NULL ____ 2,
    max_reward_items   INT NOT NULL ____ 2,
    CHECK (____ >= ____)
);

-- A2 ตารางลูก (มี FK) — ตารางแม่ต้องมีอยู่ก่อน -----------------------------------
CREATE TABLE student (
    student_id VARCHAR(12)  PRIMARY KEY,
    first_name VARCHAR(60)  NOT NULL,
    last_name  VARCHAR(60)  NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    phone      VARCHAR(15),
    program_id VARCHAR(10)  ____ REFERENCES ____(____),   -- ต้องสังกัดหลักสูตรเสมอ
    group_id   VARCHAR(10)  REFERENCES ____(____)          -- ว่างได้
);

CREATE TABLE registration (
    student_id      VARCHAR(12) REFERENCES student(student_id),
    activity_id     VARCHAR(10) REFERENCES activity(activity_id),
    registered_at   TIMESTAMP   NOT NULL DEFAULT ____,      -- เวลาปัจจุบัน
    weight_kg       NUMERIC(5,2) NOT NULL CHECK (weight_kg > 0),
    height_cm       NUMERIC(5,2) NOT NULL CHECK (____),
    weight_after_kg NUMERIC(5,2) CHECK (weight_after_kg > 0),
    PRIMARY KEY (____, ____)
);

CREATE TABLE run_result (
    student_id   VARCHAR(12),
    activity_id  VARCHAR(10),
    submitted_at TIMESTAMP,
    run_at       TIMESTAMP    NOT NULL,
    distance_km  NUMERIC(6,2) NOT NULL CHECK (distance_km >= 0),
    duration     INTERVAL     NOT NULL,
    image_path   VARCHAR(255) NOT NULL,
    run_location VARCHAR(120),
    status       VARCHAR(20)  NOT NULL DEFAULT 'รอตรวจสอบ'
                 CHECK (status IN (____, ____, ____)),
    checked_by   VARCHAR(10)  REFERENCES staff(staff_id),
    checked_at   TIMESTAMP,
    PRIMARY KEY (____, ____, ____),                          -- Weak entity
    FOREIGN KEY (student_id, activity_id)
        REFERENCES registration(student_id, activity_id) ON DELETE ____,
    CHECK (run_at <= submitted_at)
);

-- A2.1 เขียนเอง: ตาราง reward (max_km ว่างได้ = ไม่จำกัด และถ้ามีค่าต้องมากกว่า min_km)



-- A2.2 เขียนเอง: ตาราง reward_claim (PK 3 คอลัมน์, FK ไป registration และ reward)



-- A3 ALTER TABLE ------------------------------------------------------------
-- A3.1 เพิ่มคอลัมน์ reject_reason VARCHAR(200) ใน run_result
ALTER TABLE run_result ____ ____ reject_reason VARCHAR(200);
-- A3.2 ขยาย phone ของ student เป็น VARCHAR(20)
ALTER TABLE student ALTER COLUMN phone ____ VARCHAR(20);
-- A3.3 เพิ่มข้อจำกัดชื่อ chk_student_email : อีเมลต้องมี @
ALTER TABLE student ADD CONSTRAINT chk_student_email CHECK (email LIKE ____);
-- A3.4 เพิ่มข้อจำกัด chk_checked_pair : checked_by กับ checked_at ต้องว่างพร้อมกันหรือมีค่าพร้อมกัน
ALTER TABLE run_result ADD CONSTRAINT chk_checked_pair
    CHECK ((checked_by IS NULL) = (____));

-- A4 RENAME / TRUNCATE / DROP บนตารางทดลอง -------------------------------------
CREATE TABLE tmp_test (id INT PRIMARY KEY, note TEXT);
INSERT INTO tmp_test VALUES (1,'ทดลอง');
ALTER TABLE tmp_test ____ ____ tmp_sandbox;
ALTER TABLE tmp_sandbox RENAME COLUMN note ____ memo;
____ TABLE tmp_sandbox;          -- ลบข้อมูลทั้งหมด ตารางยังอยู่
SELECT COUNT(*) AS rows_after_truncate FROM tmp_sandbox;
____ TABLE tmp_sandbox;          -- ลบทั้งตาราง

-- A5 INDEX -------------------------------------------------------------------
CREATE INDEX idx_run_status ON ____(____);
-- เขียนเอง: idx_student_program บนคอลัมน์ program_id ของ student


-- A6 VIEW --------------------------------------------------------------------
-- ให้ไว้แล้ว: ระยะทางรวม (Derived) นับเฉพาะอนุมัติและวิ่งไม่เกินเวลาที่กำหนด
CREATE VIEW registration_distance AS
SELECT r.student_id, r.activity_id,
       COALESCE(SUM(rr.distance_km) FILTER (
           WHERE rr.status = 'อนุมัติ'
             AND rr.duration <= make_interval(mins => a.max_run_minutes)), 0) AS total_km
FROM registration r
JOIN activity a USING (activity_id)
LEFT JOIN run_result rr
       ON rr.student_id = r.student_id AND rr.activity_id = r.activity_id
GROUP BY r.student_id, r.activity_id;

-- ให้ไว้แล้ว: รางวัลที่มีสิทธิ์ได้
CREATE VIEW eligible_reward AS
SELECT d.student_id, d.activity_id, d.total_km, w.reward_id, w.reward_name
FROM registration_distance d
JOIN reward w ON w.activity_id = d.activity_id
             AND d.total_km >= w.min_km
             AND (w.max_km IS NULL OR d.total_km < w.max_km);

-- ให้ไว้แล้ว: สรุปกิจกรรม
CREATE VIEW activity_summary AS
SELECT a.activity_id, a.activity_name,
       (SELECT COUNT(*) FROM registration r WHERE r.activity_id = a.activity_id) AS n_registered,
       (SELECT COUNT(DISTINCT c.student_id) FROM reward_claim c
         WHERE c.activity_id = a.activity_id)                                  AS n_rewarded
FROM activity a;

-- A6.1 เติมช่อง: v_leaderboard — ตารางคะแนน "ไม่มี" น้ำหนัก ส่วนสูง อีเมล เบอร์โทร
CREATE VIEW v_leaderboard AS
SELECT s.student_id, s.first_name, p.program_name_th, d.activity_id, d.total_km
FROM registration_distance d
JOIN student s USING (____)
JOIN program p USING (____);

-- A7 ตรวจผล : ต้องได้ BASE TABLE 9 และ VIEW 4 -------------------------------------
SELECT table_type, COUNT(*) AS n
FROM information_schema.tables
WHERE table_schema = 'cp_vrun'
GROUP BY table_type ORDER BY table_type;
