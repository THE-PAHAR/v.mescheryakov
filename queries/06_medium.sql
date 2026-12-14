-- Формулировка: Вывести список всех залов клуба и количество проведённых
-- (completed) в каждом зале тренировок, включая залы, где проведённых тренировок
-- ещё не было.
select h.code,
       h.title            as hall_title,
       h.floor,
       count(wc.class_id) as completed_classes
from hall as h
left join workout_class as wc
       on wc.hall_id = h.hall_id
      and wc.status = 'completed'
group by h.hall_id, h.code, h.title, h.floor
order by completed_classes desc, h.code;