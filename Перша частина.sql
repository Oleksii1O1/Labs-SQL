-- =====================================================================
-- БД 1. «Фірма прийому вторсировини»
-- =====================================================================
DROP DATABASE IF EXISTS recycling;
CREATE DATABASE recycling CHARACTER SET utf8mb4;
USE recycling;

CREATE TABLE Income (
    code    INT PRIMARY KEY,
    point   TINYINT NOT NULL,
    `date`  DATETIME NOT NULL,
    inc     DECIMAL(12,2) NOT NULL
);

CREATE TABLE Outcome (
    code    INT PRIMARY KEY,
    point   TINYINT NOT NULL,
    `date`  DATETIME NOT NULL,
    `out`   DECIMAL(12,2) NOT NULL
);

CREATE TABLE Income_o (
    point   TINYINT NOT NULL,
    `date`  DATETIME NOT NULL,
    inc     DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (point, `date`)
);

CREATE TABLE Outcome_o (
    point   TINYINT NOT NULL,
    `date`  DATETIME NOT NULL,
    `out`   DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (point, `date`)
);

INSERT INTO Income VALUES
(1,1,'2001-03-22',15000),(2,1,'2001-03-23',15000),(3,1,'2001-03-24',3600),
(4,2,'2001-03-22',10000),(5,2,'2001-03-24',1500),(6,1,'2001-04-13',5000),
(7,1,'2001-05-11',4500),(8,1,'2001-03-22',15000),(9,2,'2001-03-24',1500),
(10,1,'2001-04-13',5000),(11,1,'2001-03-24',3400),(12,3,'2001-09-13',1350),
(13,3,'2001-09-13',1750);

INSERT INTO Outcome VALUES
(1,1,'2001-03-14',15348),(2,1,'2001-03-24',3663),(3,1,'2001-03-26',1221),
(4,1,'2001-03-28',2075),(5,1,'2001-03-29',2004),(6,1,'2001-04-11',3195.04),
(7,1,'2001-04-13',4490),(8,1,'2001-04-27',3110),(9,1,'2001-05-11',2530),
(10,2,'2001-03-22',1440),(11,2,'2001-03-29',7848),(12,2,'2001-04-02',2040),
(13,1,'2001-03-24',3500),(14,2,'2001-03-22',1440),(15,1,'2001-03-29',2006),
(16,3,'2001-09-13',1200),(17,3,'2001-09-13',1500),(18,3,'2001-09-14',1150);

INSERT INTO Income_o VALUES
(1,'2001-03-22',15000),(1,'2001-03-23',15000),(1,'2001-03-24',3400),
(1,'2001-04-13',5000),(1,'2001-05-11',4500),(2,'2001-03-22',10000),
(2,'2001-03-24',1500),(3,'2001-09-13',11500),(3,'2001-10-02',18000);

INSERT INTO Outcome_o VALUES
(1,'2001-03-14',15348),(1,'2001-03-24',3663),(1,'2001-03-26',1221),
(1,'2001-03-28',2075),(1,'2001-03-29',2004),(1,'2001-04-11',3195.04),
(1,'2001-04-13',4490),(1,'2001-04-27',3110),(1,'2001-05-11',2530),
(2,'2001-03-22',1440),(2,'2001-03-29',7848),(2,'2001-04-02',2040),
(3,'2001-09-13',1500),(3,'2001-09-14',2300),(3,'2002-09-16',2150);

-- =====================================================================
-- БД 2. «Кораблі»
-- =====================================================================
DROP DATABASE IF EXISTS ships_db;
CREATE DATABASE ships_db CHARACTER SET utf8mb4;
USE ships_db;

CREATE TABLE Classes (
    class        VARCHAR(50) PRIMARY KEY,
    type         VARCHAR(2)  NOT NULL,
    country      VARCHAR(20) NOT NULL,
    numGuns      TINYINT,
    bore         FLOAT,
    displacement INT
);

CREATE TABLE Ships (
    name     VARCHAR(50) PRIMARY KEY,
    class    VARCHAR(50) NOT NULL,
    launched SMALLINT,
    FOREIGN KEY (class) REFERENCES Classes(class)
);

CREATE TABLE Battles (
    name   VARCHAR(20) PRIMARY KEY,
    `date` DATETIME NOT NULL
);

-- У Outcomes можуть бути кораблі, яких немає в Ships, тому FK на ship немає
CREATE TABLE Outcomes (
    ship   VARCHAR(50) NOT NULL,
    battle VARCHAR(20) NOT NULL,
    result VARCHAR(10) NOT NULL,
    PRIMARY KEY (ship, battle),
    FOREIGN KEY (battle) REFERENCES Battles(name)
);

INSERT INTO Classes VALUES
('Bismarck','bb','Germany',8,15,42000),
('Iowa','bb','USA',9,16,46000),
('Kongo','bc','Japan',8,14,32000),
('North Carolina','bb','USA',12,16,37000),
('Renown','bc','Gt.Britain',6,15,32000),
('Revenge','bb','Gt.Britain',8,15,29000),
('Tennessee','bb','USA',12,14,32000),
('Yamato','bb','Japan',9,18,65000);

INSERT INTO Ships VALUES
('California','Tennessee',1921),('Haruna','Kongo',1916),('Hiei','Kongo',1914),
('Iowa','Iowa',1943),('Kirishima','Kongo',1915),('Kongo','Kongo',1913),
('Missouri','Iowa',1944),('Musashi','Yamato',1942),('New Jersey','Iowa',1943),
('North Carolina','North Carolina',1941),('Ramillies','Revenge',1917),
('Renown','Renown',1916),('Repulse','Renown',1916),('Resolution','Renown',1916),
('Revenge','Revenge',1916),('Royal Oak','Revenge',1916),
('Royal Sovereign','Revenge',1916),('South Dakota','North Carolina',1941),
('Tennessee','Tennessee',1920),('Washington','North Carolina',1941),
('Wisconsin','Iowa',1944),('Yamato','Yamato',1941);

INSERT INTO Battles VALUES
('#Cuba62a','1962-10-20'),('#Cuba62b','1962-10-25'),
('Guadalcanal','1942-11-15'),('North Atlantic','1941-05-25'),
('North Cape','1943-12-26'),('Surigao Strait','1944-10-25');

INSERT INTO Outcomes VALUES
('Bismarck','North Atlantic','sunk'),('California','Guadalcanal','damaged'),
('California','Surigao Strait','OK'),('Duke of York','North Cape','OK'),
('Fuso','Surigao Strait','sunk'),('Hood','North Atlantic','sunk'),
('King George V','North Atlantic','OK'),('Kirishima','Guadalcanal','sunk'),
('Prince of Wales','North Atlantic','damaged'),('Rodney','North Atlantic','OK'),
('Schamhorst','North Cape','sunk'),('South Dakota','Guadalcanal','damaged'),
('Tennessee','Surigao Strait','OK'),('Washington','Guadalcanal','OK'),
('West Virginia','Surigao Strait','OK'),('Yamashiro','Surigao Strait','sunk');

-- =====================================================================
-- БД 3. «Комп'ютерна фірма»
-- =====================================================================
DROP DATABASE IF EXISTS comp_firm;
CREATE DATABASE comp_firm CHARACTER SET utf8mb4;
USE comp_firm;

CREATE TABLE Product (
    maker VARCHAR(10) NOT NULL,
    model VARCHAR(50) PRIMARY KEY,
    type  VARCHAR(50) NOT NULL
);

CREATE TABLE PC (
    code  INT PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    speed SMALLINT NOT NULL,
    ram   SMALLINT NOT NULL,
    hd    FLOAT NOT NULL,
    cd    VARCHAR(10) NOT NULL,
    price DECIMAL(10,2),
    FOREIGN KEY (model) REFERENCES Product(model)
);

CREATE TABLE Laptop (
    code   INT PRIMARY KEY,
    model  VARCHAR(50) NOT NULL,
    speed  SMALLINT NOT NULL,
    ram    SMALLINT NOT NULL,
    hd     FLOAT NOT NULL,
    price  DECIMAL(10,2),
    screen TINYINT NOT NULL,
    FOREIGN KEY (model) REFERENCES Product(model)
);

CREATE TABLE Printer (
    code  INT PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    color CHAR(1) NOT NULL,
    type  VARCHAR(10) NOT NULL,
    price DECIMAL(10,2),
    FOREIGN KEY (model) REFERENCES Product(model)
);

INSERT INTO Product VALUES
('B','1121','PC'),('A','1232','PC'),('A','1233','PC'),('E','1260','PC'),
('A','1276','Printer'),('D','1288','Printer'),('A','1298','Laptop'),
('C','1321','Laptop'),('A','1401','Printer'),('A','1408','Printer'),
('D','1433','Printer'),('E','1434','Printer'),('B','1750','Laptop'),
('A','1752','Laptop'),('E','2111','PC'),('E','2112','PC');

INSERT INTO PC VALUES
(1,'1232',500,64,5,'12x',600),(2,'1121',750,128,14,'40x',850),
(3,'1233',500,64,5,'12x',600),(4,'1121',600,128,14,'40x',850),
(5,'1121',600,128,8,'40x',850),(6,'1233',750,128,20,'50x',950),
(7,'1232',500,32,10,'12x',400),(8,'1232',450,64,8,'24x',350),
(9,'1232',450,32,10,'24x',350),(10,'1260',500,32,10,'12x',350),
(11,'1233',900,128,40,'40x',980);

INSERT INTO Laptop VALUES
(1,'1298',350,32,4,700,11),(2,'1321',500,64,8,970,12),
(3,'1750',750,128,12,1200,14),(4,'1298',600,64,10,1050,15),
(5,'1752',750,128,10,1150,14),(6,'1298',450,64,10,950,12);

INSERT INTO Printer VALUES
(1,'1276','n','Laser',400),(2,'1433','y','Jet',270),(3,'1434','y','Jet',290),
(4,'1401','n','Matrix',150),(5,'1408','n','Matrix',270),(6,'1288','n','Laser',400);

-- =====================================================================
-- БД 4. «Замовлення аніматорів» (варіант 79, власна схема)
-- =====================================================================
DROP DATABASE IF EXISTS animators_db;
CREATE DATABASE animators_db CHARACTER SET utf8mb4;
USE animators_db;

CREATE TABLE agency (
    agency_id INT AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    phone     VARCHAR(20)
);

CREATE TABLE animator (
    animator_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    phone       VARCHAR(20)
);

-- аніматор <-> агенція (M:N): аніматор може працювати з різними агенціями
CREATE TABLE animator_agency (
    animator_id INT NOT NULL,
    agency_id   INT NOT NULL,
    PRIMARY KEY (animator_id, agency_id),
    FOREIGN KEY (animator_id) REFERENCES animator(animator_id),
    FOREIGN KEY (agency_id)   REFERENCES agency(agency_id)
);

CREATE TABLE event_type (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    name    VARCHAR(50) NOT NULL
);

CREATE TABLE orders (
    order_id   INT AUTO_INCREMENT PRIMARY KEY,
    agency_id  INT NOT NULL,
    type_id    INT NOT NULL,
    event_date DATE NOT NULL,
    duration_h DECIMAL(4,1) NOT NULL,
    address    VARCHAR(200) NOT NULL,
    price      DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (agency_id) REFERENCES agency(agency_id),
    FOREIGN KEY (type_id)   REFERENCES event_type(type_id)
);

-- на свято може бути багато аніматорів (M:N)
CREATE TABLE order_animator (
    order_id    INT NOT NULL,
    animator_id INT NOT NULL,
    fee         DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, animator_id),
    FOREIGN KEY (order_id)    REFERENCES orders(order_id),
    FOREIGN KEY (animator_id) REFERENCES animator(animator_id)
);

INSERT INTO agency (name, phone) VALUES
('Веселка','0671111111'),('Свято+','0672222222'),('Чудо-Party','0673333333');

INSERT INTO animator (full_name, phone) VALUES
('Іваненко Олена','0501000001'),('Петренко Максим','0501000002'),
('Коваль Софія','0501000003'),('Шевчук Андрій','0501000004'),
('Бондар Марина','0501000005'),('Мельник Денис','0501000006'),
('Ткачук Ірина','0501000007');

INSERT INTO animator_agency VALUES
(1,1),(1,2),(2,1),(3,2),(4,3),(5,1),(5,3),(6,2),(7,3),(7,1);

INSERT INTO event_type (name) VALUES
('Дитяче свято'),('Весілля'),('День народження'),('Перший дзвоник');

-- Дати розраховані на запуск у жовтні 2026 (запити «за останній рік/місяць» використовують CURDATE())
INSERT INTO orders (agency_id, type_id, event_date, duration_h, address, price) VALUES
(1,1,'2025-02-10',2.0,'Львів, вул. Зелена 10',1500.00),
(1,1,'2025-06-01',3.0,'Львів, вул. Личаківська 5',2200.00),
(2,2,'2025-08-15',5.0,'Львів, пр. Свободи 3',6000.00),
(2,2,'2026-02-20',4.0,'Львів, вул. Стрийська 20',5000.00),
(3,2,'2026-05-30',6.0,'Винники, вул. Лісова 7',7000.00),
(3,3,'2026-09-12',2.5,'Львів, вул. Франка 14',1800.00),
(1,2,'2026-07-04',5.0,'Львів, вул. Коперника 9',6500.00),
(2,2,'2026-08-22',4.5,'Брюховичі, вул. Озерна 1',5500.00),
(1,3,'2026-10-05',3.0,'Львів, вул. Сихівська 30',2500.00),
(3,4,'2026-09-01',2.0,'Львів, вул. Шкільна 2',1200.00),
(1,2,'2026-10-10',5.0,'Львів, вул. Наукова 8',6200.00),
(3,1,'2026-10-12',2.0,'Львів, вул. Садова 4',1600.00),
(1,2,'2026-06-14',5.0,'Львів, вул. Замарстинівська 12',7000.00);

INSERT INTO order_animator (order_id, animator_id, fee) VALUES
(1,7,700),(1,2,700),
(2,7,1000),(2,1,1000),
(3,1,2000),(3,3,2000),(3,6,2000),
(4,1,1700),(4,3,1700),(4,6,1600),
(5,4,2400),(5,5,2400),(5,7,2200),
(6,7,900),(6,5,900),
(7,1,2200),(7,5,2200),(7,2,2100),
(8,3,1800),(8,6,1800),(8,1,1900),
(9,7,1250),(9,2,1250),
(10,4,600),(10,5,600),
(11,5,2100),(11,2,2000),(11,7,2100),
(12,4,800),(12,7,800),
(13,1,2300),(13,5,2300),(13,2,2200);