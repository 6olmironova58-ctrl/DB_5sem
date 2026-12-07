-- Рейтинг пользователей по количеству аренд в рамках каждого тарифа
SELECT 
    u.id AS user_id,
    u.first_name || ' ' || u.last_name AS user_name,
    t.name AS tariff_name,
    COUNT(r.id) AS rental_count,
    RANK() OVER (PARTITION BY t.id ORDER BY COUNT(r.id) DESC) AS rank_in_tariff
FROM users u
CROSS JOIN tariffs t
LEFT JOIN rentals r ON u.id = r.user_id AND t.id = r.tariff_id
GROUP BY u.id, u.first_name, u.last_name, t.id, t.name
ORDER BY t.name, rank_in_tariff;

-- Интервалы между последовательными арендами для каждого пользователя
SELECT 
    user_id,
    id AS rental_id,
    start_time,
    LAG(start_time) OVER (PARTITION BY user_id ORDER BY start_time) AS prev_start_time,
    start_time - LAG(start_time) OVER (PARTITION BY user_id ORDER BY start_time) AS time_since_last_rental
FROM rentals
WHERE end_time IS NOT NULL
ORDER BY user_id, start_time;

-- Вклад каждой аренды в общие расходы пользователя
SELECT 
    r.id AS rental_id,
    u.first_name || ' ' || u.last_name AS user_name,
    EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start AS rental_cost,
    SUM(EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start) 
        OVER (PARTITION BY r.user_id) AS total_user_spending,
    ROUND(
        (EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start) / 
        NULLIF(SUM(EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start) 
            OVER (PARTITION BY r.user_id), 0) * 100, 
        2
    ) AS contribution_percent
FROM rentals r
JOIN users u ON r.user_id = u.id
JOIN tariffs t ON r.tariff_id = t.id
WHERE r.end_time IS NOT NULL
ORDER BY u.id, r.start_time;
