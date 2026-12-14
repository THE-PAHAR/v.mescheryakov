-- Формулировка: Проанализировать все завершённые тренировки: для каждого занятия
-- посчитать число фактически пришедших клиентов (attended), число прогулов
-- (no_show) и процент заполняемости зала от установленного лимита мест.
with class_attendance as (
    select wc.class_id,
           wc.title,
           wc.discipline,
           h.title as hall_title,
           wc.capacity_limit,
           count(e.client_id) filter (where e.attendance_status = 'attended') as attended_count,
           count(e.client_id) filter (where e.attendance_status = 'no_show')  as no_show_count
    from workout_class as wc
    join hall as h using (hall_id)
    left join enrollment as e using (class_id)
    where wc.status = 'completed'
    group by wc.class_id, wc.title, wc.discipline, h.title, wc.capacity_limit
)
select class_id,
       title,
       discipline,
       hall_title,
       attended_count,
       no_show_count,
       capacity_limit,
       round(attended_count * 100.0 / capacity_limit, 1) as fill_rate_pct
from class_attendance
order by fill_rate_pct desc, attended_count desc, title;