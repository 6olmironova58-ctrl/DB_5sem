-- 1. Клиенты с количеством аренд выше среднего
-- Подзапрос считает среднее количество аренд клиента
SELECT u.first_name || ' ' || u.last_name AS client,
       COUNT(r.id) AS rentals_count
FROM users u
JOIN rentals r ON r.user_id = u.id
GROUP BY u.id, u.first_name, u.last_name
HAVING COUNT(r.id) > (
    SELECT AVG(cnt) FROM (
        SELECT COUNT(*) AS cnt FROM rentals GROUP BY user_id
    ) AS avg_per_user
)
ORDER BY rentals_count DESC;

-- 2. EXISTS: машины, по которым зафиксировано ДТП
SELECT c.id, c.brand, c.model, c.license_plate
FROM cars c
WHERE EXISTS (
    SELECT 1 FROM photos p
    JOIN rentals r ON r.id = p.rental_id
    WHERE r.car_id = c.id AND p.status = 'accident'
)
ORDER BY c.id;

-- 3. NOT EXISTS: клиенты без единого штрафа
-- Смысл: лояльные водители, ни разу не нарушавшие правила
SELECT u.first_name || ' ' || u.last_name AS client,
       u.phone
FROM users u
WHERE NOT EXISTS (
    SELECT 1 FROM fines f
    JOIN rentals r ON r.id = f.rental_id
    WHERE r.user_id = u.id
)
ORDER BY u.last_name;

-- 4. Коррелированный подзапрос: для каждой машины — аренда с максимальным пробегом
-- Внутренний запрос ссылается на c.id внешнего — выполняется для каждой строки
SELECT c.id AS car_id,
       c.brand || ' ' || c.model AS car,
       r.id AS rental_id,
       r.start_time,
       (r.end_mileage - r.start_mileage) AS max_mileage
FROM cars c
JOIN rentals r ON r.car_id = c.id
WHERE r.end_mileage IS NOT NULL
  AND (r.end_mileage - r.start_mileage) = (
      SELECT MAX(r2.end_mileage - r2.start_mileage)
      FROM rentals r2
      WHERE r2.car_id = c.id
        AND r2.end_mileage IS NOT NULL
  )
ORDER BY max_mileage DESC, c.id;
