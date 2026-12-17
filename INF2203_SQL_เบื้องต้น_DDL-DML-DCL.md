# ภาษา SQL เบื้องต้นสำหรับผู้เริ่มต้น

**สร้างฐานข้อมูล CP VIRTUAL RUN ด้วย DDL · DML · DCL บน PostgreSQL**

เอกสารประกอบการสอน รายวิชา INF2203 การจัดการฐานข้อมูล
อาจารย์ ดร.เขมวิทย์ จิตตะยโศธร · คณะเทคโนโลยีสารสนเทศ มหาวิทยาลัยราชภัฏร้อยเอ็ด

---

## สารบัญ

1. ข้อมูลรายวิชาและวัตถุประสงค์การเรียนรู้
2. บทนำ: SQL คืออะไร และทำไมต้องเรียน
3. ปูพื้นฐานจากศูนย์: ฐานข้อมูล ตาราง และเครื่องมือ
4. DDL: สร้างโครงสร้างฐานข้อมูล
5. DML: เพิ่ม แก้ ลบ และค้นหาข้อมูล
6. DCL: กำหนดสิทธิ์ผู้ใช้
7. อ่านข้อความ ERROR ให้เป็น
8. ใช้ AI ช่วยเรียน SQL อย่างมีวิจารณญาณ
9. จริยธรรม กฎหมาย และความซื่อสัตย์ทางวิชาการ
10. กิจกรรมในชั้นเรียน
11. แบบฝึกหัดท้ายบทพร้อมแนวตอบ
12. เกณฑ์การประเมิน เอกสารอ้างอิง และหมายเหตุสำหรับอาจารย์

---

## ส่วนที่ 1: ข้อมูลรายวิชาและวัตถุประสงค์การเรียนรู้

| รายการ | รายละเอียด |
|---|---|
| รายวิชา | INF2203 การจัดการฐานข้อมูล |
| หัวข้อ | ภาษา SQL: DDL, DML, TCL และ DCL |
| กลุ่มเป้าหมาย | นักศึกษาที่ **ไม่มีพื้นฐาน** การเขียนโปรแกรมหรือฐานข้อมูลมาก่อน |
| จำนวนคาบ | บรรยายและสาธิต 3 ชั่วโมง + Workshop ใบงาน SQL 3 ชั่วโมง |
| ความรู้พื้นฐาน | ใช้คอมพิวเตอร์และพิมพ์ภาษาอังกฤษได้ (ถ้าเคยเรียน ER-Diagram มาแล้วจะเข้าใจเร็วขึ้น แต่ไม่บังคับ) |
| เครื่องมือ | PostgreSQL รุ่น 18 หรือ 19 + pgAdmin 4 |
| เอกสารคู่กัน | ใบงาน SQL (DDL · DML · DCL) และไฟล์ `01_ddl_student.sql`, `02_dml_student.sql`, `03_dcl_student.sql` |

### ผลลัพธ์การเรียนรู้ (Learning Outcomes)

เมื่อเรียนจบบทนี้ นักศึกษาสามารถ

1. บอกหน้าที่ของคำสั่ง SQL ทั้ง 4 กลุ่ม (DDL, DML, TCL, DCL) และยกตัวอย่างคำสั่งในแต่ละกลุ่มได้ (**Remember**)
2. อธิบายความหมายของตาราง แถว คอลัมน์ Primary Key และ Foreign Key โดยใช้ตัวอย่างจากระบบ CP VIRTUAL RUN ได้ (**Understand**)
3. เขียนคำสั่ง CREATE TABLE พร้อมชนิดข้อมูลและข้อจำกัด และเขียนคำสั่ง INSERT, UPDATE, DELETE, SELECT ให้ทำงานได้ถูกต้องบน PostgreSQL (**Apply**)
4. วิเคราะห์ข้อความ ERROR ที่ PostgreSQL แจ้ง และระบุสาเหตุพร้อมวิธีแก้ได้ (**Analyze**)
5. ตรวจสอบชุดคำสั่ง GRANT ว่าให้สิทธิ์เกินความจำเป็นหรือไม่ ด้วยการทดสอบ SET ROLE และประเมินคำตอบที่ได้จาก AI ได้ (**Evaluate**)
6. ออกแบบชุดคำสั่ง SQL ที่สร้างตาราง ใส่ข้อมูล และกำหนดสิทธิ์ของระบบงานขนาดเล็กได้ครบวงจร (**Create**)

---

## ส่วนที่ 2: บทนำ — SQL คืออะไร และทำไมต้องเรียน

ลองนึกถึงกิจกรรม **CP VIRTUAL RUN 2026** ที่นักศึกษาสมัครวิ่ง ส่งรูปผลการวิ่ง แล้วเจ้าหน้าที่ตรวจและมอบรางวัล ถ้าเก็บข้อมูลไว้ใน Excel ไฟล์เดียว จะเจอปัญหาเหล่านี้ทันที

- นักศึกษา 500 คน ส่งผลคนละ 30 ครั้ง ได้ 15,000 แถว ค้นหา "ใครวิ่งครบ 200 กม." ต้องกรองเองทีละขั้น
- เจ้าหน้าที่สองคนเปิดไฟล์พร้อมกัน แล้วบันทึกทับกัน
- ทุกคนที่เปิดไฟล์ได้ เห็นน้ำหนักและเบอร์โทรของนักศึกษาทุกคน

**ระบบจัดการฐานข้อมูล (Database Management System: DBMS)** แก้ปัญหาเหล่านี้ได้ และภาษาที่ใช้ "สั่งงาน" DBMS คือ **SQL (Structured Query Language)** อ่านว่า "เอส-คิว-แอล" หรือ "ซี-เควล" เป็นภาษามาตรฐานที่ใช้ได้กับ PostgreSQL, MySQL, SQL Server, Oracle และ SQLite โดยมีรายละเอียดต่างกันเล็กน้อย

> 💡 **SQL ไม่ใช่การเขียนโปรแกรมแบบที่กลัวกัน** SQL เป็นภาษาแบบ "บอกว่าต้องการอะไร" (Declarative) เช่น "ขอชื่อนักศึกษาที่วิ่งเกิน 100 กม." โดยไม่ต้องบอกว่าค้นทีละแถวอย่างไร DBMS คิดวิธีค้นให้เอง

### เชื่อมโยงกับบทก่อนหน้า

ถ้าเคยเรียนบทก่อนหน้ามาแล้ว จะเห็นเส้นทางดังนี้

| บท | ผลลัพธ์ | ในบทนี้ใช้ทำอะไร |
|---|---|---|
| ER-Diagram (บทที่ 7) | ภาพเอนติตี้และความสัมพันธ์ | รู้ว่าต้องมีตารางอะไรบ้าง |
| Normalization | ตารางที่ไม่ซ้ำซ้อน (3NF) | รู้ว่าแต่ละตารางมีคอลัมน์อะไร |
| วิเคราะห์โจทย์ CP VIRTUAL RUN | Relational Schema 9 ตาราง + Data Dictionary | **แบบ** ที่จะนำมาสร้างจริงด้วย SQL |
| **บทนี้: SQL** | ฐานข้อมูลที่ใช้งานได้จริง | สร้าง ใส่ข้อมูล ค้นหา และกำหนดสิทธิ์ |

ถ้ายังไม่เคยเรียนบทเหล่านั้น ไม่เป็นไร บทนี้อธิบายทุกอย่างตั้งแต่ศูนย์

---

## ส่วนที่ 3: ปูพื้นฐานจากศูนย์ — ฐานข้อมูล ตาราง และเครื่องมือ

### 3.1 ฐานข้อมูลคืออะไร: เทียบกับสิ่งที่รู้จัก

| คำในฐานข้อมูล | ภาษาอังกฤษ | เทียบกับ Excel | ตัวอย่างใน CP VIRTUAL RUN |
|---|---|---|---|
| ฐานข้อมูล | Database | ไฟล์ Excel ทั้งไฟล์ | ฐานข้อมูลของกิจกรรมวิ่ง |
| สคีมา | Schema | โฟลเดอร์ที่รวมชีตไว้เป็นกลุ่ม | `cp_learn` |
| ตาราง | Table | ชีตหนึ่งแผ่น | `student`, `run_result` |
| คอลัมน์ | Column / Attribute | หัวคอลัมน์ | `first_name`, `distance_km` |
| แถว | Row / Record / Tuple | หนึ่งบรรทัดข้อมูล | นักศึกษา 66001 กานดา ใจดี |
| ชนิดข้อมูล | Data Type | รูปแบบเซลล์ (ตัวเลข วันที่ ข้อความ) | `DATE`, `NUMERIC(6,2)` |

ตัวอย่างตาราง `student` ที่จะสร้างในบทนี้

| student_id | first_name | last_name | program_id |
|---|---|---|---|
| 66001 | กานดา | ใจดี | IT |
| 66002 | ธนพล | รักวิ่ง | CS |
| 66003 | ปิยะ | เร็วจริง | AI |

ต่างจาก Excel ตรงที่ **ทุกคอลัมน์ต้องกำหนดชนิดข้อมูลไว้ล่วงหน้า** และ **ฐานข้อมูลจะปฏิเสธข้อมูลที่ผิดกติกา** เช่น พิมพ์ตัวอักษรลงในคอลัมน์ตัวเลข หรือใส่รหัสหลักสูตรที่ไม่มีอยู่จริง

### 3.2 คีย์: บัตรประชาชนของข้อมูล

- **Primary Key (PK) คีย์หลัก** คือคอลัมน์ที่ใช้ระบุแถวได้ไม่ซ้ำกัน เหมือนเลขบัตรประชาชน ตาราง `student` ใช้ `student_id` เป็น PK จึงไม่มีนักศึกษาสองคนที่รหัสเดียวกัน และ PK ห้ามว่าง
- **Foreign Key (FK) คีย์นอก** คือคอลัมน์ที่ "ชี้" ไปยัง PK ของตารางอื่น เช่น `student.program_id` ชี้ไปที่ `program.program_id` ฐานข้อมูลจะไม่ยอมให้ใส่รหัสหลักสูตร `XX` ถ้าตาราง `program` ไม่มี `XX`

```text
 ตาราง program (ตารางแม่)               ตาราง student (ตารางลูก)
 program_id (PK)                        student_id (PK)    program_id (FK)
 ───────────────                        ───────────────    ───────────────
 IT   ◄──────────────────────────────── 66001              IT
 CS   ◄──────────────────────────────── 66002              CS
 AI   ◄──────────────────────────────── 66003              AI
                                        66009              XX   ✗ ไม่มีในตารางแม่
```

### 3.3 PostgreSQL และ pgAdmin ต่างกันอย่างไร

| เครื่องมือ | หน้าที่ | เทียบกับ |
|---|---|---|
| **PostgreSQL** (เซิร์ฟเวอร์) | เก็บข้อมูลและประมวลผลคำสั่ง SQL ทำงานเบื้องหลัง ไม่มีหน้าจอ | ครัวของร้านอาหาร |
| **pgAdmin 4** (โปรแกรมลูกข่าย) | หน้าจอให้เราพิมพ์คำสั่ง SQL และดูผลลัพธ์ | พนักงานรับออร์เดอร์ |
| **psql** (โปรแกรมบรรทัดคำสั่ง) | พิมพ์คำสั่ง SQL ใน Terminal | สั่งอาหารทางโทรศัพท์ |

เราพิมพ์คำสั่งใน pgAdmin → pgAdmin ส่งไปให้ PostgreSQL → PostgreSQL ทำงานแล้วส่งผลกลับมาแสดง

### 3.4 ติดตั้งและเปิดใช้งาน (Windows)

1. ดาวน์โหลดตัวติดตั้ง PostgreSQL จาก postgresql.org → Download → Windows (ตัวติดตั้งรวม pgAdmin 4 ไว้แล้ว) เลือกรุ่น **18 หรือ 19**
2. กด Next ตามค่าเริ่มต้น ตั้งรหัสผ่านของผู้ใช้ `postgres` แล้ว **จดไว้** พอร์ตใช้ `5432`
3. เปิด pgAdmin 4 → คลิก Servers → PostgreSQL → ใส่รหัสผ่านที่ตั้งไว้
4. คลิกขวาที่ฐานข้อมูล `postgres` → **Query Tool** จะได้หน้าต่างสำหรับพิมพ์ SQL
5. ทดลองพิมพ์คำสั่งแรก แล้วกด **F5** (หรือปุ่ม ▶ Execute)

```sql
SELECT 'สวัสดี SQL' AS ข้อความ, CURRENT_DATE AS วันนี้;
```

ถ้าเห็นตารางผลลัพธ์หนึ่งแถว แปลว่าพร้อมเรียนแล้ว

> 💡 **วิธีอ่านผลลัพธ์ในเอกสารนี้** ผลลัพธ์ที่แสดงในกรอบ เขียนแบบโปรแกรม psql (ขีดแบ่งคอลัมน์ด้วย `|`) ใน pgAdmin จะเห็นเป็นตารางในแท็บ Data Output แต่ค่าเหมือนกัน ทุกตัวอย่างในเอกสารนี้รันต่อกันตามลำดับ ถ้าข้ามบางข้อ ผลอาจต่างจากที่แสดง

> ⚠️ **PostgreSQL 14 หมดระยะสนับสนุนแล้ว** (หยุดออกแพตช์ตั้งแต่ 12 พฤศจิกายน 2026) ห้องปฏิบัติการที่ยังใช้รุ่น 14 ควรอัปเกรด คำสั่งทั้งหมดในเอกสารนี้ทดสอบบน PostgreSQL 16 และใช้ได้กับรุ่น 15 ขึ้นไป

### 3.5 กติกาการเขียน SQL ที่ต้องรู้ก่อนเริ่ม

| กติกา | ตัวอย่าง | หมายเหตุ |
|---|---|---|
| จบคำสั่งด้วย `;` | `SELECT 1;` | บอกว่าคำสั่งจบแล้ว |
| คำสงวนพิมพ์เล็กหรือใหญ่ก็ได้ | `select` = `SELECT` | นิยมพิมพ์ใหญ่ให้อ่านง่าย |
| ข้อความและวันที่ใช้ `'เครื่องหมายคำพูดเดี่ยว'` | `'กานดา'`, `'2026-04-01'` | ห้ามใช้ `"` กับข้อความ |
| `"เครื่องหมายคำพูดคู่"` ใช้กับ **ชื่อ** ตาราง/คอลัมน์ | `"ชื่อแปลก ๆ"` | ไม่แนะนำ ตั้งชื่อเป็นอังกฤษตัวเล็กมีขีดล่างดีที่สุด |
| คอมเมนต์บรรทัดเดียว `--` | `-- นี่คือคำอธิบาย` | ไม่ถูกประมวลผล |
| คอมเมนต์หลายบรรทัด `/* */` | `/* ... */` | |
| ตัวเลขไม่ต้องใส่เครื่องหมายคำพูด | `120.5` | |
| ค่าว่างใช้ `NULL` | `NULL` | ไม่ใช่ศูนย์ และไม่ใช่ข้อความว่าง |

> 💡 **รันเฉพาะส่วน** ใน pgAdmin ถ้าลากเลือกข้อความบางส่วนแล้วกด F5 จะรันเฉพาะส่วนที่เลือก ใช้บ่อยมากในใบงาน

### 3.6 คำสั่ง SQL แบ่งเป็น 4 กลุ่ม

| กลุ่ม | ชื่อเต็ม | ใช้ทำอะไร | คำสั่งหลัก | เทียบกับการสร้างบ้าน |
|---|---|---|---|---|
| **DDL** | Data Definition Language | สร้างและแก้ **โครงสร้าง** | `CREATE`, `ALTER`, `DROP`, `TRUNCATE` | สร้างห้อง ตู้ ลิ้นชัก |
| **DML** | Data Manipulation Language | จัดการ **ข้อมูล** | `INSERT`, `UPDATE`, `DELETE`, `SELECT` | เก็บของเข้าตู้ หยิบ ย้าย ทิ้ง |
| **TCL** | Transaction Control Language | ควบคุมให้หลายคำสั่งสำเร็จหรือยกเลิกพร้อมกัน | `BEGIN`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` | ย้ายของทั้งชุดหรือไม่ย้ายเลย |
| **DCL** | Data Control Language | กำหนด **สิทธิ์** | `CREATE ROLE`, `GRANT`, `REVOKE` | แจกกุญแจห้อง |

### 3.7 สคีมา (Schema): กล่องเก็บตาราง

ฐานข้อมูลหนึ่งมีได้หลายสคีมา ในบทนี้เราสร้างสคีมาชื่อ `cp_learn` เพื่อแยกตารางของบทเรียนออกจากสคีมา `cp_vrun` ของใบงาน จะได้ทดลองผิดได้โดยไม่กระทบงานจริง

```sql
DROP SCHEMA IF EXISTS cp_learn CASCADE;   -- ลบของเก่า (ถ้ามี) เพื่อเริ่มใหม่
CREATE SCHEMA cp_learn;                   -- สร้างสคีมาใหม่
SET search_path TO cp_learn;              -- บอกว่าต่อจากนี้ให้ทำงานในสคีมานี้
```

> ⚠️ ทุกครั้งที่เปิด Query Tool ใหม่ ต้องรัน `SET search_path TO cp_learn;` ก่อน ไม่อย่างนั้นจะเจอ ERROR ว่า `relation "student" does not exist`

---

## ส่วนที่ 4: DDL — สร้างโครงสร้างฐานข้อมูล

### 4.1 ชนิดข้อมูลที่ใช้บ่อย

| ชนิดข้อมูล | เก็บอะไร | ตัวอย่างค่า | ใช้ในคอลัมน์ |
|---|---|---|---|
| `VARCHAR(n)` | ข้อความยาวไม่เกิน n ตัวอักษร | `'กานดา'` | `first_name VARCHAR(60)` |
| `TEXT` | ข้อความไม่จำกัดความยาว | `'หมายเหตุยาว ๆ'` | คำอธิบาย |
| `INT` | จำนวนเต็ม | `120` | `max_run_minutes` |
| `NUMERIC(p,s)` | ทศนิยมแม่นยำ p หลัก มีทศนิยม s หลัก | `123.45` | `distance_km NUMERIC(6,2)` |
| `DATE` | วันที่ | `'2026-04-01'` | `reg_open_date` |
| `TIMESTAMP` | วันที่และเวลา | `'2026-04-01 07:30'` | `submitted_at` |
| `INTERVAL` | ช่วงเวลา | `'01:50'` (1 ชม. 50 นาที) | `duration` |
| `BOOLEAN` | จริง/เท็จ | `TRUE`, `FALSE` | สถานะเปิด-ปิด |

> 💡 **ทำไมรหัสนักศึกษาเป็น VARCHAR ไม่ใช่ INT** เพราะเราไม่นำรหัสไปบวกลบ และรหัสบางแบบขึ้นต้นด้วย 0 ถ้าเก็บเป็นตัวเลข เลข 0 ข้างหน้าจะหายไป กฎง่าย ๆ: **ถ้าไม่ได้คำนวณ ให้เก็บเป็นข้อความ** (รหัส เบอร์โทร รหัสไปรษณีย์)

### 4.2 CREATE TABLE: สร้างตารางแรก

รูปแบบคำสั่ง

```text
CREATE TABLE ชื่อตาราง (
    ชื่อคอลัมน์1  ชนิดข้อมูล  [ข้อจำกัด],
    ชื่อคอลัมน์2  ชนิดข้อมูล  [ข้อจำกัด],
    ...
);
```

ตัวอย่าง: ตารางหลักสูตร

```sql
CREATE TABLE program (
    program_id      VARCHAR(10)  PRIMARY KEY,                 -- คีย์หลัก
    program_name_th VARCHAR(120) NOT NULL,                    -- ห้ามว่าง
    edu_level       VARCHAR(20)  NOT NULL
                    CHECK (edu_level IN ('ปริญญาตรี','บัณฑิตศึกษา'))  -- ค่าที่อนุญาต
);
```

อ่านทีละบรรทัด

| บรรทัด | ความหมาย |
|---|---|
| `CREATE TABLE program (` | สร้างตารางชื่อ program เปิดวงเล็บเพื่อบอกคอลัมน์ |
| `program_id VARCHAR(10) PRIMARY KEY,` | คอลัมน์รหัส ข้อความไม่เกิน 10 ตัว เป็นคีย์หลัก (ห้ามซ้ำ ห้ามว่าง) |
| `program_name_th VARCHAR(120) NOT NULL,` | ชื่อภาษาไทย ห้ามว่าง |
| `CHECK (edu_level IN (...))` | รับเฉพาะ 2 ค่าที่ระบุ พิมพ์ผิดจะถูกปฏิเสธ |
| `);` | ปิดวงเล็บและจบคำสั่ง (คอลัมน์สุดท้าย **ไม่มี** จุลภาค) |

### 4.3 ข้อจำกัด (Constraints): กติกาที่ฐานข้อมูลบังคับให้เอง

| ข้อจำกัด | ความหมาย | ตัวอย่าง |
|---|---|---|
| `PRIMARY KEY` | ห้ามซ้ำ + ห้ามว่าง | `student_id VARCHAR(12) PRIMARY KEY` |
| `NOT NULL` | ห้ามว่าง | `first_name VARCHAR(60) NOT NULL` |
| `UNIQUE` | ห้ามซ้ำ (ว่างได้) | `email VARCHAR(120) UNIQUE` |
| `DEFAULT ค่า` | ถ้าไม่ระบุ ใช้ค่านี้ | `status VARCHAR(20) DEFAULT 'รอตรวจสอบ'` |
| `CHECK (เงื่อนไข)` | ค่าต้องผ่านเงื่อนไข | `CHECK (distance_km >= 0)` |
| `REFERENCES ตาราง(คอลัมน์)` | Foreign Key: ค่าต้องมีอยู่ในตารางแม่ | `program_id ... REFERENCES program(program_id)` |
| `ON DELETE CASCADE` | ลบแถวแม่ แถวลูกถูกลบตาม | ลบการสมัคร → ผลการวิ่งหายตาม |

สร้างตารางที่เหลือของบทเรียน **ตามลำดับ** ตารางแม่ก่อนตารางลูก

```sql
CREATE TABLE student (
    student_id VARCHAR(12)  PRIMARY KEY,
    first_name VARCHAR(60)  NOT NULL,
    last_name  VARCHAR(60)  NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    program_id VARCHAR(10)  NOT NULL REFERENCES program(program_id)
);

CREATE TABLE staff (
    staff_id   VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    position   VARCHAR(60)
);

CREATE TABLE activity (
    activity_id     VARCHAR(10)  PRIMARY KEY,
    activity_name   VARCHAR(120) NOT NULL,
    reg_open_date   DATE NOT NULL,
    reg_close_date  DATE NOT NULL,
    max_run_minutes INT  NOT NULL DEFAULT 120,
    CHECK (reg_close_date >= reg_open_date)
);

CREATE TABLE registration (
    student_id    VARCHAR(12) REFERENCES student(student_id),
    activity_id   VARCHAR(10) REFERENCES activity(activity_id),
    registered_at TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    weight_kg     NUMERIC(5,2) NOT NULL CHECK (weight_kg > 0),
    height_cm     NUMERIC(5,2) NOT NULL CHECK (height_cm > 0),
    PRIMARY KEY (student_id, activity_id)          -- คีย์หลักผสม 2 คอลัมน์
);

CREATE TABLE run_result (
    student_id   VARCHAR(12),
    activity_id  VARCHAR(10),
    submitted_at TIMESTAMP,
    distance_km  NUMERIC(6,2) NOT NULL CHECK (distance_km >= 0),
    duration     INTERVAL     NOT NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'รอตรวจสอบ'
                 CHECK (status IN ('รอตรวจสอบ','อนุมัติ','ไม่อนุมัติ')),
    checked_by   VARCHAR(10)  REFERENCES staff(staff_id),
    PRIMARY KEY (student_id, activity_id, submitted_at),
    FOREIGN KEY (student_id, activity_id)
        REFERENCES registration(student_id, activity_id) ON DELETE CASCADE
);
```

> 💡 **PRIMARY KEY แบบผสม** `registration` ใช้ `(student_id, activity_id)` เป็นคีย์ร่วม เพราะนักศึกษาหนึ่งคนสมัครได้หลายกิจกรรม (คนละปี) แต่สมัครกิจกรรมเดียวกันซ้ำไม่ได้ เมื่อคีย์มีหลายคอลัมน์ ต้องเขียนแยกเป็นบรรทัด `PRIMARY KEY (...)` ท้ายตาราง

**ลำดับการสร้าง** ถ้าสลับลำดับ เช่น สร้าง `student` ก่อน `program` จะเจอ ERROR เพราะ FK ชี้ไปยังตารางที่ยังไม่มี

```text
program ──► student ──► registration ──► run_result
activity ─────────────►      ▲               ▲
staff ───────────────────────────────────────┘
```

### 4.4 ALTER TABLE: แก้โครงสร้างหลังสร้างแล้ว

```sql
-- เพิ่มคอลัมน์
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
-- เปลี่ยนชนิดข้อมูล
ALTER TABLE student ALTER COLUMN phone TYPE VARCHAR(20);
-- เพิ่มข้อจำกัดภายหลัง (ตั้งชื่อเพื่อให้อ่าน ERROR ง่าย)
ALTER TABLE student ADD CONSTRAINT chk_email CHECK (email LIKE '%_@_%');
-- เปลี่ยนชื่อคอลัมน์
ALTER TABLE staff RENAME COLUMN position TO job_title;
```

### 4.5 DROP กับ TRUNCATE: ลบแบบไหน

| คำสั่ง | ลบข้อมูล | ลบโครงสร้าง | ย้อนกลับได้? |
|---|---|---|---|
| `DELETE FROM t;` (DML) | ✅ เลือกแถวได้ด้วย WHERE | ❌ | ได้ ถ้าอยู่ใน Transaction |
| `TRUNCATE TABLE t;` | ✅ ทุกแถว เร็วมาก | ❌ | ได้ใน Transaction ของ PostgreSQL แต่อย่าประมาท |
| `DROP TABLE t;` | ✅ | ✅ ตารางหายไปทั้งหมด | ไม่ได้ (นอก Transaction) |

```sql
CREATE TABLE tmp_test (id INT PRIMARY KEY, note TEXT);
INSERT INTO tmp_test VALUES (1, 'ทดลอง'), (2, 'ทดลองอีก');
TRUNCATE TABLE tmp_test;                  -- ข้อมูลหาย ตารางยังอยู่
SELECT COUNT(*) AS rows_left FROM tmp_test;
DROP TABLE tmp_test;                      -- ตารางหายไปทั้งหมด
```

ผลลัพธ์

```text
 rows_left
-----------
         0
```

### 4.6 INDEX: สารบัญท้ายเล่มของตาราง

ถ้าค้นหาผลการวิ่งตามสถานะบ่อย ๆ ให้สร้างดัชนี เหมือนสารบัญท้ายหนังสือที่ช่วยเปิดไปหน้าที่ต้องการได้ทันที แลกกับการเพิ่มข้อมูลช้าลงเล็กน้อย

```sql
CREATE INDEX idx_run_status ON run_result(status);
```

> 💡 คอลัมน์ที่เป็น PRIMARY KEY และ UNIQUE มีดัชนีให้อัตโนมัติอยู่แล้ว

### 4.7 VIEW: ตารางเสมือนที่เก็บ "คำถาม" ไว้

VIEW ไม่ได้เก็บข้อมูล แต่เก็บคำสั่ง SELECT ไว้ เรียกใช้เหมือนตาราง ประโยชน์คือ (1) ไม่ต้องเขียนคำสั่งยาวซ้ำ (2) คำนวณค่าที่เปลี่ยนตลอด เช่น ระยะทางรวม (3) ซ่อนคอลัมน์ที่เป็นความลับ (ใช้ในส่วน DCL)

```sql
CREATE VIEW v_total_distance AS
SELECT r.student_id,
       COALESCE(SUM(rr.distance_km) FILTER (WHERE rr.status = 'อนุมัติ'), 0) AS total_km
FROM registration r
LEFT JOIN run_result rr
       ON rr.student_id = r.student_id AND rr.activity_id = r.activity_id
GROUP BY r.student_id;
```

คำสั่งนี้มีคำที่ยังไม่ได้เรียน (`SUM`, `LEFT JOIN`, `GROUP BY`) ให้ดูเป็นภาพรวมก่อน จะอธิบายในส่วนที่ 5

### ฝึกปฏิบัติ 4 (DDL)

**4-1** เขียนคำสั่งสร้างตาราง `reward` มีคอลัมน์ `reward_id` (ข้อความ 10 ตัว, PK), `reward_name` (ข้อความ 80 ตัว, ห้ามว่าง), `min_km` (ทศนิยม 6,2 ห้ามว่าง) และ `max_km` (ทศนิยม 6,2 ว่างได้ แต่ถ้ามีค่าต้องมากกว่า `min_km`)

```sql
-- แนวตอบ 4-1
CREATE TABLE reward (
    reward_id   VARCHAR(10)  PRIMARY KEY,
    reward_name VARCHAR(80)  NOT NULL,
    min_km      NUMERIC(6,2) NOT NULL,
    max_km      NUMERIC(6,2),
    CHECK (max_km IS NULL OR max_km > min_km)
);
```

**4-2** เพิ่มคอลัมน์ `program_name_en VARCHAR(120)` ในตาราง `program`

```sql
-- แนวตอบ 4-2
ALTER TABLE program ADD COLUMN program_name_en VARCHAR(120);
```

**4-3** ตรวจว่าในสคีมา `cp_learn` มีตารางและวิวกี่รายการ

```sql
-- แนวตอบ 4-3
SELECT table_type, COUNT(*) AS n
FROM information_schema.tables
WHERE table_schema = 'cp_learn'
GROUP BY table_type ORDER BY table_type;
```

ผลลัพธ์ที่ควรได้

```text
 table_type | n
------------+---
 BASE TABLE | 7
 VIEW       | 1
```

---

## ส่วนที่ 5: DML — เพิ่ม แก้ ลบ และค้นหาข้อมูล

### 5.1 INSERT: เพิ่มข้อมูล

```text
INSERT INTO ชื่อตาราง (คอลัมน์1, คอลัมน์2, ...) VALUES (ค่า1, ค่า2, ...);
```

```sql
-- เพิ่มทีละแถว ระบุชื่อคอลัมน์ (แนะนำ: อ่านง่าย ไม่พังเมื่อมีคอลัมน์ใหม่)
INSERT INTO program (program_id, program_name_th, edu_level, program_name_en)
VALUES ('IT', 'เทคโนโลยีสารสนเทศ', 'ปริญญาตรี', 'Information Technology');

-- เพิ่มหลายแถวในคำสั่งเดียว
INSERT INTO program (program_id, program_name_th, edu_level, program_name_en) VALUES
 ('CS',  'วิทยาการคอมพิวเตอร์',        'ปริญญาตรี',   'Computer Science'),
 ('AI',  'ปัญญาประดิษฐ์',              'ปริญญาตรี',   'Artificial Intelligence'),
 ('MCS', 'วิทยาการคอมพิวเตอร์ (ป.โท)', 'บัณฑิตศึกษา', 'Computer Science (M.Sc.)');

INSERT INTO student (student_id, first_name, last_name, email, program_id, phone) VALUES
 ('66001', 'กานดา', 'ใจดี',    'kanda@cp.example.ac.th',     'IT',  '0811111111'),
 ('66002', 'ธนพล',  'รักวิ่ง',  'thanaphon@cp.example.ac.th', 'CS',  '0822222222'),
 ('66003', 'ปิยะ',   'เร็วจริง', 'piya@cp.example.ac.th',      'AI',  NULL),
 ('67901', 'วิภา',   'ศรีสุข',  'wipa@cp.example.ac.th',      'MCS', '0866666666');

INSERT INTO staff (staff_id, first_name, job_title) VALUES ('ST01', 'สมใจ', 'นักวิชาการศึกษา');

-- ไม่ระบุ max_run_minutes → ได้ค่า DEFAULT 120
INSERT INTO activity (activity_id, activity_name, reg_open_date, reg_close_date)
VALUES ('VR2026', 'CP VIRTUAL RUN 2026', '2026-01-01', '2026-02-14');

INSERT INTO registration (student_id, activity_id, weight_kg, height_cm) VALUES
 ('66001', 'VR2026', 62, 165),
 ('66002', 'VR2026', 70, 172),
 ('66003', 'VR2026', 58, 160);

-- ไม่ระบุ status → ได้ 'รอตรวจสอบ'
INSERT INTO run_result (student_id, activity_id, submitted_at, distance_km, duration) VALUES
 ('66001', 'VR2026', '2026-04-01 07:00', 120.0, '01:50'),
 ('66001', 'VR2026', '2026-04-01 19:00',  95.0, '01:55'),
 ('66002', 'VR2026', '2026-04-02 07:00',  30.0, '02:30'),
 ('66003', 'VR2026', '2026-04-03 06:30', 260.0, '01:58');
```

ลองใส่ข้อมูลผิดกติกา แล้วอ่านข้อความที่ได้ (รันทีละคำสั่ง)

```sql
-- ❌ คาดว่า ERROR: หลักสูตร XX ไม่มีอยู่จริง (Foreign Key)
INSERT INTO student (student_id, first_name, last_name, email, program_id)
VALUES ('66009', 'ทดสอบ', 'ระบบ', 'test@cp.example.ac.th', 'XX');
```

```sql
-- ❌ คาดว่า ERROR: รหัสซ้ำ (Primary Key)
INSERT INTO program (program_id, program_name_th, edu_level) VALUES ('IT', 'ซ้ำ', 'ปริญญาตรี');
```

```sql
-- ❌ คาดว่า ERROR: น้ำหนักติดลบ (CHECK)
INSERT INTO registration (student_id, activity_id, weight_kg, height_cm) VALUES ('67901', 'VR2026', -5, 158);
```

### 5.2 SELECT: ค้นหาข้อมูล

SELECT คือคำสั่งที่ใช้บ่อยที่สุด เริ่มจากง่ายที่สุดแล้วค่อยเพิ่มทีละส่วน

```text
SELECT   คอลัมน์ที่ต้องการ
FROM     ตาราง
WHERE    เงื่อนไขเลือกแถว
ORDER BY คอลัมน์ที่ใช้เรียง
LIMIT    จำนวนแถวสูงสุด;
```

```sql
-- ทุกคอลัมน์ ทุกแถว
SELECT * FROM program;

-- เลือกบางคอลัมน์ และตั้งชื่อหัวคอลัมน์ใหม่ด้วย AS
SELECT student_id AS รหัส, first_name || ' ' || last_name AS ชื่อเต็ม
FROM student;
```

ผลลัพธ์ของคำสั่งที่สอง (`||` คือการต่อข้อความ)

```text
 รหัส  |    ชื่อเต็ม
-------+---------------
 66001 | กานดา ใจดี
 66002 | ธนพล รักวิ่ง
 66003 | ปิยะ เร็วจริง
 67901 | วิภา ศรีสุข
```

#### ตัวดำเนินการใน WHERE

| ตัวดำเนินการ | ความหมาย | ตัวอย่าง |
|---|---|---|
| `=`, `<>` | เท่ากับ, ไม่เท่ากับ | `program_id = 'IT'` |
| `>`, `<`, `>=`, `<=` | มากกว่า น้อยกว่า | `distance_km >= 100` |
| `AND`, `OR`, `NOT` | และ, หรือ, ไม่ | `distance_km > 50 AND status = 'อนุมัติ'` |
| `IN (...)` | อยู่ในรายการ | `program_id IN ('IT','CS')` |
| `BETWEEN a AND b` | อยู่ในช่วง (รวมขอบ) | `distance_km BETWEEN 50 AND 150` |
| `LIKE` | ตรงรูปแบบ (`%` = อะไรก็ได้, `_` = 1 ตัว) | `email LIKE 'p%'` |
| `IS NULL`, `IS NOT NULL` | ว่าง, ไม่ว่าง | `phone IS NULL` |

```sql
-- ผลการวิ่งที่ระยะ 50–150 กม. เรียงจากมากไปน้อย
SELECT student_id, distance_km
FROM run_result
WHERE distance_km BETWEEN 50 AND 150
ORDER BY distance_km DESC;
```

```text
 student_id | distance_km
------------+-------------
 66001      |      120.00
 66001      |       95.00
```

```sql
-- นักศึกษาที่ยังไม่มีเบอร์โทร
SELECT student_id, first_name FROM student WHERE phone IS NULL;
```

```text
 student_id | first_name
------------+------------
 66003      | ปิยะ
```

> ⚠️ **กับดักของ NULL** ห้ามเขียน `phone = NULL` เพราะ NULL แปลว่า "ไม่รู้ค่า" การเปรียบเทียบใด ๆ กับ NULL ได้ผลเป็น "ไม่รู้" เสมอ จึงไม่มีแถวไหนผ่าน ต้องใช้ `IS NULL`

### 5.3 UPDATE: แก้ไขข้อมูล

```text
UPDATE ชื่อตาราง SET คอลัมน์ = ค่าใหม่, ... WHERE เงื่อนไข;
```

```sql
-- เจ้าหน้าที่อนุมัติผลที่วิ่งไม่เกิน 2 ชั่วโมง
UPDATE run_result
   SET status = 'อนุมัติ', checked_by = 'ST01'
 WHERE duration <= INTERVAL '2 hours';

-- ผลที่เกิน 2 ชั่วโมงไม่อนุมัติ
UPDATE run_result
   SET status = 'ไม่อนุมัติ', checked_by = 'ST01'
 WHERE duration > INTERVAL '2 hours';

SELECT status, COUNT(*) AS n FROM run_result GROUP BY status ORDER BY n DESC;
```

```text
  status   | n
-----------+---
 อนุมัติ     | 3
 ไม่อนุมัติ  | 1
```

> 🚨 **UPDATE หรือ DELETE ที่ลืม WHERE จะแก้หรือลบทุกแถวในตาราง** ก่อนรันให้ลองเปลี่ยนคำว่า `UPDATE ... SET ...` เป็น `SELECT * FROM ...` ด้วย WHERE เดียวกันก่อน ดูว่าได้แถวที่ตั้งใจจริงหรือไม่ หรือรันภายใน `BEGIN ... ROLLBACK` (ข้อ 5.8)

### 5.4 DELETE: ลบข้อมูล

```sql
-- ลบผลการวิ่งที่ไม่อนุมัติ (ทดลองใน Transaction แล้วยกเลิก)
BEGIN;
DELETE FROM run_result WHERE status = 'ไม่อนุมัติ';
SELECT COUNT(*) AS after_delete FROM run_result;     -- เหลือ 3
ROLLBACK;
SELECT COUNT(*) AS after_rollback FROM run_result;   -- กลับมาเป็น 4
```

### 5.5 ฟังก์ชันสรุปผล GROUP BY และ HAVING

| ฟังก์ชัน | ความหมาย |
|---|---|
| `COUNT(*)` | นับจำนวนแถว |
| `SUM(คอลัมน์)` | ผลรวม |
| `AVG(คอลัมน์)` | ค่าเฉลี่ย |
| `MIN(คอลัมน์)`, `MAX(คอลัมน์)` | ค่าน้อยสุด, มากสุด |

`GROUP BY` แบ่งแถวเป็นกลุ่มก่อนสรุป ส่วน `HAVING` คือ WHERE ของกลุ่ม (ใช้หลังสรุปแล้ว)

```sql
-- ระยะที่อนุมัติรวมต่อคน แสดงเฉพาะคนที่เกิน 100 กม.
SELECT student_id,
       COUNT(*)         AS ครั้ง,
       SUM(distance_km) AS รวม_กม
FROM run_result
WHERE status = 'อนุมัติ'           -- กรองแถว "ก่อน" จัดกลุ่ม
GROUP BY student_id
HAVING SUM(distance_km) > 100      -- กรองกลุ่ม "หลัง" สรุป
ORDER BY รวม_กม DESC;
```

```text
 student_id | ครั้ง | รวม_กม
------------+-------+--------
 66003      |     1 | 260.00
 66001      |     2 | 215.00
```

> 💡 **ลำดับที่ฐานข้อมูลทำงานจริง** ไม่ใช่ลำดับที่เราเขียน: `FROM` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY` → `LIMIT` จึงใช้ชื่อเล่น (alias) จาก SELECT ใน ORDER BY ได้ แต่ใช้ใน WHERE ไม่ได้

### 5.6 JOIN: ดึงข้อมูลจากหลายตารางมารวมกัน

ข้อมูลถูกแยกเก็บหลายตาราง (เพื่อไม่ให้ซ้ำซ้อน) เวลาแสดงผลจึงต้อง "เย็บ" กลับด้วย JOIN โดยจับคู่คอลัมน์ FK กับ PK

```sql
-- INNER JOIN: แสดงเฉพาะแถวที่จับคู่ได้ทั้งสองฝั่ง
SELECT s.first_name, p.program_name_th, rr.distance_km, rr.status
FROM run_result rr
JOIN student s ON s.student_id = rr.student_id
JOIN program p ON p.program_id = s.program_id
ORDER BY rr.submitted_at;
```

```text
 first_name |  program_name_th   | distance_km |  status
------------+--------------------+-------------+-----------
 กานดา      | เทคโนโลยีสารสนเทศ   |      120.00 | อนุมัติ
 กานดา      | เทคโนโลยีสารสนเทศ   |       95.00 | อนุมัติ
 ธนพล       | วิทยาการคอมพิวเตอร์   |       30.00 | ไม่อนุมัติ
 ปิยะ        | ปัญญาประดิษฐ์         |      260.00 | อนุมัติ
```

`rr`, `s`, `p` คือชื่อย่อของตาราง (Table alias) ช่วยให้เขียนสั้นลง

| ชนิด JOIN | ผลลัพธ์ | ใช้เมื่อ |
|---|---|---|
| `INNER JOIN` (หรือ `JOIN`) | เฉพาะแถวที่จับคู่ได้ | ต้องการข้อมูลที่ครบทั้งสองฝั่ง |
| `LEFT JOIN` | ทุกแถวของตารางซ้าย ฝั่งขวาที่ไม่มีคู่เป็น NULL | อยากเห็น "ทุกคน" แม้ไม่มีข้อมูลคู่ |

```sql
-- LEFT JOIN: นักศึกษาทุกคน พร้อมจำนวนครั้งที่ส่งผล (คนที่ไม่เคยส่งได้ 0)
SELECT s.student_id, s.first_name, COUNT(rr.submitted_at) AS ส่งผล_ครั้ง
FROM student s
LEFT JOIN run_result rr ON rr.student_id = s.student_id
GROUP BY s.student_id, s.first_name
ORDER BY s.student_id;
```

```text
 student_id | first_name | ส่งผล_ครั้ง
------------+------------+------------
 66001      | กานดา      |          2
 66002      | ธนพล       |          1
 66003      | ปิยะ        |          1
 67901      | วิภา        |          0
```

ถ้าเปลี่ยนเป็น `JOIN` ธรรมดา วิภาจะหายไปจากผลลัพธ์ เพราะไม่มีแถวคู่ใน `run_result`

### 5.7 Subquery: คำถามซ้อนคำถาม

```sql
-- นักศึกษาที่ยังไม่ได้สมัครกิจกรรม
SELECT student_id, first_name
FROM student s
WHERE NOT EXISTS (SELECT 1 FROM registration r WHERE r.student_id = s.student_id);

-- ผลการวิ่งที่ไกลกว่าค่าเฉลี่ยของทุกรายการ
SELECT student_id, distance_km
FROM run_result
WHERE distance_km > (SELECT AVG(distance_km) FROM run_result);
```

ผลลัพธ์ (ตามลำดับ)

```text
 student_id | first_name
------------+------------
 67901      | วิภา

 student_id | distance_km
------------+-------------
 66003      |      260.00
```

ใช้ VIEW ที่สร้างไว้ในข้อ 4.7 ได้เหมือนตาราง

```sql
SELECT * FROM v_total_distance ORDER BY total_km DESC;
```

```text
 student_id | total_km
------------+----------
 66003      |   260.00
 66001      |   215.00
 66002      |        0
```

ธนพล (66002) ได้ 0 เพราะผลเดียวที่ส่งไม่ได้รับอนุมัติ ส่วนวิภายังไม่ปรากฏเพราะยังไม่ได้สมัคร

### 5.8 Transaction (TCL): ทำทั้งชุด หรือไม่ทำเลย

ตัวอย่างในชีวิตจริงคือการโอนเงิน: หักเงินบัญชี A และเพิ่มเงินบัญชี B ต้องสำเร็จทั้งคู่ ถ้าสำเร็จแค่ขั้นแรกแล้วไฟดับ เงินจะหายไป Transaction ทำให้ชุดคำสั่ง "สำเร็จพร้อมกันหรือยกเลิกพร้อมกัน"

| คำสั่ง | ความหมาย |
|---|---|
| `BEGIN;` | เริ่มชุดคำสั่ง |
| `COMMIT;` | ยืนยัน บันทึกถาวร |
| `ROLLBACK;` | ยกเลิกทั้งหมดตั้งแต่ BEGIN |
| `SAVEPOINT ชื่อ;` | จุดบันทึกย่อย |
| `ROLLBACK TO ชื่อ;` | ยกเลิกย้อนไปถึงจุดบันทึกนั้น |

```sql
BEGIN;
  UPDATE staff SET job_title = 'หัวหน้างานกิจการนักศึกษา' WHERE staff_id = 'ST01';
  SAVEPOINT sp1;
  UPDATE program SET program_name_th = 'พิมพ์ผิด!';          -- พลาด ลืม WHERE
  ROLLBACK TO sp1;                                          -- ยกเลิกเฉพาะส่วนที่พลาด
COMMIT;
SELECT job_title FROM staff;                     -- เปลี่ยนแล้ว
SELECT DISTINCT program_name_th FROM program ORDER BY 1;  -- ชื่อหลักสูตรยังถูกต้อง
```

> 💡 pgAdmin ทำงานแบบ **Auto-commit** โดยค่าเริ่มต้น คือทุกคำสั่ง COMMIT ทันที ถ้าไม่พิมพ์ `BEGIN` จะย้อนกลับไม่ได้

### ฝึกปฏิบัติ 5 (DML)

**5-1** เพิ่มผลการวิ่งของวิภา (67901) ระยะ 15 กม. 1 ชั่วโมง ส่งเมื่อ 2026-04-05 07:00 จะเกิดอะไร เพราะอะไร

```sql
-- ❌ คาดว่า ERROR (แนวตอบ 5-1): วิภายังไม่ได้สมัคร จึงติด Foreign Key ไปยัง registration
INSERT INTO run_result (student_id, activity_id, submitted_at, distance_km, duration)
VALUES ('67901', 'VR2026', '2026-04-05 07:00', 15, '01:00');
```

**5-2** ให้วิภาสมัครก่อน (น้ำหนัก 55 ส่วนสูง 158) แล้วเพิ่มผลการวิ่งในข้อ 5-1 อีกครั้ง

```sql
-- แนวตอบ 5-2
INSERT INTO registration (student_id, activity_id, weight_kg, height_cm) VALUES ('67901', 'VR2026', 55, 158);
INSERT INTO run_result (student_id, activity_id, submitted_at, distance_km, duration)
VALUES ('67901', 'VR2026', '2026-04-05 07:00', 15, '01:00');
```

**5-3** แสดงจำนวนนักศึกษาในแต่ละหลักสูตร (ชื่อหลักสูตรภาษาไทย) เรียงจากมากไปน้อย

```sql
-- แนวตอบ 5-3
SELECT p.program_name_th, COUNT(s.student_id) AS จำนวน
FROM program p
LEFT JOIN student s ON s.program_id = p.program_id
GROUP BY p.program_name_th
ORDER BY จำนวน DESC, p.program_name_th;
```

**5-4** แสดงรหัสและชื่อนักศึกษาที่มีผลการวิ่ง "รอตรวจสอบ" อย่างน้อย 1 รายการ

```sql
-- แนวตอบ 5-4
SELECT DISTINCT s.student_id, s.first_name
FROM student s
JOIN run_result rr ON rr.student_id = s.student_id
WHERE rr.status = 'รอตรวจสอบ';
```

```text
 student_id | first_name
------------+------------
 67901      | วิภา
```

---

## ส่วนที่ 6: DCL — กำหนดสิทธิ์ผู้ใช้

### 6.1 ทำไมต้องกำหนดสิทธิ์

ถ้าทุกคนใช้ผู้ใช้ `postgres` (ผู้ดูแลสูงสุด) ร่วมกัน ใครก็ลบตารางทั้งหมดได้ และเห็นน้ำหนักของนักศึกษาทุกคน หลักที่ใช้คือ **Least Privilege (สิทธิ์น้อยที่สุดที่ยังทำงานได้)**

| ผู้ใช้ในระบบ | ควรทำได้ | ไม่ควรทำได้ |
|---|---|---|
| ผู้บริหาร | ดูสรุปผล | เห็นน้ำหนัก ส่วนสูง เบอร์โทร |
| เจ้าหน้าที่ | ดูทุกตาราง, อนุมัติผล | แก้ระยะทางย้อนหลังหรือลบข้อมูล |
| นักศึกษา | ดูข้อมูลกิจกรรม, ส่งผลของตัวเอง | อนุมัติผลตัวเอง, ส่งแทนเพื่อน |

### 6.2 Role: ผู้ใช้และกลุ่มผู้ใช้

PostgreSQL เรียกทั้งผู้ใช้และกลุ่มว่า **role** ต่างกันที่ล็อกอินได้หรือไม่

```sql
-- ล้าง role เก่า (ให้รันส่วนนี้ซ้ำได้) — ต้องใช้ผู้ใช้ postgres
DO $$
DECLARE r TEXT;
BEGIN
  FOREACH r IN ARRAY ARRAY['learn_staff1','learn_dean','learn_staff','learn_report'] LOOP
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('DROP OWNED BY %I', r);
      EXECUTE format('DROP ROLE %I', r);
    END IF;
  END LOOP;
END $$;

CREATE ROLE learn_staff  NOLOGIN;   -- กลุ่มเจ้าหน้าที่ (ล็อกอินไม่ได้ ใช้รวมสิทธิ์)
CREATE ROLE learn_report NOLOGIN;   -- กลุ่มผู้บริหาร

CREATE ROLE learn_staff1 LOGIN PASSWORD 'Lab#2026' IN ROLE learn_staff;    -- ผู้ใช้จริง
CREATE ROLE learn_dean   LOGIN PASSWORD 'Lab#2026' IN ROLE learn_report;
```

> 💡 **ให้สิทธิ์กับกลุ่ม ไม่ใช่กับคน** ถ้ามีเจ้าหน้าที่ใหม่ แค่สร้างผู้ใช้แล้ว `IN ROLE learn_staff` ก็ได้สิทธิ์ครบทันที เจ้าหน้าที่ลาออก ก็ลบผู้ใช้คนเดียว

### 6.3 GRANT และ REVOKE

```text
GRANT  สิทธิ์ ON วัตถุ TO role;
REVOKE สิทธิ์ ON วัตถุ FROM role;
```

สิทธิ์ที่ใช้บ่อย: `SELECT`, `INSERT`, `UPDATE`, `DELETE` บนตาราง และ `USAGE` บนสคีมา (สิทธิ์ "เดินเข้าห้อง" ต้องมีก่อนสิทธิ์อื่น)

```sql
GRANT USAGE ON SCHEMA cp_learn TO learn_staff, learn_report;

-- เจ้าหน้าที่: อ่านทุกตาราง แต่แก้ได้เฉพาะ 2 คอลัมน์ของการตรวจ (สิทธิ์ระดับคอลัมน์)
GRANT SELECT ON ALL TABLES IN SCHEMA cp_learn TO learn_staff;
GRANT UPDATE (status, checked_by) ON run_result TO learn_staff;

-- ผู้บริหาร: เห็นเฉพาะ VIEW ระยะทางรวม ไม่เห็นตารางจริง
GRANT SELECT ON v_total_distance TO learn_report;
```

### 6.4 ทดสอบสิทธิ์ด้วย SET ROLE

`SET ROLE` คือการ "สวมบทบาท" เป็นผู้ใช้อื่นชั่วคราว เพื่อทดสอบว่าสิทธิ์ถูกต้องหรือไม่ แล้วใช้ `RESET ROLE` เพื่อกลับเป็นตัวเอง

```sql
SET ROLE learn_staff1;
UPDATE run_result SET status = 'อนุมัติ', checked_by = 'ST01'
 WHERE student_id = '67901';                         -- ✅ สำเร็จ
RESET ROLE;
```

```sql
-- ❌ คาดว่า ERROR: permission denied (เจ้าหน้าที่แก้ระยะทางไม่ได้)
SET ROLE learn_staff1;
UPDATE run_result SET distance_km = 999 WHERE student_id = '66002';
```

```sql
RESET ROLE;   -- หลังเกิด ERROR ต้องกลับเป็นตัวเองเสมอ
SET ROLE learn_dean;
SELECT * FROM v_total_distance ORDER BY student_id;  -- ✅ เห็นผ่าน VIEW
```

```sql
-- ❌ คาดว่า ERROR: permission denied (ผู้บริหารไม่เห็นตารางจริงที่มีน้ำหนัก)
SELECT weight_kg FROM registration;
```

```sql
RESET ROLE;
-- ถอนสิทธิ์ แล้วทดสอบใหม่
REVOKE UPDATE (status, checked_by) ON run_result FROM learn_staff;
```

```sql
-- ❌ คาดว่า ERROR: permission denied (หลัง REVOKE)
SET ROLE learn_staff1;
UPDATE run_result SET status = 'อนุมัติ' WHERE student_id = '66002';
```

```sql
RESET ROLE;
-- ดูสิทธิ์ทั้งหมดที่ให้ไว้
SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'cp_learn' AND grantee LIKE 'learn_%'
ORDER BY grantee, table_name, privilege_type;
```

### 6.5 VIEW คือกำแพงกั้นข้อมูลส่วนตัว

ผู้บริหารไม่มีสิทธิ์ตาราง `registration` แต่ดู `v_total_distance` ได้ เพราะ VIEW ทำงานด้วยสิทธิ์ของ **เจ้าของ VIEW** วิธีนี้ทำให้เปิดให้เห็น "เฉพาะคอลัมน์ที่จำเป็น" ได้ โดยไม่เปิดตารางที่มีข้อมูลสุขภาพ ซึ่งสอดคล้องกับหลักการใช้ข้อมูลส่วนบุคคลเท่าที่จำเป็นตาม PDPA

### 6.6 รู้จัก Row-Level Security (ระดับท้าทาย)

GRANT ควบคุมได้ระดับตารางและคอลัมน์ แต่ถ้าต้องการ "นักศึกษาเห็นเฉพาะแถวของตัวเอง" ต้องใช้ **Row-Level Security (RLS)** ซึ่งกำหนดนโยบายเป็นเงื่อนไขต่อแถว ตัวอย่างเต็มอยู่ในใบงาน ข้อ C6

```text
ALTER TABLE run_result ENABLE ROW LEVEL SECURITY;
CREATE POLICY p_own ON run_result FOR ALL TO นักศึกษา
  USING ('s' || student_id = current_user);
```

### ฝึกปฏิบัติ 6 (DCL)

**6-1** ให้กลุ่ม `learn_staff` เพิ่มข้อมูลในตาราง `staff` ได้ แต่ห้ามลบ

```sql
-- แนวตอบ 6-1
GRANT INSERT ON staff TO learn_staff;
```

**6-2** คำสั่ง `GRANT ALL ON ALL TABLES IN SCHEMA cp_learn TO learn_report;` ผิดหลักอะไร

> แนวตอบ: ผิดหลัก Least Privilege ผู้บริหารจะลบหรือแก้ข้อมูลได้ทุกตาราง และเห็นข้อมูลสุขภาพ ควรให้เฉพาะ `SELECT` บน VIEW ที่จำเป็น

**6-3** คืนสิทธิ์ UPDATE ที่ถอนไปในข้อ 6.4

```sql
-- แนวตอบ 6-3
GRANT UPDATE (status, checked_by) ON run_result TO learn_staff;
```

---

## ส่วนที่ 7: อ่านข้อความ ERROR ให้เป็น

ผู้เริ่มต้นมักกลัว ERROR แต่ข้อความ ERROR ของ PostgreSQL บอกสาเหตุไว้ชัดเจนเกือบทุกครั้ง ให้อ่าน 3 จุด: **ข้อความหลัก**, **ชื่อข้อจำกัดหรือตาราง** และ **บรรทัดที่ผิด (LINE / ^)**

| ข้อความ ERROR | แปลว่า | สาเหตุที่พบบ่อย | วิธีแก้ |
|---|---|---|---|
| `syntax error at or near "..."` | เขียนผิดไวยากรณ์ใกล้คำนั้น | ลืม `,` ระหว่างคอลัมน์, มี `,` เกินที่คอลัมน์สุดท้าย, ลืม `;` | ดูคำที่ระบุและบรรทัดก่อนหน้า |
| `relation "student" does not exist` | หาตารางไม่เจอ | ลืม `SET search_path`, สะกดชื่อผิด, ยังไม่ได้สร้าง | รัน `SET search_path TO cp_learn;` |
| `column "frist_name" does not exist` | หาคอลัมน์ไม่เจอ | สะกดผิด, ใช้ `"` กับข้อความ | ตรวจตัวสะกด ใช้ `'` กับข้อความ |
| `duplicate key value violates unique constraint "program_pkey"` | ค่าซ้ำในคอลัมน์ที่ห้ามซ้ำ | INSERT ซ้ำ, รันคำสั่งเดิมสองรอบ | ตรวจว่ามีข้อมูลอยู่แล้ว |
| `insert or update ... violates foreign key constraint` | ค่าที่ชี้ไปไม่มีในตารางแม่ | ยังไม่ได้เพิ่มแถวในตารางแม่ | เพิ่มข้อมูลตารางแม่ก่อน |
| `update or delete ... violates foreign key constraint ... on table "..."` | ลบแถวแม่ที่ยังมีลูกอ้างถึง | ไม่ได้ตั้ง `ON DELETE CASCADE` | ลบลูกก่อน หรือออกแบบ CASCADE |
| `new row ... violates check constraint "..."` | ค่าไม่ผ่านเงื่อนไข CHECK | ค่าติดลบ, สะกดสถานะผิด | ดูเงื่อนไขในชื่อข้อจำกัด |
| `null value in column "..." violates not-null constraint` | ไม่ได้ใส่ค่าคอลัมน์ที่ห้ามว่าง | ลืมระบุคอลัมน์ใน INSERT | ระบุค่าให้ครบ |
| `column reference "student_id" is ambiguous` | ชื่อคอลัมน์ซ้ำหลายตารางใน JOIN | ไม่ได้ใส่ชื่อย่อตาราง | เขียน `s.student_id` |
| `column "..." must appear in the GROUP BY clause` | SELECT คอลัมน์ที่ไม่ได้จัดกลุ่ม | ลืมใส่ใน GROUP BY | เพิ่มคอลัมน์ใน GROUP BY หรือใช้ฟังก์ชันสรุป |
| `permission denied for table ...` | ไม่มีสิทธิ์ | ยังไม่ได้ GRANT, ลืม RESET ROLE | ตรวจสิทธิ์ หรือ RESET ROLE |
| `current transaction is aborted` | Transaction ก่อนหน้ามี ERROR | ERROR ระหว่าง BEGIN แล้วรันต่อ | พิมพ์ `ROLLBACK;` แล้วเริ่มใหม่ |

ตัวอย่างการอ่าน

```text
ERROR:  insert or update on table "student" violates foreign key constraint "student_program_id_fkey"
DETAIL:  Key (program_id)=(XX) is not present in table "program".
```

อ่านได้ว่า: ตาราง **student** ใส่ไม่ได้ เพราะ **program_id = XX** ไม่มีอยู่ในตาราง **program** → ต้องเพิ่มหลักสูตร XX ก่อน หรือแก้รหัสให้ถูก

---

## ส่วนที่ 8: ใช้ AI ช่วยเรียน SQL อย่างมีวิจารณญาณ

ผู้ช่วย AI เช่น ChatGPT, Claude, Gemini เขียน SQL ได้รวดเร็ว แต่ AI **ไม่เห็นฐานข้อมูลของเรา** มักเดาชื่อตารางและคอลัมน์ และบางครั้งใช้ไวยากรณ์ของ DBMS อื่น (เช่น MySQL) ที่ใช้ใน PostgreSQL ไม่ได้ บทบาทที่เหมาะคือ **ครูพิเศษที่ต้องตรวจคำตอบ** ไม่ใช่คนทำการบ้านแทน

### 8.1 ขั้นตอนที่แนะนำ

| ขั้น | ทำอะไร | ใครทำ |
|---|---|---|
| 1 | เขียน SQL เองก่อน รันแล้วอ่าน ERROR เอง | นักศึกษา (ห้ามเปิด AI) |
| 2 | ถ้าติดเกิน 10 นาที ส่ง **คำสั่ง + ข้อความ ERROR + โครงสร้างตาราง** ให้ AI อธิบายสาเหตุ (ไม่ใช่ขอเฉลย) | AI |
| 3 | แก้เอง แล้วรันจริงใน PostgreSQL | นักศึกษา |
| 4 | บันทึก AI Log: prompt, คำตอบ, สิ่งที่ AI ผิดหรือถูก | นักศึกษา |

### 8.2 ตัวอย่าง prompt ที่ดี

```text
ฉันกำลังเรียน SQL บน PostgreSQL 18 ตาราง student มีคอลัมน์ student_id, first_name, program_id
ฉันรันคำสั่งนี้:  SELECT first_name, COUNT(*) FROM student GROUP BY program_id;
ได้ ERROR: column "student.first_name" must appear in the GROUP BY clause
ช่วยอธิบายสาเหตุเป็นภาษาไทยแบบผู้เริ่มต้น และบอกแนวทางแก้ 2 แบบ โดยยังไม่ต้องเขียนคำตอบเต็ม
```

prompt นี้ดีเพราะระบุ **DBMS และรุ่น**, **โครงสร้างตาราง**, **คำสั่งและ ERROR ที่ได้จริง** และขอ **คำอธิบาย** ไม่ใช่เฉลย

### 8.3 ใช้ AI สร้างข้อมูลทดสอบ

```text
สร้างคำสั่ง INSERT สำหรับตาราง run_result (student_id, activity_id, submitted_at, distance_km, duration)
จำนวน 10 แถว ของนักศึกษา 66001–66003 กิจกรรม VR2026 เดือนเมษายน 2026
ระยะ 5–150 กม. มีบางแถวที่ duration เกิน 2 ชั่วโมง ห้ามซ้ำกันใน (student_id, activity_id, submitted_at)
```

### 8.4 ข้อจำกัดที่ต้องระวัง

- AI อาจใช้ `LIMIT` ผิดที่, ใช้ `AUTO_INCREMENT` ของ MySQL แทน `GENERATED ... AS IDENTITY` ของ PostgreSQL
- AI มักให้สิทธิ์แบบ `GRANT ALL` เพราะ "ง่าย" ซึ่งผิดหลัก Least Privilege
- AI อาจอ้างชื่อตารางที่ไม่มีจริง ต้องรันทดสอบทุกครั้ง

---

## ส่วนที่ 9: จริยธรรม กฎหมาย และความซื่อสัตย์ทางวิชาการ

- **ข้อมูลส่วนบุคคล (PDPA)** น้ำหนัก ส่วนสูง เบอร์โทร และอีเมลของนักศึกษาเป็นข้อมูลส่วนบุคคลตามพระราชบัญญัติคุ้มครองข้อมูลส่วนบุคคล พ.ศ. 2562 (น้ำหนักและส่วนสูงเกี่ยวข้องกับสุขภาพ จึงควรจำกัดการเข้าถึงเข้มกว่าปกติ) ผู้ออกแบบฐานข้อมูลมีหน้าที่ใช้ DCL และ VIEW จำกัดการเข้าถึงเท่าที่จำเป็น
- **ห้ามส่งข้อมูลจริงให้ AI** ใช้ข้อมูลสมมติเท่านั้น และห้ามส่งรหัสผ่านหรือที่อยู่เซิร์ฟเวอร์จริง
- **รหัสผ่านในเอกสารนี้ใช้เฉพาะห้องปฏิบัติการ** ระบบจริงต้องใช้รหัสผ่านที่คาดเดายาก และไม่เขียนรหัสผ่านไว้ในไฟล์ที่แชร์
- **ความเสี่ยงจากการต่อข้อความ SQL** เมื่อนำ SQL ไปใช้ในโปรแกรม (PHP, Python) ห้ามนำข้อความที่ผู้ใช้พิมพ์มาต่อเป็นคำสั่ง SQL ตรง ๆ เพราะผู้ไม่หวังดีอาจแทรกคำสั่งได้ (SQL Injection) ให้ใช้ Parameterized Query ของภาษานั้นเสมอ จะเรียนในวิชาพัฒนาเว็บ
- **Academic Integrity** งานที่ส่งต้องเป็นคำสั่งที่นักศึกษาเขียนและรันเอง การใช้ AI ต้องบันทึกใน AI Log ทุกครั้ง การส่งคำตอบ AI โดยไม่ทดสอบถือเป็นการทุจริตทางวิชาการ

---

## ส่วนที่ 10: กิจกรรมในชั้นเรียน

| กิจกรรม | เวลา | วิธีดำเนินการ |
|---|---|---|
| 1. เปลี่ยน Excel เป็นตาราง | 15 นาที | แจกตาราง Excel ผลการวิ่ง 10 แถวที่ปนกัน ให้คู่ละใบระบุว่าควรแยกเป็นตารางอะไร คอลัมน์ไหนเป็น PK/FK และชนิดข้อมูลแต่ละคอลัมน์ |
| 2. นักสืบ ERROR | 20 นาที | อาจารย์ฉายคำสั่ง SQL ที่ผิด 6 แบบ (ตามตารางส่วนที่ 7) ทีละข้อ ให้กลุ่มเขียนสาเหตุบนกระดาษ A4 ภายใน 2 นาที ทีมที่ถูกมากที่สุดชนะ |
| 3. SELECT ปิงปอง | 20 นาที | คนที่ 1 เขียน SELECT พื้นฐาน คนที่ 2 เพิ่ม WHERE คนที่ 3 เพิ่ม ORDER BY คนที่ 4 เพิ่ม JOIN ส่งต่อเป็นวง แล้วรันจริงดูผล |
| 4. ลืม WHERE แล้วไง | 10 นาที | อาจารย์สาธิต UPDATE ที่ลืม WHERE ภายใน BEGIN แล้วให้ห้องช่วยกู้ด้วย ROLLBACK เพื่อเห็นความสำคัญของ Transaction |
| 5. ใครได้กุญแจห้องไหน | 15 นาที | ให้บทบาทสมมติ (ผู้บริหาร เจ้าหน้าที่ นักศึกษา) กลุ่มเขียนตารางสิทธิ์และ GRANT แล้วกลุ่มอื่นพยายาม "เจาะ" ด้วย SET ROLE |

---

## ส่วนที่ 11: แบบฝึกหัดท้ายบทพร้อมแนวตอบ

**ข้อ 1.** คำสั่ง SQL แบ่งเป็นกี่กลุ่ม แต่ละกลุ่มใช้ทำอะไร ยกตัวอย่างกลุ่มละ 1 คำสั่ง
แนวตอบ: 4 กลุ่ม — DDL สร้าง/แก้โครงสร้าง (`CREATE TABLE`), DML จัดการข้อมูล (`INSERT`), TCL ควบคุมชุดคำสั่ง (`ROLLBACK`), DCL กำหนดสิทธิ์ (`GRANT`)

**ข้อ 2.** Primary Key กับ Foreign Key ต่างกันอย่างไร ยกตัวอย่างจากตาราง `student`
แนวตอบ: PK ระบุแถวไม่ซ้ำและห้ามว่าง (`student_id`) ส่วน FK ชี้ไปยัง PK ของตารางอื่นเพื่อรักษาความถูกต้องของความสัมพันธ์ (`program_id` ชี้ไป `program`)

**ข้อ 3.** ทำไมเบอร์โทรศัพท์ควรเก็บเป็น `VARCHAR` ไม่ใช่ `INT`
แนวตอบ: ไม่ได้นำไปคำนวณ และเลข 0 ข้างหน้าจะหายถ้าเก็บเป็นตัวเลข

**ข้อ 4.** `WHERE` กับ `HAVING` ต่างกันอย่างไร
แนวตอบ: WHERE กรองแถวก่อนจัดกลุ่ม ใช้ฟังก์ชันสรุปไม่ได้ ส่วน HAVING กรองกลุ่มหลังสรุป ใช้กับ `SUM`, `COUNT` ได้

**ข้อ 5.** ผลของ `SELECT * FROM student WHERE phone = NULL;` คืออะไร และควรแก้อย่างไร
แนวตอบ: ได้ 0 แถวเสมอ เพราะการเปรียบเทียบกับ NULL ได้ผลเป็น "ไม่รู้" ต้องเขียน `WHERE phone IS NULL`

**ข้อ 6.** อธิบายความต่างระหว่าง `INNER JOIN` กับ `LEFT JOIN` โดยใช้ตัวอย่างนักศึกษาที่ไม่เคยส่งผลการวิ่ง
แนวตอบ: INNER JOIN จะไม่แสดงนักศึกษาที่ไม่มีผลการวิ่ง ส่วน LEFT JOIN แสดงทุกคน และคอลัมน์จาก `run_result` เป็น NULL (นับได้ 0)

**ข้อ 7.** เขียนคำสั่งเพื่อให้ผู้บริหารเห็นระยะทางรวมของนักศึกษา แต่ไม่เห็นน้ำหนัก และอธิบายเหตุผล
แนวตอบ: `GRANT USAGE ON SCHEMA cp_learn TO learn_report; GRANT SELECT ON v_total_distance TO learn_report;` เพราะ VIEW แสดงเฉพาะคอลัมน์ที่จำเป็นและทำงานด้วยสิทธิ์ของเจ้าของ VIEW

**ข้อ 8.** เจ้าหน้าที่พิมพ์ `UPDATE run_result SET status = 'อนุมัติ';` แล้วกด F5 ใน pgAdmin เกิดอะไรขึ้น และควรป้องกันอย่างไร
แนวตอบ: ทุกแถวถูกอนุมัติ และ pgAdmin ใช้ Auto-commit จึงย้อนไม่ได้ ป้องกันโดยใส่ WHERE ทุกครั้ง ทดสอบด้วย SELECT ก่อน รันภายใน BEGIN…ROLLBACK และไม่ให้สิทธิ์ UPDATE เกินจำเป็น

### แบบฝึกหัดปฏิบัติ

**แบบฝึกหัด A — ใบงาน SQL (DDL · DML · DCL)** ทำตามใบงาน ไฟล์ `01_ddl_student.sql` → `02_dml_student.sql` → `03_dcl_student.sql` บนสคีมา `cp_vrun` (9 ตาราง)

**แบบฝึกหัด B — ต่อยอดระบบ "ทีมวิ่ง"** ผู้จัดต้องการให้นักศึกษารวมทีมได้ ทีมละไม่เกิน 5 คน นักศึกษาอยู่ได้ทีมเดียวต่อกิจกรรม ให้

1. สร้างตาราง `team (team_id, team_name, activity_id)` และเพิ่มคอลัมน์ `team_id` ใน `registration` พร้อม FK
2. เพิ่มข้อมูลทีม 2 ทีม และจัดนักศึกษาลงทีม
3. เขียน SELECT แสดงระยะทางรวมที่อนุมัติของแต่ละทีม เรียงจากมากไปน้อย
4. ให้สิทธิ์ `learn_report` เห็นผลข้อ 3 ผ่าน VIEW เท่านั้น

```sql
-- แนวตอบ แบบฝึกหัด B
CREATE TABLE team (
    team_id     VARCHAR(10) PRIMARY KEY,
    team_name   VARCHAR(80) NOT NULL,
    activity_id VARCHAR(10) NOT NULL REFERENCES activity(activity_id)
);
ALTER TABLE registration ADD COLUMN team_id VARCHAR(10) REFERENCES team(team_id);

INSERT INTO team VALUES ('T1', 'ไอทีไม่หยุดวิ่ง', 'VR2026'), ('T2', 'AI ไม่เคยเหนื่อย', 'VR2026');
UPDATE registration SET team_id = 'T1' WHERE student_id IN ('66001', '66002');
UPDATE registration SET team_id = 'T2' WHERE student_id IN ('66003', '67901');

CREATE VIEW v_team_distance AS
SELECT t.team_name, COALESCE(SUM(rr.distance_km), 0) AS team_km
FROM team t
JOIN registration r ON r.team_id = t.team_id
LEFT JOIN run_result rr
       ON rr.student_id = r.student_id AND rr.activity_id = r.activity_id
      AND rr.status = 'อนุมัติ'
GROUP BY t.team_name;

SELECT * FROM v_team_distance ORDER BY team_km DESC;
GRANT SELECT ON v_team_distance TO learn_report;
```

```text
    team_name     | team_km
------------------+---------
 AI ไม่เคยเหนื่อย  |  275.00
 ไอทีไม่หยุดวิ่ง    |  215.00
```

> ข้อสังเกตสำหรับการอภิปราย: กติกา "ทีมละไม่เกิน 5 คน" เขียนเป็น CHECK ธรรมดาไม่ได้ เพราะต้องนับข้ามหลายแถว ต้องใช้ Trigger หรือตรวจในโปรแกรม

---

## ส่วนที่ 12: เกณฑ์การประเมิน เอกสารอ้างอิง และหมายเหตุสำหรับอาจารย์

### 12.1 เกณฑ์การประเมิน (Rubric)

| เกณฑ์ | ดีมาก (4) | ดี (3) | พอใช้ (2) | ปรับปรุง (1) |
|---|---|---|---|---|
| 1. DDL: โครงสร้างและข้อจำกัด | ตารางครบ ชนิดข้อมูลเหมาะสม PK/FK/CHECK/DEFAULT ถูกทั้งหมด | ขาดข้อจำกัด 1–2 จุด | สร้างตารางได้ แต่ขาด FK หรือชนิดข้อมูลไม่เหมาะ | สร้างตารางไม่สำเร็จ |
| 2. DML: จัดการข้อมูล | INSERT/UPDATE/DELETE ถูก ใช้ WHERE รัดกุม ใช้ Transaction | ถูกเกือบทั้งหมด ไม่ใช้ Transaction | มีคำสั่งที่กระทบแถวเกินตั้งใจ | รันไม่ผ่าน |
| 3. SELECT: ค้นหาและสรุป | JOIN, GROUP BY, HAVING, Subquery ถูกและผลตรง | ผลถูก 1 ข้อผิด | ใช้ได้เฉพาะ SELECT ตารางเดียว | ผลผิดเกือบทั้งหมด |
| 4. DCL: สิทธิ์ | GRANT ตาม Least Privilege ระดับคอลัมน์ ทดสอบด้วย SET ROLE ครบ | สิทธิ์ถูก แต่ทดสอบไม่ครบ | ให้สิทธิ์เกิน (เช่น GRANT ALL) | ไม่ได้กำหนดสิทธิ์ |
| 5. การใช้ AI อย่างมีวิจารณญาณ | ใช้ AI อธิบาย ERROR แล้วแก้เอง พบจุดที่ AI ผิดพร้อมหลักฐาน | ใช้ AI แล้วทดสอบ แต่ไม่พบจุดผิด | ใช้คำตอบ AI โดยทดสอบบางส่วน | คัดลอกคำตอบ AI โดยไม่ทดสอบ |
| 6. จริยธรรมและเอกสาร (AI Log) | AI Log ครบ ใช้ข้อมูลสมมติ ลงชื่อรับรอง คอมเมนต์ในไฟล์ชัดเจน | Log ครบ ขาดรายละเอียด | Log ไม่ครบ | ไม่มี AI Log |

**การให้น้ำหนักคะแนนของหัวข้อนี้ (20 คะแนน)** ใบงาน SQL 10 คะแนน · แบบฝึกหัดท้ายบทข้อ 1–8 รวม 4 คะแนน · แบบฝึกหัดปฏิบัติ B 4 คะแนน · สอบย่อยต้นคาบถัดไป 2 คะแนน

### 12.2 เอกสารอ้างอิง

- PostgreSQL Global Development Group. *PostgreSQL Documentation* — Part II: The SQL Language; SQL Commands (CREATE TABLE, SELECT, GRANT, CREATE POLICY). https://www.postgresql.org/docs/
- PostgreSQL Global Development Group. *Versioning Policy* และ *PostgreSQL 19 Release Notes* (2026). https://www.postgresql.org/support/versioning/
- pgAdmin Development Team. *pgAdmin 4 Documentation*. https://www.pgadmin.org/docs/
- Elmasri, R., & Navathe, S. B. (2016). *Fundamentals of Database Systems* (7th ed.). Pearson. (บทที่ 6–7 SQL)
- Coronel, C., & Morris, S. (2019). *Database Systems: Design, Implementation, and Management* (13th ed.). Cengage. (บทที่ 7–8 SQL)
- Chamberlin, D. D., & Boyce, R. F. (1974). SEQUEL: A structured English query language. *Proceedings of the ACM SIGFIDET Workshop*, 249–264.
- พระราชบัญญัติคุ้มครองข้อมูลส่วนบุคคล พ.ศ. 2562
- OWASP Foundation. *SQL Injection Prevention Cheat Sheet*. https://cheatsheetseries.owasp.org/

### 12.3 หมายเหตุสำหรับอาจารย์ผู้สอน

- **ลำดับการใช้เอกสาร** บรรยายส่วนที่ 3–7 ด้วยสคีมา `cp_learn` (6 ตาราง) ก่อน แล้วให้ทำใบงาน SQL บนสคีมา `cp_vrun` (9 ตาราง) เพื่อให้นักศึกษาเห็นคำสั่งซ้ำในบริบทที่ใหญ่ขึ้น
- **รุ่นของ PostgreSQL** ใบงาน SQL เดิมระบุ "PostgreSQL 14 ขึ้นไป" แต่รุ่น 14 หมดระยะสนับสนุนแล้ว ควรแก้เป็น "PostgreSQL 15 ขึ้นไป (แนะนำ 18 หรือ 19)" ตัวอย่างทั้งหมดในเอกสารนี้ทดสอบแล้วบน PostgreSQL 16 ครบทุกบล็อก รวมทั้งบล็อกที่ตั้งใจให้เกิด ERROR
- **ตอนทำส่วนที่ 6** ต้องล็อกอินด้วยผู้ใช้ `postgres` เพราะการสร้าง role ต้องใช้สิทธิ์ผู้ดูแล ถ้าใช้เซิร์ฟเวอร์ร่วมกันทั้งห้อง ให้นักศึกษาเติมรหัสนักศึกษาต่อท้ายชื่อ role เพราะชื่อ role ใช้ร่วมกันทั้งเซิร์ฟเวอร์
- **หลังเกิด ERROR ขณะ SET ROLE อยู่** ใน pgAdmin ให้รัน `RESET ROLE;` ทุกครั้ง มิฉะนั้นคำสั่งถัดไปจะทำงานด้วยสิทธิ์ที่จำกัดและเกิด ERROR ต่อเนื่อง จุดนี้เป็นปัญหาที่นักศึกษาถามบ่อยที่สุด
- **ข้อ 6.4 REVOKE** ทำให้ `learn_staff` ไม่มีสิทธิ์ UPDATE จนกว่าจะทำฝึกปฏิบัติ 6-3 ถ้านักศึกษาข้ามข้อ 6-3 ตัวอย่างอื่นที่ใช้สิทธิ์นี้จะ ERROR
