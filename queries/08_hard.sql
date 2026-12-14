-- Формулировка: Составить рейтинг действующих тренеров по среднему баллу,
-- полученному от клиентов на завершённых тренировках (учитываются только тренеры,
-- имеющие минимум 2 оценки). При равенстве среднего балла тренерам должно
-- присваиваться одинаковое место.
with trainer_scores as (
    select t.trainer_id,
           t.full_name,
           t.specialization,
           count(e.rating)         as ratings_count,
           round(avg(e.rating), 2) as avg_rating
    from trainer as t
    join workout_class as wc using (trainer_id)
    join enrollment as e using (class_id)
    where t.is_active = true
      and wc.status = 'completed'
      and e.attendance_status = 'attended'
      and e.rating is not null
    group by t.trainer_id, t.full_name, t.specialization
    having count(e.rating) >= 2
)
select rank() over (order by avg_rating desc) as place,
       full_name,
       specialization,
       ratings_count,
       avg_rating
from trainer_scores
order by place, full_name;