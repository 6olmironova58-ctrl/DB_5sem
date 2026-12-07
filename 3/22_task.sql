-- Аналитическое представление на основе задания 1.3
CREATE OR REPLACE VIEW v_rental_contribution AS
SELECT 
    r.id AS rental_id,
    r.user_id,
    u.first_name || ' ' || u.last_name AS user_name,
    r.car_id,
    c.brand || ' ' || c.model AS car_name,
    t.name AS tariff_name,
    r.start_time,
    r.end_time,
    EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 AS duration_minutes,
    ROUND(
        EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start, 
        2
    ) AS rental_cost,
    SUM(
        EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start
    ) OVER (PARTITION BY r.user_id) AS total_user_spending,
    ROUND(
        (EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start) / 
        NULLIF(SUM(
            EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start
        ) OVER (PARTITION BY r.user_id), 0) * 100, 
        2
    ) AS contribution_percent
FROM rentals r
JOIN users u ON r.user_id = u.id
JOIN cars c ON r.car_id = c.id
JOIN tariffs t ON r.tariff_id = t.id
WHERE r.end_time IS NOT NULL;

COMMENT ON VIEW v_rental_contribution IS 'Аналитическое представление: вклад каждой аренды в общие расходы пользователя';

-- Пример 1: Показать только крупные аренды (>5% от общих расходов)
SELECT * 
FROM v_rental_contribution
WHERE contribution_percent > 5
ORDER BY user_name, contribution_percent DESC;

-- Пример 2: Статистика по конкретному пользователю
SELECT 
    user_name,
    COUNT(*) AS total_rentals,
    AVG(rental_cost) AS avg_cost,
    MAX(contribution_percent) AS max_contribution
FROM v_rental_contribution
WHERE user_id = 'a7777777-7777-7777-7777-777777777777'
GROUP BY user_name;

-- Пример 3: Топ-5 самых дорогих аренд каждого пользователя
SELECT *
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY rental_cost DESC) AS rn
    FROM v_rental_contribution
) sub
WHERE rn <= 5
ORDER BY user_name, rental_cost DESC;
