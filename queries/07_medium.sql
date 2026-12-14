-- Формулировка: Найти клиентов, которые посетили (attended) минимум 2 групповые
-- тренировки, и вывести их уровень абонемента, число посещённых занятий и среднюю
-- выставленную ими оценку (исключая записи без оценки).
select c.client_id,
       c.full_name,
       c.membership_tier,
       count(e.class_id)       as attended_classes,
       round(avg(e.rating), 2) as avg_given_rating
from client as c
join enrollment as e using (client_id)
where e.attendance_status = 'attended'
group by c.client_id, c.full_name, c.membership_tier
having count(e.class_id) >= 2
order by attended_classes desc, avg_given_rating desc nulls last, c.full_name;
