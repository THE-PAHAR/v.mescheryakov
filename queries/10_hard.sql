-- Формулировка: Для каждого клиента посчитать общее число его записей на тренировки
-- и долю (в процентах) его записей от общего числа записей всех клиентов с таким же
-- типом абонемента (basic, standard, vip), а также определить его ранг активности
-- внутри своего тарифа.
with client_activity as (
    select c.client_id,
           c.full_name,
           c.membership_tier,
           count(e.class_id) as bookings_count
    from client as c
    left join enrollment as e using (client_id)
    group by c.client_id, c.full_name, c.membership_tier
)
select membership_tier,
       full_name,
       bookings_count,
       sum(bookings_count) over (partition by membership_tier) as tier_total_bookings,
       round(
           bookings_count * 100.0 / nullif(sum(bookings_count) over (partition by membership_tier), 0),
           1
       ) as share_in_tier_pct,
       dense_rank() over (partition by membership_tier order by bookings_count desc) as rank_in_tier
from client_activity
order by membership_tier, rank_in_tier, full_name;