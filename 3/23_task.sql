-- Представление только для доступных автомобилей
CREATE OR REPLACE VIEW v_available_cars AS
SELECT 
    id,
    brand,
    model,
    license_plate,
    vin,
    year,
    status
FROM cars
WHERE status = 'available'
WITH CHECK OPTION;

COMMENT ON VIEW v_available_cars IS 'Представление доступных автомобилей с защитой от недопустимых изменений';

-- Успешное изменение: обновляем год выпуска доступного автомобиля
UPDATE v_available_cars
SET year = 2024
WHERE id = 1;

-- Проверка результата
SELECT * FROM v_available_cars WHERE id = 1;

-- Попытка изменить статус на 'maintenance' - должна вызвать ошибку
UPDATE v_available_cars
SET status = 'maintenance'
WHERE id = 1;

-- Попытка изменить статус на 'rented' - также должна вызвать ошибку
UPDATE v_available_cars
SET status = 'rented'
WHERE id = 1;

-- Та же ошибка: нарушение CHECK OPTION
