-- Запрос 1. Статистика по пользователям
SELECT
    u.id AS user_id,
    u.first_name || ' ' || u.last_name AS client,
    COUNT(DISTINCT r.id) AS rentals_count,
    COALESCE(SUM(f.amount), 0) AS total_fines,
    ROUND(AVG(EXTRACT(EPOCH FROM (r.end_time - r.start_time))/60))::int AS avg_duration_min,
    MIN(r.end_mileage - r.start_mileage) AS min_mileage,
    MAX(r.end_mileage - r.start_mileage) AS max_mileage
FROM users u
JOIN rentals r ON r.user_id = u.id
LEFT JOIN fines f ON f.rental_id = r.id
WHERE r.end_time IS NOT NULL
GROUP BY u.id, u.first_name, u.last_name
ORDER BY total_fines DESC;


-- Запрос 2. Статистика по машинам с HAVING
SELECT
    c.id AS car_id,
    c.brand || ' ' || c.model AS car,
    COUNT(r.id) AS rentals_count,
    SUM(r.end_mileage - r.start_mileage) AS total_mileage,
    ROUND(AVG(r.end_mileage - r.start_mileage))::int AS avg_mileage_per_rental
FROM cars c
JOIN rentals r ON r.car_id = c.id
WHERE r.end_time IS NOT NULL
GROUP BY c.id, c.brand, c.model
HAVING COUNT(r.id) > 1
ORDER BY total_mileage DESC;


-- Запрос 3. Сравнение показателей по месяцам
SELECT
    to_char(r.start_time, 'YYYY-MM') AS month,
    COUNT(r.id) AS rentals_count,
    ROUND(SUM(t.price_per_start + t.price_per_minute * EXTRACT(EPOCH FROM (r.end_time - r.start_time))/60))::numeric AS revenue,
    ROUND(AVG(t.price_per_start + t.price_per_minute * EXTRACT(EPOCH FROM (r.end_time - r.start_time))/60), 2) AS avg_check,
    COUNT(f.id) AS fines_count
FROM rentals r
JOIN tariffs t ON t.id = r.tariff_id
LEFT JOIN fines f ON f.rental_id = r.id
WHERE r.end_time IS NOT NULL
GROUP BY to_char(r.start_time, 'YYYY-MM')
ORDER BY month;
