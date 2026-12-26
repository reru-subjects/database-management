-- =====================================================================
-- INF2203 Workshop SQL บน Oracle : ระบบยืม-คืนอุปกรณ์ — ส่วน A : DDL
-- เฉลยสำหรับอาจารย์ · รันด้วยผู้ใช้ BORROW_OWNER
-- =====================================================================

-- A1 ตารางจาก External Entity ใน Context Diagram --------------------------
-- VARCHAR2(n CHAR) = นับเป็น "ตัวอักษร" (ภาษาไทย 1 ตัวใช้ 3 ไบต์ ถ้าไม่ใส่ CHAR จะนับเป็นไบต์)
CREATE TABLE student (
    student_id VARCHAR2(12)       CONSTRAINT pk_student PRIMARY KEY,
    first_name VARCHAR2(60 CHAR)  NOT NULL,
    last_name  VARCHAR2(60 CHAR)  NOT NULL,
    major      VARCHAR2(60 CHAR),
    phone      VARCHAR2(15),
    email      VARCHAR2(120)      NOT NULL CONSTRAINT uq_student_email UNIQUE
);

CREATE TABLE staff (
    staff_id   VARCHAR2(10)       CONSTRAINT pk_staff PRIMARY KEY,
    first_name VARCHAR2(60 CHAR)  NOT NULL,
    last_name  VARCHAR2(60 CHAR)  NOT NULL,
    position   VARCHAR2(60 CHAR)
);

-- A2 ตารางข้อมูลที่ระบบเก็บ (Data Store) ------------------------------------
-- ลำดับใน Oracle: ชนิดข้อมูล → DEFAULT → ข้อจำกัด (สลับไม่ได้)
CREATE TABLE equipment (
    equip_id      VARCHAR2(10)       CONSTRAINT pk_equipment PRIMARY KEY,
    equip_name    VARCHAR2(100 CHAR) NOT NULL,
    category      VARCHAR2(40 CHAR)  NOT NULL,
    serial_no     VARCHAR2(40)       CONSTRAINT uq_equip_serial UNIQUE,
    status        VARCHAR2(20 CHAR)  DEFAULT 'พร้อมใช้' NOT NULL
                  CONSTRAINT chk_equip_status CHECK (status IN ('พร้อมใช้','ถูกยืม','ส่งซ่อม')),
    purchase_date DATE
);

CREATE TABLE loan (
    loan_id     NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 1001)
                CONSTRAINT pk_loan PRIMARY KEY,
    student_id  VARCHAR2(12) NOT NULL
                CONSTRAINT fk_loan_student REFERENCES student(student_id),
    equip_id    VARCHAR2(10) NOT NULL
                CONSTRAINT fk_loan_equip REFERENCES equipment(equip_id),
    staff_id    VARCHAR2(10) NOT NULL
                CONSTRAINT fk_loan_staff REFERENCES staff(staff_id),
    loan_date   DATE DEFAULT TRUNC(SYSDATE) NOT NULL,
    due_date    DATE NOT NULL,
    return_date DATE,
    status      VARCHAR2(20 CHAR) DEFAULT 'กำลังยืม' NOT NULL
                CONSTRAINT chk_loan_status CHECK (status IN ('กำลังยืม','คืนแล้ว')),
    CONSTRAINT chk_loan_due    CHECK (due_date >= loan_date),
    CONSTRAINT chk_loan_return CHECK (return_date IS NULL OR return_date >= loan_date)
);

-- A3 ALTER TABLE ----------------------------------------------------------
ALTER TABLE loan    ADD (note VARCHAR2(200 CHAR));
ALTER TABLE student MODIFY (phone VARCHAR2(20));
ALTER TABLE student ADD CONSTRAINT chk_student_email CHECK (email LIKE '%_@_%');

-- A4 INDEX ----------------------------------------------------------------
CREATE INDEX idx_loan_student ON loan(student_id);

-- A5 VIEW : ข้อมูลที่ "ไหลออก" จากระบบใน Context Diagram ------------------------
-- (1) อุปกรณ์ที่ว่าง → ส่งให้นักศึกษา
CREATE VIEW v_equipment_available AS
SELECT equip_id, equip_name, category
FROM equipment
WHERE status = 'พร้อมใช้';

-- (2) รายการค้างคืนเกินกำหนด → ส่งให้เจ้าหน้าที่ (เกินกำหนด = Derived ไม่เก็บเป็นคอลัมน์)
CREATE VIEW v_overdue AS
SELECT l.loan_id, s.student_id, s.first_name || ' ' || s.last_name AS student_name,
       e.equip_name, l.due_date, TRUNC(SYSDATE) - l.due_date AS days_late
FROM loan l
JOIN student   s ON s.student_id = l.student_id
JOIN equipment e ON e.equip_id   = l.equip_id
WHERE l.return_date IS NULL
  AND l.due_date < TRUNC(SYSDATE);

-- (3) ประวัติการยืม "ของตัวเอง" → ส่งให้นักศึกษา
--     USER คือชื่อผู้ใช้ที่ล็อกอินอยู่ ผู้ใช้นักศึกษาตั้งชื่อเป็น STD + รหัสนักศึกษา
CREATE VIEW v_my_loans AS
SELECT l.loan_id, e.equip_name, l.loan_date, l.due_date, l.return_date, l.status
FROM loan l
JOIN equipment e ON e.equip_id = l.equip_id
WHERE 'STD' || l.student_id = USER;

-- A6 ตรวจผล : TABLE 4 / VIEW 3 / INDEX ----------------------------------------
SELECT object_type, COUNT(*) AS n
FROM user_objects
WHERE object_type IN ('TABLE','VIEW','INDEX')
GROUP BY object_type
ORDER BY object_type;
