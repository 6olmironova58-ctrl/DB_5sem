-- Запрос 1. Подробная информация об арендах со штрафами
-- Задача: показать все аренды, где были штрафы — кто арендовал,
-- какую машину, по какому тарифу, сумма и причина штрафа.
SELECT
    r.id AS rental_id,
    u.first_name || ' ' || u.last_name AS client,
    c.brand || ' ' || c.model AS car,
    t.name AS tariff,
    f.amount AS fine_amount,
    f.reason AS fine_reason,
    f.issue_date
FROM rentals r
JOIN users   u ON u.id = r.user_id
JOIN cars    c ON c.id = r.car_id
JOIN tariffs t ON t.id = r.tariff_id
JOIN fines   f ON f.rental_id = r.id
ORDER BY r.id, f.id;


-- Запрос 2. Машины, которые ни разу не арендовались
-- Задача: выявить простой парк — машины без единой аренды и без фотографий.
-- Используем LEFT JOIN и проверку IS NULL.
-- Таблицы: cars + rentals + photos (3 таблицы)
SELECT
    c.id AS car_id,
    c.brand,
    c.model,
    c.license_plate,
    c.year,
    c.status
FROM cars c
LEFT JOIN rentals r ON r.car_id = c.id
LEFT JOIN photos  p ON p.rental_id = r.id
WHERE r.id IS NULL
ORDER BY c.id;


-- Запрос 3. Аренды по нескольким взаимосвязанным условиям
-- Задача: найти аренды, где:
--   - клиент старше 30 лет,
--   - машина выпущена после 2020 года,
--   - тариф поминутный,
--   - по аренде выписан хотя бы один штраф.
-- Таблицы: rentals + users + cars + tariffs + fines (5 таблиц)
SELECT
    r.id AS rental_id,
    u.first_name || ' ' || u.last_name AS client,
    EXTRACT(YEAR FROM age(CURRENT_DATE, u.birth_date))::int AS client_age,
    c.brand || ' ' || c.model AS car,
    c.year AS car_year,
    t.name AS tariff,
    f.amount AS fine_amount,
    f.reason
FROM rentals r
JOIN users   u ON u.id = r.user_id
JOIN cars    c ON c.id = r.car_id
JOIN tariffs t ON t.id = r.tariff_id
JOIN fines   f ON f.rental_id = r.id
WHERE EXTRACT(YEAR FROM age(CURRENT_DATE, u.birth_date)) > 30
  AND c.year > 2020
  AND t.name = 'Поминутный'
ORDER BY r.id;
