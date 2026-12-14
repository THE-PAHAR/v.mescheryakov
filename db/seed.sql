-- ============================================================================
-- Курсовая работа по базам данных: Фитнес-клуб и групповые тренировки
-- Автор: v.mescheryakov
-- Файл: db/seed.sql (наполнение таблиц тестовыми данными)
-- ============================================================================

begin;

-- 1. Залы клуба (9 записей — минимум 9 по требованиям)
insert into hall (code, title, floor, area_sqm, max_capacity) values
    ('H-101', 'Main Cardio Arena',      1, 240.00, 35),
    ('H-102', 'Cycling Studio',         1, 110.50, 22),
    ('H-103', 'Functional Cross Zone',  1, 185.00, 25),
    ('H-201', 'Zen Yoga Loft',          2, 130.00, 20),
    ('H-202', 'Pilates & Stretch Room', 2,  95.00, 16),
    ('H-203', 'Dance & Rhythm Hall',    2, 160.00, 30),
    ('H-301', 'Martial Arts Dojo',      3, 175.50, 24),
    ('H-302', 'Core & Balance Studio',  3,  80.00, 14),
    ('H-303', 'VIP Small Group Suite',  3,  65.00,  8);

-- 2. Тренеры (15 записей — главная таблица №1, минимум 15 по требованиям)
insert into trainer (full_name, email, specialization, hourly_rate, hired_at, is_active) values
    ('Alexey Gromov',     'a.gromov@fitclub.local',     'CrossFit',    2800.00, '2021-03-15', true),
    ('Elena Sokolova',    'e.sokolova@fitclub.local',   'Yoga',        2400.00, '2020-09-01', true),
    ('Dmitry Volkov',     'd.volkov@fitclub.local',     'Cycling',     2500.00, '2022-01-10', true),
    ('Marina Morozova',   'm.morozova@fitclub.local',   'Pilates',     2300.00, '2021-11-20', true),
    ('Sergey Lebedev',    's.lebedev@fitclub.local',    'Boxing',      3000.00, '2019-05-14', true),
    ('Anna Kozlova',      'a.kozlova@fitclub.local',    'Dance',       2200.00, '2023-02-01', true),
    ('Maxim Novikov',     'm.novikov@fitclub.local',    'Functional',  2600.00, '2022-06-18', true),
    ('Olga Pavlova',      'o.pavlova@fitclub.local',    'Stretching',  2100.00, '2023-08-12', true),
    ('Igor Stepanov',     'i.stepanov@fitclub.local',   'Martial Arts',3200.00, '2018-10-05', true),
    ('Natalia Orlova',    'n.orlova@fitclub.local',     'Yoga',        2450.00, '2022-04-22', true),
    ('Pavel Andreev',     'p.andreev@fitclub.local',    'Cycling',     2350.00, '2024-01-15', true),
    ('Victoria Zaitseva', 'v.zaitseva@fitclub.local',   'Pilates',     2250.00, '2023-05-30', true),
    ('Roman Belyaev',     'r.belyaev@fitclub.local',    'CrossFit',    2750.00, '2021-07-19', false),
    ('Tatiana Kiseleva',  't.kiseleva@fitclub.local',   'Dance',       2150.00, '2020-12-03', false),
    ('Kirill Makarov',    'k.makarov@fitclub.local',    'Core',        2000.00, '2024-09-01', true);

-- 3. Клиенты (16 записей — главная таблица №2, минимум 15 по требованиям)
insert into client (full_name, email, phone, birth_date, membership_tier, joined_at) values
    ('Ivan Petrov',        'ivan.petrov@mail.local',      '+79001112201', '1995-04-12', 'vip',      '2023-01-15'),
    ('Maria Smirnova',     'maria.smirnova@mail.local',   '+79001112202', '1998-08-23', 'standard', '2023-03-10'),
    ('Artem Kuznetsov',    'artem.kuznetsov@mail.local',  '+79001112203', '1991-12-05', 'vip',      '2022-11-01'),
    ('Daria Popova',       'daria.popova@mail.local',     '+79001112204', '2000-02-19', 'basic',    '2024-02-14'),
    ('Nikita Vasiliev',    'nikita.vasiliev@mail.local',  '+79001112205', '1993-07-30', 'standard', '2023-06-20'),
    ('Ekaterina Petrova',  'ekaterina.p@mail.local',      '+79001112206', '1997-11-11', 'vip',      '2022-09-05'),
    ('Andrey Sokolov',     'andrey.sokolov@mail.local',   '+79001112207', '1988-03-25', 'standard', '2023-08-18'),
    ('Alina Mikhailova',   'alina.m@mail.local',          '+79001112208', '2001-06-14', 'basic',    '2024-05-01'),
    ('Denis Fedorov',      'denis.fedorov@mail.local',    '+79001112209', '1994-09-09', 'standard', '2023-10-12'),
    ('Svetlana Morozova',  'svetlana.m@mail.local',       '+79001112210', '1990-01-28', 'vip',      '2022-05-19'),
    ('Egor Volkov',        'egor.volkov@mail.local',      '+79001112211', '1999-05-03', 'basic',    '2024-07-22'),
    ('Polina Alexeeva',    'polina.a@mail.local',         '+79001112212', '1996-10-17', 'standard', '2023-12-01'),
    ('Mikhail Lebedev',    'mikhail.l@mail.local',        '+79001112213', '1985-12-30', 'vip',      '2021-08-14'),
    ('Ksenia Semenova',    'ksenia.s@mail.local',         '+79001112214', '2002-04-08', 'basic',    '2024-09-10'),
    ('Vladimir Egorov',    'vladimir.e@mail.local',       '+79001112215', '1992-08-19', 'standard', '2023-04-27'),
    ('Yulia Nikolaeva',    'yulia.n@mail.local',          '+79001112216', '1997-03-02', 'basic',    '2024-11-03');

-- 4. Групповые тренировки в расписании (14 записей: прошедшие, будущие и одна отменённая)
insert into workout_class (hall_id, trainer_id, title, discipline, difficulty, period, capacity_limit, status) values
    (1, 1,  'Morning CrossFit WOD',     'CrossFit',     'advanced',     '[2026-11-10 09:00+03, 2026-11-10 10:00+03)', 20, 'completed'),
    (2, 3,  'Power Spin Sprint',        'Cycling',      'intermediate', '[2026-11-10 10:30+03, 2026-11-10 11:30+03)', 18, 'completed'),
    (4, 2,  'Hatha Yoga Flow',          'Yoga',         'beginner',     '[2026-11-10 12:00+03, 2026-11-10 13:15+03)', 16, 'completed'),
    (5, 4,  'Classical Mat Pilates',    'Pilates',      'beginner',     '[2026-11-11 10:00+03, 2026-11-11 11:00+03)', 14, 'completed'),
    (7, 5,  'Heavy Bag Boxing',         'Boxing',       'intermediate', '[2026-11-11 18:00+03, 2026-11-11 19:30+03)', 16, 'completed'),
    (6, 6,  'Latina Cardio Dance',      'Dance',        'beginner',     '[2026-11-12 19:00+03, 2026-11-12 20:00+03)', 25, 'completed'),
    (3, 7,  'Full Body Functional',     'Functional',   'intermediate', '[2026-11-13 18:30+03, 2026-11-13 19:30+03)', 20, 'completed'),
    (5, 8,  'Evening Deep Stretch',     'Stretching',   'beginner',     '[2026-11-14 20:00+03, 2026-11-14 21:00+03)', 15, 'completed'),
    (4, 10, 'Vinyasa Balance',          'Yoga',         'intermediate', '[2026-11-15 11:00+03, 2026-11-15 12:15+03)', 16, 'completed'),
    (1, 1,  'Extreme Metcon',           'CrossFit',     'advanced',     '[2026-11-16 10:00+03, 2026-11-16 11:00+03)', 18, 'cancelled'),
    (2, 11, 'Endurance Ride 60',        'Cycling',      'advanced',     '[2026-12-10 18:00+03, 2026-12-10 19:00+03)', 20, 'scheduled'),
    (4, 2,  'Sunrise Yoga',             'Yoga',         'beginner',     '[2026-12-11 08:30+03, 2026-12-11 09:30+03)', 16, 'scheduled'),
    (7, 9,  'Kickboxing Fundamentals',  'Martial Arts', 'beginner',     '[2026-12-11 19:00+03, 2026-12-11 20:30+03)', 18, 'scheduled'),
    (8, 15, 'Core & Posture Lab',       'Core',         'beginner',     '[2026-12-12 12:00+03, 2026-12-12 13:00+03)', 12, 'scheduled');

-- 5. Запись клиентов на тренировки (28 записей — таблица-связка m:n)
insert into enrollment (class_id, client_id, enrolled_at, attendance_status, rating) values
    -- Прошедшие занятия (attended с оценками и NULL, а также прогулы no_show)
    (1, 1,  '2026-11-08 14:00+03', 'attended', 5),
    (1, 3,  '2026-11-08 15:20+03', 'attended', 5),
    (1, 5,  '2026-11-09 09:10+03', 'no_show',  null),
    (1, 7,  '2026-11-09 11:45+03', 'attended', 4),
    (2, 1,  '2026-11-08 14:05+03', 'attended', 4),
    (2, 2,  '2026-11-09 12:00+03', 'attended', 5),
    (2, 6,  '2026-11-09 16:30+03', 'attended', null),
    (2, 9,  '2026-11-10 08:00+03', 'no_show',  null),
    (3, 2,  '2026-11-08 18:10+03', 'attended', 5),
    (3, 4,  '2026-11-09 10:15+03', 'attended', 5),
    (3, 8,  '2026-11-09 19:00+03', 'attended', 4),
    (3, 10, '2026-11-10 09:30+03', 'attended', 5),
    (4, 4,  '2026-11-10 11:00+03', 'attended', 4),
    (4, 12, '2026-11-10 14:20+03', 'attended', 5),
    (4, 14, '2026-11-11 08:15+03', 'no_show',  null),
    (5, 3,  '2026-11-10 13:00+03', 'attended', 5),
    (5, 7,  '2026-11-10 17:40+03', 'attended', 5),
    (5, 13, '2026-11-11 12:10+03', 'attended', 4),
    (6, 6,  '2026-11-11 10:00+03', 'attended', 5),
    (6, 8,  '2026-11-11 15:50+03', 'attended', 5),
    (6, 11, '2026-11-12 11:30+03', 'no_show',  null),
    (7, 1,  '2026-11-12 09:00+03', 'attended', 5),
    (7, 5,  '2026-11-12 14:15+03', 'attended', 3),
    (8, 10, '2026-11-13 16:00+03', 'attended', 5),
    (9, 2,  '2026-11-14 12:30+03', 'attended', 5),
    -- Записи на предстоящие тренировки (scheduled -> registered, рейтинг ещё NULL)
    (11, 1,  '2026-12-05 10:00+03', 'registered', null),
    (11, 3,  '2026-12-05 11:20+03', 'registered', null),
    (12, 10, '2026-12-06 09:45+03', 'registered', null);

commit;