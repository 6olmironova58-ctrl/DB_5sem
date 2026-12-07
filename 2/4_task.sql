-- Вопрос отчёта: как категории клиентов (VIP / REGULAR / PROBLEM) различаются
-- по количеству аренд, выручке, пробегу и штрафам?
--
-- Схема вычислений:
-- 1. base_rentals: исходные аренды с расчётом выручки и пробега
-- 2. fines_by_rental: штрафы, агрегированные до уровня аренды
-- 3. client_stats: агрегация по клиентам (количество, выручка, пробег, штрафы)
-- 4. client_class: классификация клиентов на категории
-- 5. Итоговый SELECT: сводка по категориям

WITH base_rentals AS (
    -- Этап 1: Исходные данные
    -- Вход: таблицы rentals, tariffs
    -- Преобразование: расчёт выручки по тарифу и пробега
    -- Выход: одна строка на аренду
    SELECT
        r.id AS rental_id,
        r.user_id,
        r.car_id,
        r.start_time,
        r.end_time,
        r.start_mileage,
        r.end_mileage,
        t.price_per_start,
        t.price_per_minute,
        CASE
            WHEN r.end_time IS NOT NULL THEN
                t.price_per_start + t.price_per_minute * EXTRACT(EPOCH FROM (r.end_time - r.start_time))/60
            ELSE 0
        END AS revenue,
        CASE
            WHEN r.end_mileage IS NOT NULL THEN r.end_mileage - r.start_mileage
            ELSE 0
        END AS mileage
    FROM rentals r
    JOIN tariffs t ON t.id = r.tariff_id
),

fines_by_rental AS (
    -- Этап 2: Штрафы на уровне аренды
    -- Вход: таблица fines
    -- Преобразование: GROUP BY rental_id, чтобы при соединении
    --                 на одну аренду приходилась ровно одна строка
    -- Выход: одна строка на аренду, у которой есть штрафы
    SELECT
        f.rental_id,
        SUM(f.amount) AS fines_amount,
        COUNT(*)      AS fines_count
    FROM fines f
    GROUP BY f.rental_id
),

client_stats AS (
    -- Этап 3: Промежуточные показатели
    -- Вход: base_rentals + fines_by_rental
    -- Преобразование: агрегация по клиентам
    -- Выход: одна строка на клиента, у которого есть аренды
    SELECT
        br.user_id,
        COUNT(br.rental_id)                AS total_rentals,
        SUM(br.revenue)                    AS total_revenue,
        SUM(br.mileage)                    AS total_mileage,
        COALESCE(SUM(fr.fines_amount), 0)  AS total_fines,
        COALESCE(SUM(fr.fines_count), 0)   AS fines_count
    FROM base_rentals br
    LEFT JOIN fines_by_rental fr ON fr.rental_id = br.rental_id
    GROUP BY br.user_id
),

client_class AS (
    -- Этап 4: Классификация
    -- Вход: client_stats + users
    -- Преобразование: присвоение категории по условиям
    -- Выход: одна строка на клиента с категорией
    SELECT
        cs.user_id,
        u.first_name || ' ' || u.last_name AS client_name,
        cs.total_rentals,
        cs.total_revenue,
        cs.total_mileage,
        cs.fines_count,
        cs.total_fines,
        CASE
            WHEN cs.total_revenue > 1000 AND cs.fines_count = 0 THEN 'VIP'
            WHEN cs.fines_count >= 2 THEN 'PROBLEM'
            ELSE 'REGULAR'
        END AS client_category
    FROM client_stats cs
    JOIN users u ON u.id = cs.user_id
)

-- Этап 5: Итоговый отчёт
-- Вход: client_class
-- Преобразование: группировка по категориям, расчёт сводных показателей
-- Выход: одна строка на категорию; округление только здесь
SELECT
    cc.client_category,
    COUNT(*)                                AS clients_count,
    SUM(cc.total_rentals)                   AS total_rentals,
    ROUND(SUM(cc.total_revenue)::numeric, 2) AS total_revenue,
    ROUND(AVG(cc.total_revenue)::numeric, 2) AS avg_revenue_per_client,
    SUM(cc.total_mileage)                   AS total_mileage,
    SUM(cc.fines_count)                     AS total_fines_count,
    ROUND(SUM(cc.total_fines)::numeric, 2)  AS total_fines_amount
FROM client_class cc
GROUP BY cc.client_category
ORDER BY SUM(cc.total_revenue) DESC;