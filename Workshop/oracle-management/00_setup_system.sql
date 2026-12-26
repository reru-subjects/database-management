-- =====================================================================
-- INF2203 Workshop SQL บน Oracle : ระบบยืม-คืนอุปกรณ์
-- 00_setup_system.sql — รันด้วยผู้ใช้ SYSTEM (หรือ DBA) ครั้งเดียวก่อนเริ่ม
-- เชื่อมต่อ Pluggable Database: FREEPDB1 (Oracle Free 23ai/26ai)
--                              XEPDB1   (Oracle XE 21c)  หรือ ORCLPDB (19c)
-- ใน SQL Developer ให้กด F5 (Run Script) ทั้งไฟล์
-- =====================================================================

-- ตรวจชุดอักขระ: ต้องเป็น AL32UTF8 จึงเก็บภาษาไทยได้ถูกต้อง
SELECT value AS charset FROM nls_database_parameters WHERE parameter = 'NLS_CHARACTERSET';

-- ล้างผู้ใช้และ role เก่า (ให้รันซ้ำได้)
BEGIN
  FOR u IN (SELECT username FROM dba_users
             WHERE username IN ('BORROW_OWNER','STF01','STD66001','STD66002')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
  FOR r IN (SELECT role FROM dba_roles
             WHERE role IN ('BORROW_STAFF_ROLE','BORROW_STUDENT_ROLE')) LOOP
    EXECUTE IMMEDIATE 'DROP ROLE ' || r.role;
  END LOOP;
END;
/

-- ผู้ใช้เจ้าของตาราง (ใน Oracle "ผู้ใช้ 1 คน = 1 schema")
CREATE USER borrow_owner IDENTIFIED BY "Lab#Owner2026"
  DEFAULT TABLESPACE users
  QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO borrow_owner;

-- ตรวจผล
SELECT username, default_tablespace, created FROM dba_users WHERE username = 'BORROW_OWNER';
