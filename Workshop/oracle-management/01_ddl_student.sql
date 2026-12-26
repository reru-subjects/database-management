-- =====================================================================
-- INF2203 Workshop SQL บน Oracle : ระบบยืม-คืนอุปกรณ์ — ส่วน A : DDL
-- ชื่อ-นามสกุล ______________________  รหัสนักศึกษา _____________
-- เชื่อมต่อด้วยผู้ใช้ BORROW_OWNER · เติมช่อง ____ แล้วรันทีละคำสั่ง (Ctrl+Enter)
-- =====================================================================

-- A1 ตารางจาก External Entity ----------------------------------------------
-- ตัวอย่าง (ให้ไว้แล้ว): VARCHAR2(n CHAR) นับเป็นตัวอักษร เหมาะกับภาษาไทย
CREATE TABLE student (
    student_id VARCHAR2(12)       CONSTRAINT pk_student PRIMARY KEY,
    first_name VARCHAR2(60 CHAR)  NOT NULL,
    last_name  VARCHAR2(60 CHAR)  NOT NULL,
    major      VARCHAR2(60 CHAR),
    phone      VARCHAR2(15),
    email      VARCHAR2(120)      NOT NULL CONSTRAINT uq_student_email UNIQUE
);

-- A1.1 เติมช่อง: ตารางเจ้าหน้าที่ (คีย์หลักชื่อ pk_staff)
CREATE TABLE staff (
    staff_id   VARCHAR2(10)       CONSTRAINT ____ ____ ____,
    first_name VARCHAR2(60 CHAR)  ____ ____,
    last_name  VARCHAR2(60 CHAR)  NOT NULL,
    position   VARCHAR2(60 CHAR)
);

-- A2 ตารางข้อมูลที่ระบบเก็บ -----------------------------------------------------
-- A2.1 เติมช่อง: สถานะเริ่มต้น 'พร้อมใช้' และรับได้เฉพาะ 3 ค่า
CREATE TABLE equipment (
    equip_id      VARCHAR2(10)       CONSTRAINT pk_equipment PRIMARY KEY,
    equip_name    VARCHAR2(100 CHAR) NOT NULL,
    category      VARCHAR2(40 CHAR)  NOT NULL,
    serial_no     VARCHAR2(40)       CONSTRAINT uq_equip_serial ____,
    status        VARCHAR2(20 CHAR)  ____ 'พร้อมใช้' NOT NULL
                  CONSTRAINT chk_equip_status CHECK (status IN (____, ____, ____)),
    purchase_date ____
);

-- A2.2 เติมช่อง: ตารางการยืม
CREATE TABLE loan (
    loan_id     NUMBER GENERATED ALWAYS AS ____ (START WITH 1001)
                CONSTRAINT pk_loan PRIMARY KEY,
    student_id  VARCHAR2(12) NOT NULL
                CONSTRAINT fk_loan_student REFERENCES ____(____),
    equip_id    VARCHAR2(10) NOT NULL
                CONSTRAINT fk_loan_equip REFERENCES ____(____),
    staff_id    VARCHAR2(10) NOT NULL
                CONSTRAINT fk_loan_staff REFERENCES staff(staff_id),
    loan_date   DATE DEFAULT TRUNC(____) NOT NULL,
    due_date    DATE NOT NULL,
    return_date DATE,
    status      VARCHAR2(20 CHAR) DEFAULT 'กำลังยืม' NOT NULL
                CONSTRAINT chk_loan_status CHECK (status IN ('กำลังยืม','คืนแล้ว')),
    CONSTRAINT chk_loan_due    CHECK (due_date ____ loan_date),
    CONSTRAINT chk_loan_return CHECK (return_date IS NULL OR return_date >= loan_date)
);

-- A3 ALTER TABLE ----------------------------------------------------------
-- A3.1 เพิ่มคอลัมน์ note VARCHAR2(200 CHAR) ในตาราง loan
ALTER TABLE loan ____ (note VARCHAR2(200 CHAR));
-- A3.2 ขยาย phone ของ student เป็น VARCHAR2(20)
ALTER TABLE student ____ (phone VARCHAR2(20));
-- A3.3 เขียนเอง: เพิ่มข้อจำกัดชื่อ chk_student_email ให้อีเมลต้องมี @


-- A4 INDEX ----------------------------------------------------------------
-- เขียนเอง: ดัชนีชื่อ idx_loan_student บนคอลัมน์ student_id ของตาราง loan


-- A5 VIEW : ข้อมูลที่ไหลออกจากระบบใน Context Diagram --------------------------------
-- A5.1 เติมช่อง: อุปกรณ์ที่ว่าง (ส่งให้นักศึกษา)
CREATE VIEW v_equipment_available AS
SELECT equip_id, equip_name, category
FROM equipment
WHERE status = ____;

-- A5.2 ให้ไว้แล้ว: รายการค้างคืนเกินกำหนด (ส่งให้เจ้าหน้าที่)
CREATE VIEW v_overdue AS
SELECT l.loan_id, s.student_id, s.first_name || ' ' || s.last_name AS student_name,
       e.equip_name, l.due_date, TRUNC(SYSDATE) - l.due_date AS days_late
FROM loan l
JOIN student   s ON s.student_id = l.student_id
JOIN equipment e ON e.equip_id   = l.equip_id
WHERE l.return_date IS NULL
  AND l.due_date < TRUNC(SYSDATE);

-- A5.3 ให้ไว้แล้ว: ประวัติการยืมของตัวเอง (USER = ชื่อผู้ใช้ที่ล็อกอินอยู่)
CREATE VIEW v_my_loans AS
SELECT l.loan_id, e.equip_name, l.loan_date, l.due_date, l.return_date, l.status
FROM loan l
JOIN equipment e ON e.equip_id = l.equip_id
WHERE 'STD' || l.student_id = USER;

-- A6 ตรวจผล : ต้องได้ TABLE 4 และ VIEW 3 ----------------------------------------
SELECT object_type, COUNT(*) AS n
FROM user_objects
WHERE object_type IN ('TABLE','VIEW','INDEX')
GROUP BY object_type
ORDER BY object_type;
