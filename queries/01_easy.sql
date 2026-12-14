-- Формулировка: Вывести список всех залов клуба на 1-м и 2-м этажах вместимостью
-- не менее 20 человек, отсортированный по убыванию вместимости, а при равенстве —
-- по названию зала.
select hall_id, code, title, floor, max_capacity
from hall
where floor in (1, 2)
  and max_capacity >= 20
order by max_capacity desc, title;