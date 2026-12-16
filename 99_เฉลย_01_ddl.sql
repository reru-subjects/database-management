-- =====================================================================
-- INF2203 ใบงาน SQL : CP VIRTUAL RUN — ส่วน A : DDL (Data Definition Language)
-- เฉลยสำหรับอาจารย์ · ทดสอบแล้วบน PostgreSQL 16
-- =====================================================================

-- A0 สร้างพื้นที่ทำงาน (schema) ------------------------------------------
DROP SCHEMA IF EXISTS cp_vrun CASCADE;
CREATE SCHEMA cp_vrun;
SET search_path TO cp_vrun;

-- A1 ตารางแม่ (ไม่มี FK) — สร้างก่อนเสมอ ---------------------------------
CREATE TABLE program (
    program_id      VARCHAR(10)  PRIMARY KEY,
    program_name_th VARCHAR(120) NOT NULL,
    program_name_en VARCHAR(120) NOT NULL,
    edu_level       VARCHAR(20)  NOT NULL
                    CHECK (edu_level IN ('ปริญญาตรี','บัณฑิตศึกษา'))
);

CREATE TABLE research_group (
    group_id   VARCHAR(10)  PRIMARY KEY,
    group_name VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE staff (
    staff_id   VARCHAR(10)  PRIMARY KEY,
    first_name VARCHAR(60)  NOT NULL,
    last_name  VARCHAR(60)  NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    phone      VARCHAR(15),
    position   VARCHAR(60)
);

CREATE TABLE activity (
    activity_id        VARCHAR(10)  PRIMARY KEY,
    activity_name      VARCHAR(120) NOT NULL,
    reg_open_date      DATE NOT NULL,
    reg_close_date     DATE NOT NULL,
    result_open_date   DATE NOT NULL,
    result_close_date  DATE,
    max_run_minutes    INT NOT NULL DEFAULT 120,
    max_submit_per_day INT NOT NULL DEFAULT 2,
    max_reward_items   INT NOT NULL DEFAULT 2,
    CHECK (reg_close_date >= reg_open_date)
);

-- A2 ตารางลูก (มี FK) -------------------------------------------------------
CREATE TABLE student (
    student_id VARCHAR(12)  PRIMARY KEY,
    first_name VARCHAR(60)  NOT NULL,
    last_name  VARCHAR(60)  NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    phone      VARCHAR(15),
    program_id VARCHAR(10)  NOT NULL REFERENCES program(program_id),
    group_id   VARCHAR(10)  REFERENCES research_group(group_id)
);

CREATE TABLE registration (
    student_id      VARCHAR(12) REFERENCES student(student_id),
    activity_id     VARCHAR(10) REFERENCES activity(activity_id),
    registered_at   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    weight_kg       NUMERIC(5,2) NOT NULL CHECK (weight_kg > 0),
    height_cm       NUMERIC(5,2) NOT NULL CHECK (height_cm > 0),
    weight_after_kg NUMERIC(5,2) CHECK (weight_after_kg > 0),
    PRIMARY KEY (student_id, activity_id)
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
                 CHECK (status IN ('รอตรวจสอบ','อนุมัติ','ไม่อนุมัติ')),
    checked_by   VARCHAR(10)  REFERENCES staff(staff_id),
    checked_at   TIMESTAMP,
    PRIMARY KEY (student_id, activity_id, submitted_at),
    FOREIGN KEY (student_id, activity_id)
        REFERENCES registration(student_id, activity_id) ON DELETE CASCADE,
    CHECK (run_at <= submitted_at)
);

CREATE TABLE reward (
    reward_id   VARCHAR(10)  PRIMARY KEY,
    activity_id VARCHAR(10)  NOT NULL REFERENCES activity(activity_id),
    reward_name VARCHAR(80)  NOT NULL,
    min_km      NUMERIC(6,2) NOT NULL,
    max_km      NUMERIC(6,2),
    CHECK (max_km IS NULL OR max_km > min_km)
);

CREATE TABLE reward_claim (
    student_id    VARCHAR(12),
    activity_id   VARCHAR(10),
    reward_id     VARCHAR(10) REFERENCES reward(reward_id),
    received_date DATE NOT NULL,
    PRIMARY KEY (student_id, activity_id, reward_id),
    FOREIGN KEY (student_id, activity_id)
        REFERENCES registration(student_id, activity_id)
);

-- A3 ALTER TABLE : แก้โครงสร้างหลังสร้างแล้ว -------------------------------
-- เพิ่มคอลัมน์ "เหตุผลที่ไม่อนุมัติ" (จากคำถามถึงผู้ใช้ ข้อ 7)
ALTER TABLE run_result ADD COLUMN reject_reason VARCHAR(200);
-- ขยายความยาวเบอร์โทร
ALTER TABLE student ALTER COLUMN phone TYPE VARCHAR(20);
-- เพิ่มข้อจำกัดอีเมลต้องมี @
ALTER TABLE student ADD CONSTRAINT chk_student_email CHECK (email LIKE '%_@_%');
-- ตรวจสอบคู่ ผู้ตรวจ–เวลาตรวจ ต้องว่างหรือมีค่าพร้อมกัน
ALTER TABLE run_result ADD CONSTRAINT chk_checked_pair
    CHECK ((checked_by IS NULL) = (checked_at IS NULL));

-- A4 ทดลอง RENAME / TRUNCATE / DROP บนตารางทดลอง ----------------------------
CREATE TABLE tmp_test (id INT PRIMARY KEY, note TEXT);
INSERT INTO tmp_test VALUES (1,'ทดลอง');
ALTER TABLE tmp_test RENAME TO tmp_sandbox;
ALTER TABLE tmp_sandbox RENAME COLUMN note TO memo;
TRUNCATE TABLE tmp_sandbox;          -- ลบข้อมูลทั้งหมด แต่ตารางยังอยู่
SELECT COUNT(*) AS rows_after_truncate FROM tmp_sandbox;   -- 0
DROP TABLE tmp_sandbox;              -- ลบทั้งโครงสร้างและข้อมูล

-- A5 INDEX : เร่งการค้นหาคอลัมน์ที่ใช้กรองบ่อย -----------------------------
CREATE INDEX idx_run_status      ON run_result(status);
CREATE INDEX idx_student_program ON student(program_id);

-- A6 VIEW : แอททริบิวต์แปลงค่า (Derived) และมุมมองที่ซ่อนข้อมูลสุขภาพ --------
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

CREATE VIEW eligible_reward AS
SELECT d.student_id, d.activity_id, d.total_km, w.reward_id, w.reward_name
FROM registration_distance d
JOIN reward w ON w.activity_id = d.activity_id
             AND d.total_km >= w.min_km
             AND (w.max_km IS NULL OR d.total_km < w.max_km);

CREATE VIEW activity_summary AS
SELECT a.activity_id, a.activity_name,
       (SELECT COUNT(*) FROM registration r WHERE r.activity_id = a.activity_id) AS n_registered,
       (SELECT COUNT(DISTINCT c.student_id) FROM reward_claim c
         WHERE c.activity_id = a.activity_id)                                  AS n_rewarded
FROM activity a;

-- มุมมองสำหรับประกาศผล: ไม่มีน้ำหนัก ส่วนสูง อีเมล เบอร์โทร (ใช้ในส่วน DCL)
CREATE VIEW v_leaderboard AS
SELECT s.student_id, s.first_name, p.program_name_th, d.activity_id, d.total_km
FROM registration_distance d
JOIN student s USING (student_id)
JOIN program p USING (program_id);

-- A7 ตรวจผล : ต้องได้ 9 ตาราง และ 4 วิว -----------------------------------
SELECT table_type, COUNT(*) AS n
FROM information_schema.tables
WHERE table_schema = 'cp_vrun'
GROUP BY table_type ORDER BY table_type;
