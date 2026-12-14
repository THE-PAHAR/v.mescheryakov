-- ============================================================================
-- Курсовая работа по базам данных: Фитнес-клуб и групповые тренировки
-- ============================================================================

-- Подключаем расширение для работы EXCLUDE с обычными типами (bigint + tstzrange)
create extension if not exists btree_gist;

--Залы клуба (объектная таблица)
create table hall (
    hall_id      bigint generated always as identity primary key,
    code         text        not null,
    title        text        not null,
    floor        smallint    not null,
    area_sqm     numeric(6, 2) not null,
    max_capacity smallint    not null,

    constraint uq_hall_code unique (code),
    constraint ck_hall_code_len check (char_length(code) between 2 and 16),
    constraint ck_hall_floor check (floor between -1 and 10),
    constraint ck_hall_area check (area_sqm > 10 and area_sqm <= 2000),
    constraint ck_hall_capacity check (max_capacity between 1 and 200)
);

-- Тренеры (главная таблица)
create table trainer (
    trainer_id     bigint generated always as identity primary key,
    full_name      text          not null,
    email          text          not null,
    specialization text          not null,
    hourly_rate    numeric(10, 2) not null,
    hired_at       date          not null default current_date,
    is_active      boolean       not null default true,

    constraint uq_trainer_email unique (email),
    constraint ck_trainer_email check (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    constraint ck_trainer_rate check (hourly_rate >= 500 and hourly_rate <= 50000),
    constraint ck_trainer_hired check (hired_at >= date '2010-01-01')
);

-- 3. Клиенты (главная таблица)
create table client (
    client_id       bigint generated always as identity primary key,
    full_name       text not null,
    email           text not null,
    phone           text not null,
    birth_date      date not null,
    membership_tier text not null,
    joined_at       date not null default current_date,

    constraint uq_client_email unique (email),
    constraint uq_client_phone unique (phone),
    constraint ck_client_email check (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    constraint ck_client_phone check (phone ~ '^\+?[0-9]{10,15}$'),
    constraint ck_client_tier check (membership_tier in ('basic', 'standard', 'vip')),
    constraint ck_client_birth check (birth_date between date '1930-01-01' and current_date - interval '14 years')
);

--Групповые тренировки в расписании (объектная таблица со связями m:1 и EXCLUDE)
create table workout_class (
    class_id       bigint generated always as identity primary key,
    hall_id        bigint    not null,
    trainer_id     bigint    not null,
    title          text      not null,
    discipline     text      not null,
    difficulty     text      not null,
    period         tstzrange not null,
    capacity_limit smallint  not null,
    status         text      not null default 'scheduled',

    constraint fk_workout_class_hall
        foreign key (hall_id) references hall (hall_id)
        on delete restrict on update cascade,
    constraint fk_workout_class_trainer
        foreign key (trainer_id) references trainer (trainer_id)
        on delete restrict on update cascade,
    constraint ck_workout_class_difficulty
        check (difficulty in ('beginner', 'intermediate', 'advanced')),
    constraint ck_workout_class_status
        check (status in ('scheduled', 'completed', 'cancelled')),
    constraint ck_workout_class_capacity
        check (capacity_limit between 1 and 200),
    constraint ck_workout_class_period
        check (not isempty(period) and lower_inc(period) and not upper_inc(period)),
    -- Запрет на проведение двух неотменённых тренировок в одном зале в пересекающееся время
    constraint ex_workout_class_hall_overlap
        exclude using gist (hall_id with =, period with &&)
        where (status <> 'cancelled')
);

--Запись клиентов на тренировки (таблица-связка m:n)
create table enrollment (
    class_id          bigint      not null,
    client_id         bigint      not null,
    enrolled_at       timestamptz not null default now(),
    attendance_status text        not null default 'registered',
    rating            smallint    null,

    constraint pk_enrollment primary key (class_id, client_id),
    constraint fk_enrollment_class
        foreign key (class_id) references workout_class (class_id)
        on delete cascade on update cascade,
    constraint fk_enrollment_client
        foreign key (client_id) references client (client_id)
        on delete cascade on update cascade,
    constraint ck_enrollment_attendance
        check (attendance_status in ('registered', 'attended', 'no_show', 'cancelled')),
    constraint ck_enrollment_rating
        check (rating is null or (rating between 1 and 5))
);


-- Индексы на внешние ключи (требование методички)
create index ix_workout_class_hall_id on workout_class (hall_id);
create index ix_workout_class_trainer_id on workout_class (trainer_id);
create index ix_enrollment_client_id on enrollment (client_id);

-- Частичный индекс для быстрого поиска актуального расписания
create index ix_workout_class_scheduled_period
    on workout_class using gist (period)
    where status = 'scheduled';

-- Индекс для фильтрации посещаемости и расчёта среднего рейтинга
create index ix_enrollment_attendance_rating
    on enrollment (attendance_status, rating)
    where attendance_status = 'attended';