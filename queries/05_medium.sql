-- Формулировка: Вывести расписание всех запланированных (scheduled) групповых
-- тренировок с указанием названия зала, этажа, имени тренера, времени начала
-- и конца занятия и лимита мест.
select wc.class_id,
       wc.title          as class_title,
       wc.discipline,
       h.title           as hall_title,
       h.floor,
       t.full_name       as trainer_name,
       lower(wc.period)  as starts_at,
       upper(wc.period)  as ends_at,
       wc.capacity_limit
from workout_class as wc
join hall as h using (hall_id)
join trainer as t using (trainer_id)
where wc.status = 'scheduled'
order by starts_at, wc.title;