-- Формулировка: Посчитать общее количество клиентов клуба и дату регистрации
-- самого первого и самого нового клиента.
select count(client_id) as total_clients,
       min(joined_at)   as first_joined_date,
       max(joined_at)   as last_joined_date
from client;