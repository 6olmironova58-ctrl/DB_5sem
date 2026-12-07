-- Материализованное представление: ежемесячная статистика использования автомобилей
CREATE MATERIALIZED VIEW mv_monthly_car_stats AS
SELECT 
    DATE_TRUNC('month', r.start_time) AS month,
    c.id AS car_id,
    c.brand || ' ' || c.model AS car_name,
    c.license_plate,
    t.id AS tariff_id,
    t.name AS tariff_name,
    COUNT(r.id) AS rental_count,
    ROUND(
        SUM(EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60), 
        2
    ) AS total_minutes,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60), 
        2
    ) AS avg_duration_minutes,
    SUM(r.end_mileage - r.start_mileage) AS total_mileage,
    ROUND(
        AVG(r.end_mileage - r.start_mileage), 
        2
    ) AS avg_mileage_per_rental,
    ROUND(
        SUM(
            EXTRACT(EPOCH FROM (r.end_time - r.start_time)) / 60 * t.price_per_minute + t.price_per_start
        ), 
        2
    ) AS total_revenue
FROM rentals r
JOIN cars c ON r.car_id = c.id
JOIN tariffs t ON r.tariff_id = t.id
WHERE r.end_time IS NOT NULL
GROUP BY 
    DATE_TRUNC('month', r.start_time),
    c.id, c.brand, c.model, c.license_plate,
    t.id, t.name
ORDER BY month DESC, car_id, tariff_id;

-- Создаем уникальный индекс для возможности обновления REFRESH CONCURRENTLY
CREATE UNIQUE INDEX idx_mv_monthly_car_stats_unique 
ON mv_monthly_car_stats (month, car_id, tariff_id);

COMMENT ON MATERIALIZED VIEW mv_monthly_car_stats IS 
'Ежемесячная статистика использования автомобилей по тарифам для аналитики и планирования';
