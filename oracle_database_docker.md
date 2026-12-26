# คู่มือการติดตั้งและใช้งาน Oracle Database (DBMS) บน Docker

เอกสารประกอบการสอนฉบับนี้ครอบคลุมการติดตั้ง **Oracle Database Free** บน Docker ทั้งแบบใช้คำสั่ง `docker run` และแบบใช้ `docker-compose.yml` พร้อมวิธีเชื่อมต่อด้วย **Oracle SQL Developer** และการแก้ไขปัญหาเบื้องต้น

---

## 1. สิ่งที่ต้องเตรียม (Prerequisites)

ก่อนเริ่มติดตั้ง ควรตรวจสอบความพร้อมของเครื่องดังนี้:
* ติดตั้ง **Docker Desktop** (สำหรับ Windows/macOS) หรือ **Docker Engine** (สำหรับ Linux) และเปิดโปรแกรมให้ทำงานอยู่
* พื้นที่ว่างในดิสก์อย่างน้อย **10 GB**
* หน่วยความจำ (RAM) อย่างน้อย **2–4 GB**
* โปรแกรม **Oracle SQL Developer** (สำหรับใช้เชื่อมต่อและจัดการฐานข้อมูล)

---

## 2. วิธีที่ 1: ติดตั้งด้วยคำสั่ง `docker run`

### ขั้นตอนที่ 1: ดาวน์โหลด Docker Image
เปิด Terminal หรือ Command Prompt แล้วรันคำสั่งเพื่อดึงอิมเมจทางการจาก Oracle Container Registry:

```bash
docker pull container-registry.oracle.com/database/free:latest
```

* **การตรวจสอบ:** พิมพ์คำสั่ง `docker images` จะต้องพบชื่อ `container-registry.oracle.com/database/free` แสดงอยู่ในรายการ

### ขั้นตอนที่ 2: สร้างและรัน Container
รันคำสั่งด้านล่างเพื่อสร้าง Container ชื่อ `oracle-db` (เปลี่ยน `YourStrongPass123` เป็นรหัสผ่านที่ต้องการ):

```bash
docker run -d \
  --name oracle-db \
  -p 1521:1521 \
  -e ORACLE_PWD=YourStrongPass123 \
  -v oracle-data:/opt/oracle/oradata \
  container-registry.oracle.com/database/free:latest
```

> **หมายเหตุสำหรับ Windows Command Prompt:** ให้พิมพ์คำสั่งต่อกันเป็นบรรทัดเดียวโดยไม่ต้องใส่เครื่องหมาย `\`

**คำอธิบายพารามิเตอร์:**
* `-d` : รัน Container ในเบื้องหลัง (Detached mode)
* `--name oracle-db` : ตั้งชื่อ Container เพื่อให้ง่ายต่อการเรียกใช้
* `-p 1521:1521` : เปิดพอร์ต `1521` เพื่อให้โปรแกรมภายนอก (เช่น SQL Developer) เชื่อมต่อเข้ามาได้
* `-e ORACLE_PWD=...` : กำหนดรหัสผ่านเริ่มต้นสำหรับผู้ใช้ `SYS`, `SYSTEM` และ `PDBADMIN`
* `-v oracle-data:/opt/oracle/oradata` : สร้าง Docker Volume เพื่อเก็บข้อมูลฐานข้อมูลถาวร ข้อมูลจะไม่สูญหายเมื่อลบหรือรีสตาร์ท Container

---

## 3. วิธีที่ 2: ติดตั้งด้วย Docker Compose (แนะนำ)

วิธีนี้เหมาะสำหรับใช้ในการเรียนการสอนหรือทำงานเป็นทีม เพราะจัดการการตั้งค่าทั้งหมดไว้ในไฟล์เดียว

### ขั้นตอนที่ 1: สร้างไฟล์ `docker-compose.yml`
สร้างโฟลเดอร์สำหรับโปรเจกต์ จากนั้นสร้างไฟล์ชื่อ `docker-compose.yml` แล้ววางโค้ดด้านล่างลงไป:

```yaml
services:
  oracle-db:
    image: container-registry.oracle.com/database/free:latest
    container_name: oracle-db
    restart: unless-stopped
    ports:
      - "1521:1521"
    environment:
      - ORACLE_PWD=YourStrongPass123
      - ORACLE_CHARACTERSET=AL32UTF8
    volumes:
      - oracle-data:/opt/oracle/oradata
    healthcheck:
      test: ["CMD-SHELL", "echo 'SELECT 1 FROM DUAL;' | sqlplus -s system/YourStrongPass123@//localhost:1521/FREE | grep -q 1 || exit 1"]
      interval: 30s
      timeout: 10s
      retries: 10
      start_period: 60s

volumes:
  oracle-data:
```

> **ข้อควรระวัง:** หากต้องการเปลี่ยนรหัสผ่าน `YourStrongPass123` ให้เปลี่ยนให้ตรงกันทั้ง **2 จุด** คือที่ `ORACLE_PWD` และในคำสั่ง `healthcheck`

### ขั้นตอนที่ 2: สั่งเริ่มการทำงาน
เปิด Terminal ในโฟลเดอร์ที่มีไฟล์ `docker-compose.yml` แล้วรันคำสั่ง:

```bash
docker compose up -d
```

---

## 4. การตรวจสอบสถานะฐานข้อมูล

การเปิดใช้งานครั้งแรกจะใช้เวลาสร้างฐานข้อมูลประมาณ **1–3 นาที** สามารถติดตามสถานะได้ด้วยคำสั่ง:

* **กรณีใช้ `docker run`:**
  ```bash
  docker logs -f oracle-db
  ```
* **กรณีใช้ Docker Compose:**
  ```bash
  docker compose logs -f oracle-db
  ```

รอจนกว่าจะเห็นข้อความ **`DATABASE IS READY TO USE!`** จากนั้นกด `Ctrl + C` เพื่อออกจากหน้าดู Log (ฐานข้อมูลจะยังคงทำงานอยู่เบื้องหลัง)

> สามารถเช็กสถานะ `healthcheck` ได้ด้วยคำสั่ง `docker compose ps` เมื่อพร้อมใช้งานจะแสดงสถานะเป็น `healthy`

---

## 5. การเชื่อมต่อด้วย Oracle SQL Developer

1. เปิดโปรแกรม **Oracle SQL Developer**
2. คลิกปุ่มเครื่องหมาย **`+` (New Connection)**
3. กรอกรายละเอียดการเชื่อมต่อดังนี้:

| หัวข้อ | ค่าที่ต้องกรอก | หมายเหตุ |
| :--- | :--- | :--- |
| **Name** | `Oracle-Docker` | ตั้งชื่อตามต้องการ |
| **Username** | `SYSTEM` | หรือ `PDBADMIN` (หากใช้ระดับ Pluggable DB) |
| **Password** | `YourStrongPass123` | รหัสผ่านที่ตั้งไว้ใน `ORACLE_PWD` |
| **Hostname** | `localhost` | |
| **Port** | `1521` | |
| **Service name** | `FREE` | เลือกหัวข้อ Service name (`FREEPDB1` สำหรับ `PDBADMIN`) |

4. กดปุ่ม **Test** ด้านล่างซ้าย จะต้องขึ้นข้อความ **`Status: Success`**
5. กดปุ่ม **Connect** เพื่อเริ่มใช้งาน

---

## 6. คำสั่งจัดการ Container ที่ใช้บ่อย

| ความต้องการ | คำสั่ง `docker` | คำสั่ง `docker compose` |
| :--- | :--- | :--- |
| **หยุดการทำงานชั่วคราว** | `docker stop oracle-db` | `docker compose stop` |
| **เปิดใช้งานอีกครั้ง** | `docker start oracle-db` | `docker compose start` |
| **หยุดและลบ Container (ข้อมูลไม่หาย)** | `docker rm -f oracle-db` | `docker compose down` |
| **ลบทุกอย่างรวมถึงข้อมูล (Volume)** | `docker rm -f oracle-db && docker volume rm oracle-data` | `docker compose down -v` |
| **เข้าใช้ SQL\*Plus ผ่าน Terminal** | `docker exec -it oracle-db sqlplus system/YourStrongPass123@//localhost:1521/FREE` | `docker compose exec oracle-db sqlplus system/YourStrongPass123@//localhost:1521/FREE` |

---

## 7. เกร็ดความรู้และปัญหาที่พบบ่อย (Troubleshooting)

### Error: `java.lang.IllegalArgumentException: can't parse argument number: :SCHEMA` ใน SQL Developer
* **สาเหตุ:** เป็น Bug ภายในของ Oracle SQL Developer เวลาเชื่อมต่อกับฐานข้อมูลที่ **ไม่ใช่ Oracle** (Non-Oracle DB เช่น MySQL, PostgreSQL, SQL Server) ผ่าน Third-Party JDBC Driver แล้วกดดูข้อมูลในแท็บ Data
* **แนวทางแก้ไข:**
  1. รันคำสั่ง `SELECT * FROM ...` ในหน้า **SQL Worksheet** แทนการคลิกดูผ่าน GUI
  2. อัปเดต Oracle SQL Developer เป็นเวอร์ชันล่าสุด หรือลองสลับเวอร์ชันของไฟล์ JDBC Driver (`.jar`) ในเมนู `Tools > Preferences > Database > Third Party JDBC Drivers`
  3. หากต้องจัดการฐานข้อมูลอื่นที่ไม่ใช่ Oracle เป็นหลัก แนะนำให้ใช้เครื่องมือเฉพาะทาง เช่น **DBeaver**, **MySQL Workbench** หรือ **pgAdmin**