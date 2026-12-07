-- Представление для мониторинга активных аренд
CREATE OR REPLACE VIEW v_active_rentals AS
SELECT 
    r.id AS rental_id,
    u.first_name || ' ' || u.last_name AS user_name,
    u.phone AS user_phone,
    c.brand || ' ' || c.model AS car_name,
    c.license_plate,
    t.name AS tariff_name,
    r.start_time,
    EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.start_time)) / 60 AS minutes_elapsed,
    ROUND(
        (EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.start_time)) / 60 * t.price_per_minute + t.price_per_start), 
        2
    ) AS current_cost,
    r.start_mileage,
    c.status AS car_status
FROM rentals r
JOIN users u ON r.user_id = u.id
JOIN cars c ON r.car_id = c.id
JOIN tariffs t ON r.tariff_id = t.id
WHERE r.end_time IS NULL;

COMMENT ON VIEW v_active_rentals IS 'Оперативное представление активных аренд с расчетом текущей стоимости';

-- Проверяем представление до изменения данных
SELECT * FROM v_active_rentals ORDER BY start_time;

-- Имитируем завершение аренды
UPDATE rentals 
SET end_time = CURRENT_TIMESTAMP, 
    end_mileage = start_mileage + 50
WHERE id = 37;

-- Проверяем представление после изменения - запись должна исчезнуть
SELECT * FROM v_active_rentals ORDER BY start_time;
