-- ---------------------------------------------------------------------
-- 1. БД «Фірма прийому вторсировини».
-- ---------------------------------------------------------------------
USE recycling;

SELECT *
FROM Outcome
WHERE point = 2
ORDER BY `out` ASC;



-- ---------------------------------------------------------------------
-- 2. БД «Кораблі». Кораблі, імена класів яких закінчуються на 'o'.
-- ---------------------------------------------------------------------
USE ships_db;

SELECT *
FROM Ships
WHERE class LIKE '%o';


-- ---------------------------------------------------------------------
-- 3. БД «Комп. фірма». Виробники ноутбуків з процесором не вище 500 МГц.
-- ---------------------------------------------------------------------
USE comp_firm;

SELECT DISTINCT p.maker
FROM Product p
JOIN Laptop l ON l.model = p.model
WHERE l.speed <= 500;
-- Очікується: A, C


-- ---------------------------------------------------------------------
-- 4. БД «Комп. фірма». Виробники, що випускають одночасно ПК та ноутбуки
-- ---------------------------------------------------------------------
SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND maker = ANY (SELECT maker FROM Product WHERE type = 'Laptop');

-- ---------------------------------------------------------------------
-- 5. БД «Комп. фірма». Виробники ПК, які випускають також ноутбуки
-- зі швидкістю 500 МГц та нижче.
-- ---------------------------------------------------------------------
SELECT DISTINCT p1.maker
FROM Product p1
JOIN Product p2 ON p1.maker = p2.maker
JOIN Laptop l ON p2.model = l.model
WHERE p1.type = 'PC' 
  AND l.speed <= 500;



-- ---------------------------------------------------------------------
-- 6. БД «Кораблі». Дати битв у форматі рік.місяць.день.
-- ---------------------------------------------------------------------
USE ships_db;

SELECT name, DATE_FORMAT(`date`, '%Y.%m.%d') AS battle_date
FROM Battles;


-- ---------------------------------------------------------------------
-- 7. БД «Кораблі». Битви, у яких брали участь щонайменше два кораблі
-- ---------------------------------------------------------------------
SELECT o.battle, c.country, COUNT(DISTINCT o.ship) AS ships_count
FROM Outcomes o
JOIN Ships s   ON s.name  = o.ship
JOIN Classes c ON c.class = s.class
GROUP BY o.battle, c.country
HAVING COUNT(DISTINCT o.ship) >= 2;


-- ---------------------------------------------------------------------
-- 8. БД «Кораблі». Назва, країна та число гармат кораблів, що були
-- пошкоджені в битвах.
-- ---------------------------------------------------------------------
SELECT DISTINCT
       o.ship,
       (SELECT c.country
          FROM Classes c
         WHERE c.class = COALESCE((SELECT s.class FROM Ships s WHERE s.name = o.ship), o.ship)
       ) AS country,
       (SELECT c.numGuns
          FROM Classes c
         WHERE c.class = COALESCE((SELECT s.class FROM Ships s WHERE s.name = o.ship), o.ship)
       ) AS numGuns
FROM Outcomes o
WHERE o.result = 'damaged';


-- ---------------------------------------------------------------------
-- 9. БД «Комп. фірма». Для кожного виробника: чи випускає він принтери
-- ---------------------------------------------------------------------
USE comp_firm;

SELECT m.maker,
       CASE
           WHEN (SELECT COUNT(*)
                   FROM Product p
                   JOIN Printer pr ON pr.model = p.model
                  WHERE p.maker = m.maker) > 0
           THEN CONCAT('yes(',
                       (SELECT COUNT(*)
                          FROM Product p
                          JOIN Printer pr ON pr.model = p.model
                         WHERE p.maker = m.maker),
                       ')')
           ELSE 'no'
       END AS printer
FROM (SELECT DISTINCT maker FROM Product) m
ORDER BY m.maker;

-- ---------------------------------------------------------------------
-- 10. БД «Комп. фірма». Середня ціна ПК та ноутбуків виробника 'A'
-- ---------------------------------------------------------------------
SELECT AVG(price) AS avg_price
FROM (
    SELECT 'PC' AS kind, pc.code, pc.price
    FROM PC pc
    JOIN Product p ON p.model = pc.model
    WHERE p.maker = 'A'
    UNION
    SELECT 'Laptop' AS kind, l.code, l.price
    FROM Laptop l
    JOIN Product p ON p.model = l.model
    WHERE p.maker = 'A'
) AS u;


-- =====================================================================
-- «Замовлення аніматорів»
-- =====================================================================
USE animators_db;

-- ---------------------------------------------------------------------
-- A1. Усі замовлення аніматора на дитячі свята, що відбулися після 1 січня 2025 року.
-- ---------------------------------------------------------------------
SELECT o.order_id, o.event_date, o.duration_h, o.address, o.price, oa.fee
FROM orders o
JOIN order_animator oa ON oa.order_id = o.order_id
JOIN event_type t      ON t.type_id   = o.type_id
WHERE oa.animator_id = 7
  AND t.name = 'Дитяче свято'
  AND o.event_date > '2025-01-01';


-- ---------------------------------------------------------------------
-- A2. Уагальна сума заробітку аніматора
-- за місяць та середня тривалість замовлень.
-- ---------------------------------------------------------------------
SELECT a.full_name,
       DATE_FORMAT(o.event_date, '%Y-%m') AS month,
       SUM(oa.fee)       AS total_earned,
       AVG(o.duration_h) AS avg_duration_h
FROM order_animator oa
JOIN animator a ON a.animator_id = oa.animator_id
JOIN orders o   ON o.order_id    = oa.order_id
GROUP BY a.animator_id, a.full_name, month
ORDER BY a.full_name, month;


-- ---------------------------------------------------------------------
-- A3.Аніматори з кількістю замовлень на весільних
-- святах, де кількість перевищує 3 за останній рік.
-- ---------------------------------------------------------------------
SELECT a.full_name, COUNT(*) AS wedding_orders
FROM order_animator oa
JOIN animator a   ON a.animator_id = oa.animator_id
JOIN orders o     ON o.order_id    = oa.order_id
JOIN event_type t ON t.type_id     = o.type_id
WHERE t.name = 'Весілля'
  AND o.event_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
GROUP BY a.animator_id, a.full_name
HAVING COUNT(*) > 3;


-- ---------------------------------------------------------------------
-- A4. Замовлення з інформацією про аніматора
-- та агенцію, адресою свята та вартістю замовлення.
-- ---------------------------------------------------------------------
SELECT o.order_id, o.event_date, t.name AS event_type,
       a.full_name AS animator, ag.name AS agency,
       o.address, o.price
FROM orders o
JOIN order_animator oa ON oa.order_id  = o.order_id
JOIN animator a        ON a.animator_id = oa.animator_id
JOIN agency ag         ON ag.agency_id  = o.agency_id
JOIN event_type t      ON t.type_id     = o.type_id
ORDER BY o.event_date, o.order_id;


-- ---------------------------------------------------------------------
-- A5. Ааніматор, який отримав
-- найбільшу суму за замовлення за останній місяць.
-- ---------------------------------------------------------------------

SELECT a.full_name, SUM(oa.fee) AS total_last_month
FROM order_animator oa
JOIN animator a ON a.animator_id = oa.animator_id
JOIN orders o   ON o.order_id    = oa.order_id
WHERE o.event_date >= DATE_SUB('2026-10-15', INTERVAL 1 MONTH)
GROUP BY a.animator_id, a.full_name
HAVING SUM(oa.fee) = (
    SELECT MAX(s.total)
    FROM (
        SELECT SUM(oa2.fee) AS total
        FROM order_animator oa2
        JOIN orders o2 ON o2.order_id = oa2.order_id
        WHERE o2.event_date >= DATE_SUB('2026-10-15', INTERVAL 1 MONTH)
        GROUP BY oa2.animator_id
    ) s
);
