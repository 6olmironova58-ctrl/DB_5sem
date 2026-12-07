BEGIN;

-- 1. Добавление новой сущности и связанных с ней записей
INSERT INTO users (id, first_name, last_name, phone, email, drivers_license, birth_date)
VALUES ('d1616161-1616-1616-1616-161616161616', 'Григорий', 'Морозов', '+79991000016',
        'g.morozov@mail.ru', '77 26 000016', '1993-05-12');

INSERT INTO rentals (user_id, car_id, tariff_id, start_time, start_mileage)
VALUES ('d1616161-1616-1616-1616-161616161616', 11, 1, '2026-11-08 10:00', 5000);

INSERT INTO photos (id, rental_id, text_photo, img, status)
VALUES ((SELECT MAX(id) FROM photos) + 1, (SELECT MAX(id) FROM rentals), 'Авто чисто', 's3://photos/new_before.jpg', 'before');

-- 2. Изменяем состояние аренды (завершаем)
UPDATE rentals
SET end_time = '2026-11-08 12:00', end_mileage = 5120
WHERE user_id = 'd1616161-1616-1616-1616-161616161616' AND end_time IS NULL;

-- 3. Массовое обновление: ставим статус 'rented' для машин в активной аренде
UPDATE cars SET status = 'rented'
WHERE id IN (SELECT car_id FROM rentals WHERE end_time IS NULL);

-- 4. Попытка удалить машину
DELETE FROM cars WHERE id = '12';

COMMIT;

-- 5. Демонстрация ROLLBACK
BEGIN;
UPDATE fines SET amount = amount * 1.10 WHERE issue_date >= '2026-11-01';
ROLLBACK;
