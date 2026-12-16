# Домашнее задание «Расширенные возможности SQL»
Автор: Соснин Александр

Все запросы также собраны в файле [queries.sql](queries.sql). Выполнено в CLI MySQL 8.0.46 на базе sakila.

## Задание 1
```sql
SELECT s.last_name, s.first_name, ci.city,
       COUNT(c.customer_id) AS customers_count
FROM store st
JOIN staff s    ON s.staff_id = st.manager_staff_id
JOIN address a  ON a.address_id = st.address_id
JOIN city ci    ON ci.city_id = a.city_id
JOIN customer c ON c.store_id = st.store_id
GROUP BY st.store_id, s.last_name, s.first_name, ci.city
HAVING COUNT(c.customer_id) > 300;
```
Условие «более 300» стоит в HAVING, т.к. применяется к агрегату после группировки (WHERE фильтрует строки до группировки). Результат: магазин в Lethbridge, менеджер Mike Hillyer, 326 покупателей (326+273=599 — все покупатели базы).
Группировка по идентификаторам s.staff_id и ci.city_id, а не по фамилии и имени: имена не уникальны и могли бы объединить разных сотрудников в одну группу; имена в SELECT допустимы, т.к. функционально зависимы от PK (v2 — по комментарию эксперта)
![Задания 1-2](1.png)

## Задание 2
```sql
SELECT COUNT(*) AS films_above_avg
FROM film
WHERE length > (SELECT AVG(length) FROM film);
```
Скалярный подзапрос возвращает среднюю длительность (~115 мин), внешний запрос считает фильмы длиннее неё: 489.

## Задание 3
```sql
WITH monthly_payments AS (
    SELECT DATE_FORMAT(payment_date, '%Y-%m') AS m, SUM(amount) AS total
    FROM payment GROUP BY m
),
monthly_rentals AS (
    SELECT DATE_FORMAT(rental_date, '%Y-%m') AS m, COUNT(*) AS rentals_cnt
    FROM rental GROUP BY m
)
SELECT mp.m AS month, mp.total AS total_payments, mr.rentals_cnt
FROM monthly_payments mp
JOIN monthly_rentals mr ON mr.m = mp.m
ORDER BY mp.total DESC
LIMIT 1;
```
Достаточно таблицы payment: каждый платёж привязан к аренде через rental_id, поэтому количество аренд за месяц — это COUNT(rental_id) в той же группировке, один проход без CTE и JOIN (v2 — по комментарию эксперта). Максимум суммы берём через ORDER BY ... DESC LIMIT 1 (MAX(SUM(...)) не позволил бы вывести доп. колонки). Результат: 2005-07, 28368.91, аренд за месяц 6709 — совпадает с расчётом прежнего CTE-варианта, перекрёстная проверка пройдена.
![Задания 3-4](2.png)

## Задание 4*
```sql
SELECT s.first_name, s.last_name,
       COUNT(p.payment_id) AS sales_count,
       CASE WHEN COUNT(p.payment_id) > 8000 THEN 'Да' ELSE 'Нет' END AS bonus
FROM staff s
JOIN payment p ON p.staff_id = s.staff_id
GROUP BY s.staff_id, s.first_name, s.last_name;
```
CASE применяется к агрегату после группировки. Mike Hillyer 8054 → «Да», Jon Stephens 7990 → «Нет»; сумма 8054+7990=16044 сходится с общим числом платежей.

## Задание 5*
```sql
SELECT f.title
FROM film f
LEFT JOIN inventory i ON i.film_id = f.film_id
LEFT JOIN rental r    ON r.inventory_id = i.inventory_id
WHERE r.rental_id IS NULL;
```
Анти-JOIN: LEFT JOIN дополняет фильмы без аренд значениями NULL, по которым фильтруем (IS NULL, не = NULL). Найдено 43 фильма.
![Задание 5, часть 1](3.png)
![Задание 5, часть 2](4.png)
