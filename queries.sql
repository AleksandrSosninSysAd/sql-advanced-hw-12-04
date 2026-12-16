-- Задание 1: магазин с >300 покупателями (v2: группировка по идентификаторам, по комментарию эксперта)
SELECT s.last_name, s.first_name, ci.city,
       COUNT(c.customer_id) AS customers_count
FROM store st
JOIN staff s    ON s.staff_id = st.manager_staff_id
JOIN address a  ON a.address_id = st.address_id
JOIN city ci    ON ci.city_id = a.city_id
JOIN customer c ON c.store_id = st.store_id
GROUP BY s.staff_id, ci.city_id
HAVING COUNT(c.customer_id) > 300;

-- Задание 2: фильмы длиннее средней длительности
SELECT COUNT(*) AS films_above_avg
FROM film
WHERE length > (SELECT AVG(length) FROM film);

-- Задание 3: месяц с максимальной суммой платежей + аренды за него (v2: одна таблица payment, по комментарию эксперта)
```sql
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month,
       SUM(amount) AS total_payments,
       COUNT(rental_id) AS rentals_cnt
FROM payment
GROUP BY month
ORDER BY total_payments DESC
LIMIT 1;
```
-- Задание 4*: продажи по продавцам + премия
SELECT s.first_name, s.last_name,
       COUNT(p.payment_id) AS sales_count,
       CASE WHEN COUNT(p.payment_id) > 8000 THEN 'Да' ELSE 'Нет' END AS bonus
FROM staff s
JOIN payment p ON p.staff_id = s.staff_id
GROUP BY s.staff_id, s.first_name, s.last_name;

-- Задание 5*: фильмы, которые ни разу не брали в аренду
SELECT f.title
FROM film f
LEFT JOIN inventory i ON i.film_id = f.film_id
LEFT JOIN rental r    ON r.inventory_id = i.inventory_id
WHERE r.rental_id IS NULL;
