-- Формулировка: Вывести топ-5 самых высокооплачиваемых действующих тренеров клуба
-- с указанием их специализации, ставки в час и даты приёма на работу.
select trainer_id, full_name, specialization, hourly_rate, hired_at
from trainer
where is_active = true
order by hourly_rate desc, full_name
limit 5;
