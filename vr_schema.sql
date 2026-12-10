-- =====================================================================
-- CP VIRTUAL RUN — Relational Schema จากการวิเคราะห์ ER (เฉลยประกอบ workshop)
-- ทดสอบแล้วบน PostgreSQL 16
-- =====================================================================
DROP SCHEMA IF EXISTS ws_vrun CASCADE;
CREATE SCHEMA ws_vrun;
SET search_path TO ws_vrun;

CREATE TABLE program (                          -- ข้อมูลหลักสูตร
    program_id      VARCHAR(10) PRIMARY KEY,
    program_name_th VARCHAR(120) NOT NULL,
    program_name_en VARCHAR(120) NOT NULL,
    edu_level       VARCHAR(20)  NOT NULL CHECK (edu_level IN ('ปริญญาตรี','บัณฑิตศึกษา'))
);

CREATE TABLE research_group (                   -- กลุ่มวิจัย (เฉพาะบัณฑิตศึกษา)
    group_id   VARCHAR(10) PRIMARY KEY,
    group_name VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE student (
    student_id VARCHAR(12) PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name  VARCHAR(60) NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    phone      VARCHAR(15),
    program_id VARCHAR(10) NOT NULL REFERENCES program(program_id),   -- สังกัดได้หลักสูตรเดียว (Total)
    group_id   VARCHAR(10) REFERENCES research_group(group_id)          -- Partial: เฉพาะบัณฑิตศึกษา
);

CREATE TABLE staff (                            -- ข้อมูลเจ้าหน้าที่
    staff_id   VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name  VARCHAR(60) NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    phone      VARCHAR(15),
    position   VARCHAR(60)
);

CREATE TABLE activity (                         -- ข้อมูลกิจกรรม (จัดทุกปี)
    activity_id      VARCHAR(10) PRIMARY KEY,
    activity_name    VARCHAR(120) NOT NULL,
    reg_open_date    DATE NOT NULL,
    reg_close_date   DATE NOT NULL,
    result_open_date DATE NOT NULL,             -- เพิ่มจากโจทย์: วันที่เริ่มส่งผล
    result_close_date DATE,                     -- เพิ่มจากโจทย์: โจทย์ไม่ระบุวันปิดส่งผล
    max_run_minutes  INT NOT NULL DEFAULT 120,  -- กติกา: วิ่งเกิน 2 ชม. ไม่นับ
    max_submit_per_day INT NOT NULL DEFAULT 2,  -- กติกา: ส่งได้ไม่เกิน 2 ครั้ง/วัน
    max_reward_items INT NOT NULL DEFAULT 2,    -- กติกา: แลกรางวัลได้ไม่เกิน 2 อย่าง
    CHECK (reg_close_date >= reg_open_date),
    CHECK (result_open_date >= reg_open_date)
    -- จำนวนผู้สมัคร = Derived → VIEW activity_summary
);

-- M:N นักศึกษา–กิจกรรม → Associative entity "ข้อมูลการสมัคร"
CREATE TABLE registration (
    student_id     VARCHAR(12) REFERENCES student(student_id),
    activity_id    VARCHAR(10) REFERENCES activity(activity_id),
    registered_at  TIMESTAMP NOT NULL,
    weight_kg      NUMERIC(5,2) NOT NULL CHECK (weight_kg > 0),
    height_cm      NUMERIC(5,2) NOT NULL CHECK (height_cm > 0),
    weight_after_kg NUMERIC(5,2) CHECK (weight_after_kg > 0),   -- กรอกหลังวิ่งครบ (NULL ได้)
    PRIMARY KEY (student_id, activity_id)
    -- ระยะทางรวม = Derived → VIEW registration_distance
);

-- Weak entity "ผลการวิ่ง" เจ้าของคือการสมัคร, Partial key = submitted_at
CREATE TABLE run_result (
    student_id    VARCHAR(12),
    activity_id   VARCHAR(10),
    submitted_at  TIMESTAMP,
    run_at        TIMESTAMP NOT NULL,
    distance_km   NUMERIC(6,2) NOT NULL CHECK (distance_km >= 0),   -- AI สกัดจากรูป
    duration      INTERVAL NOT NULL,                                -- AI สกัดจากรูป
    image_path    VARCHAR(255) NOT NULL,
    run_location  VARCHAR(120),
    status        VARCHAR(20) NOT NULL DEFAULT 'รอตรวจสอบ'
                  CHECK (status IN ('รอตรวจสอบ','อนุมัติ','ไม่อนุมัติ')),
    checked_by    VARCHAR(10) REFERENCES staff(staff_id),           -- ความสัมพันธ์ "ตรวจสอบ"
    checked_at    TIMESTAMP,                                        -- แอททริบิวต์ของความสัมพันธ์
    PRIMARY KEY (student_id, activity_id, submitted_at),
    FOREIGN KEY (student_id, activity_id) REFERENCES registration ON DELETE CASCADE,
    CHECK (run_at <= submitted_at),
    CHECK ((checked_by IS NULL) = (checked_at IS NULL))
);

CREATE TABLE reward (                           -- รางวัล กำหนดต่อกิจกรรม
    reward_id    VARCHAR(10) PRIMARY KEY,
    activity_id  VARCHAR(10) NOT NULL REFERENCES activity(activity_id),
    reward_name  VARCHAR(80) NOT NULL,
    min_km       NUMERIC(6,2) NOT NULL,         -- รวมขอบล่าง
    max_km       NUMERIC(6,2),                  -- ไม่รวมขอบบน, NULL = ไม่จำกัด
    CHECK (max_km IS NULL OR max_km > min_km)
);

-- M:N การสมัคร–รางวัล → "การรับรางวัล"
CREATE TABLE reward_claim (
    student_id  VARCHAR(12),
    activity_id VARCHAR(10),
    reward_id   VARCHAR(10) REFERENCES reward(reward_id),
    received_date DATE NOT NULL,
    PRIMARY KEY (student_id, activity_id, reward_id),
    FOREIGN KEY (student_id, activity_id) REFERENCES registration
);

-- ---------------------------------------------------------------------
-- กฎที่ ERD แสดงไม่ได้ → Trigger
-- ---------------------------------------------------------------------
CREATE FUNCTION chk_submit_per_day() RETURNS trigger AS $$
DECLARE n INT; lim INT;
BEGIN
  SELECT max_submit_per_day INTO lim FROM activity WHERE activity_id = NEW.activity_id;
  SELECT COUNT(*) INTO n FROM run_result
   WHERE student_id = NEW.student_id AND activity_id = NEW.activity_id
     AND submitted_at::date = NEW.submitted_at::date;
  IF n >= lim THEN RAISE EXCEPTION 'ส่งผลได้ไม่เกิน % ครั้งต่อวัน', lim; END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_submit_per_day BEFORE INSERT ON run_result
FOR EACH ROW EXECUTE FUNCTION chk_submit_per_day();

CREATE FUNCTION chk_reward_limit() RETURNS trigger AS $$
DECLARE n INT; lim INT; rew_act VARCHAR;
BEGIN
  SELECT activity_id INTO rew_act FROM reward WHERE reward_id = NEW.reward_id;
  IF rew_act <> NEW.activity_id THEN RAISE EXCEPTION 'รางวัลนี้ไม่ใช่ของกิจกรรมที่สมัคร'; END IF;
  IF NOT EXISTS (SELECT 1 FROM eligible_reward e WHERE e.student_id = NEW.student_id
                   AND e.activity_id = NEW.activity_id AND e.reward_id = NEW.reward_id) THEN
    RAISE EXCEPTION 'ระยะทางสะสมยังไม่ถึงเกณฑ์ของรางวัลนี้';
  END IF;
  SELECT max_reward_items INTO lim FROM activity WHERE activity_id = NEW.activity_id;
  SELECT COUNT(*) INTO n FROM reward_claim WHERE student_id = NEW.student_id AND activity_id = NEW.activity_id;
  IF n >= lim THEN RAISE EXCEPTION 'แลกรางวัลได้ไม่เกิน % อย่างต่อกิจกรรม', lim; END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_reward_limit BEFORE INSERT ON reward_claim
FOR EACH ROW EXECUTE FUNCTION chk_reward_limit();

-- ---------------------------------------------------------------------
-- Derived attributes → VIEW
-- ---------------------------------------------------------------------
CREATE VIEW registration_distance AS            -- ระยะทางรวม: นับเฉพาะที่อนุมัติและไม่เกินเวลาที่กำหนด
SELECT r.student_id, r.activity_id,
       COALESCE(SUM(rr.distance_km) FILTER (
         WHERE rr.status = 'อนุมัติ' AND rr.duration <= make_interval(mins => a.max_run_minutes)), 0) AS total_km
FROM registration r
JOIN activity a USING (activity_id)
LEFT JOIN run_result rr ON rr.student_id = r.student_id AND rr.activity_id = r.activity_id
GROUP BY r.student_id, r.activity_id;

CREATE VIEW eligible_reward AS                  -- รางวัลที่มีสิทธิ์ได้ตามระยะทาง
SELECT d.student_id, d.activity_id, d.total_km, w.reward_id, w.reward_name
FROM registration_distance d
JOIN reward w ON w.activity_id = d.activity_id
            AND d.total_km >= w.min_km AND (w.max_km IS NULL OR d.total_km < w.max_km);

CREATE VIEW activity_summary AS                 -- จำนวนผู้สมัคร + จำนวนผู้ได้รับรางวัล
SELECT a.activity_id, a.activity_name,
       (SELECT COUNT(*) FROM registration r WHERE r.activity_id = a.activity_id)                 AS n_registered,
       (SELECT COUNT(DISTINCT student_id) FROM reward_claim c WHERE c.activity_id = a.activity_id) AS n_rewarded
FROM activity a;

-- ---------------------------------------------------------------------
-- ข้อมูลทดสอบ
-- ---------------------------------------------------------------------
INSERT INTO program VALUES
 ('CS','วิทยาการคอมพิวเตอร์','Computer Science','ปริญญาตรี'),
 ('IT','เทคโนโลยีสารสนเทศ','Information Technology','ปริญญาตรี'),
 ('GI','ภูมิสารสนเทศศาสตร์','Geo-informatics','ปริญญาตรี'),
 ('AI','ปัญญาประดิษฐ์','Artificial Intelligence','ปริญญาตรี'),
 ('CY','ความมั่นคงปลอดภัยไซเบอร์','Cybersecurity','ปริญญาตรี'),
 ('MCS','วิทยาการคอมพิวเตอร์ (ป.โท)','Computer Science (M.Sc.)','บัณฑิตศึกษา');
INSERT INTO research_group VALUES ('RG1','กลุ่มวิจัยการประมวลผลภาพ');
INSERT INTO student VALUES
 ('66001','กานดา','ใจดี','kanda@example.ac.th','0811111111','IT',NULL),
 ('66002','ธนพล','รักวิ่ง','thanaphon@example.ac.th','0822222222','CS',NULL),
 ('67901','วิภา','ศรีสุข','wipa@example.ac.th','0833333333','MCS','RG1');
INSERT INTO staff VALUES ('ST01','สมใจ','ตรวจดี','somjai@example.ac.th','043000000','นักวิชาการศึกษา');
INSERT INTO activity VALUES
 ('VR2026','CP VIRTUAL RUN 2026','2026-01-01','2026-02-14','2026-03-30',NULL,120,2,2);
INSERT INTO reward VALUES
 ('W1','VR2026','กระเป๋าผ้า',100,200),
 ('W2','VR2026','เสื้อกีฬา',200,500),
 ('W3','VR2026','เสื้อกีฬา',500,NULL),
 ('W4','VR2026','เสื้อ Finisher 500KM',500,NULL);
INSERT INTO registration VALUES
 ('66001','VR2026','2026-01-05 10:00',62,165,NULL),
 ('66002','VR2026','2026-01-07 09:00',70,172,NULL),
 ('67901','VR2026','2026-02-01 20:00',55,158,NULL);
INSERT INTO run_result (student_id,activity_id,submitted_at,run_at,distance_km,duration,image_path,run_location,status,checked_by,checked_at) VALUES
 ('66001','VR2026','2026-04-01 07:00','2026-04-01 05:30',120,'01:50','img/1.jpg','สวนสาธารณะบึงพลาญชัย','อนุมัติ','ST01','2026-04-01 12:00'),
 ('66001','VR2026','2026-04-01 19:00','2026-04-01 17:00', 95,'01:55','img/2.jpg','สนามกีฬา','อนุมัติ','ST01','2026-04-02 09:00'),
 ('66002','VR2026','2026-04-02 07:00','2026-04-02 04:00', 30,'02:30','img/3.jpg','รอบหมู่บ้าน','อนุมัติ','ST01','2026-04-02 10:00'),
 ('67901','VR2026','2026-04-03 07:00','2026-04-03 06:00', 10,'01:00','img/4.jpg',NULL,'รอตรวจสอบ',NULL,NULL);
INSERT INTO reward_claim VALUES ('66001','VR2026','W2','2026-05-10');
UPDATE registration SET weight_after_kg = 60 WHERE student_id='66001' AND activity_id='VR2026';

SELECT * FROM registration_distance ORDER BY student_id;   -- 66001=215, 66002=0 (เกิน 2 ชม.), 67901=0 (รอตรวจ)
SELECT * FROM eligible_reward;                              -- 66001 → เสื้อกีฬา
SELECT * FROM activity_summary;                             -- สมัคร 3 ได้รางวัล 1
