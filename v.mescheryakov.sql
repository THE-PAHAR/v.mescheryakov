SET client_min_messages = warning;

BEGIN;

CREATE EXTENSION IF NOT EXISTS btree_gist;

DROP TABLE IF EXISTS enrollment, workout_class, trainer, hall, client CASCADE;

-- ---------------------------------------------------------------------
-- Таблицы
-- ---------------------------------------------------------------------

CREATE TABLE hall (
    hall_id      bigint GENERATED ALWAYS AS IDENTITY,
    code         text NOT NULL,
    title        text NOT NULL,
    floor        smallint NOT NULL,
    area_sqm     numeric(6,2) NOT NULL,
    max_capacity smallint NOT NULL,
    CONSTRAINT hall_pkey PRIMARY KEY (hall_id),
    CONSTRAINT uq_hall_code UNIQUE (code),
    CONSTRAINT ck_hall_area CHECK (((area_sqm > (10)::numeric) AND (area_sqm <= (2000)::numeric))),
    CONSTRAINT ck_hall_capacity CHECK (((max_capacity >= 1) AND (max_capacity <= 200))),
    CONSTRAINT ck_hall_code_len CHECK (((char_length(code) >= 2) AND (char_length(code) <= 16))),
    CONSTRAINT ck_hall_floor CHECK (((floor >= '-1'::integer) AND (floor <= 10)))
);

CREATE TABLE trainer (
    trainer_id     bigint GENERATED ALWAYS AS IDENTITY,
    full_name      text NOT NULL,
    email          text NOT NULL,
    specialization text NOT NULL,
    hourly_rate    numeric(10,2) NOT NULL,
    hired_at       date DEFAULT CURRENT_DATE NOT NULL,
    is_active      boolean DEFAULT true NOT NULL,
    CONSTRAINT trainer_pkey PRIMARY KEY (trainer_id),
    CONSTRAINT uq_trainer_email UNIQUE (email),
    CONSTRAINT ck_trainer_email CHECK ((email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text)),
    CONSTRAINT ck_trainer_hired CHECK ((hired_at >= '2010-01-01'::date)),
    CONSTRAINT ck_trainer_rate CHECK (((hourly_rate >= (500)::numeric) AND (hourly_rate <= (50000)::numeric)))
);

CREATE TABLE client (
    client_id       bigint GENERATED ALWAYS AS IDENTITY,
    full_name       text NOT NULL,
    email           text NOT NULL,
    phone           text NOT NULL,
    birth_date      date NOT NULL,
    membership_tier text NOT NULL,
    joined_at       date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT client_pkey PRIMARY KEY (client_id),
    CONSTRAINT uq_client_email UNIQUE (email),
    CONSTRAINT uq_client_phone UNIQUE (phone),
    CONSTRAINT ck_client_birth CHECK (((birth_date >= '1930-01-01'::date) AND (birth_date <= (CURRENT_DATE - '14 years'::interval)))),
    CONSTRAINT ck_client_email CHECK ((email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text)),
    CONSTRAINT ck_client_phone CHECK ((phone ~ '^\+?[0-9]{10,15}$'::text)),
    CONSTRAINT ck_client_tier CHECK ((membership_tier = ANY (ARRAY['basic'::text, 'standard'::text, 'vip'::text])))
);

CREATE TABLE workout_class (
    class_id       bigint GENERATED ALWAYS AS IDENTITY,
    hall_id        bigint NOT NULL,
    trainer_id     bigint NOT NULL,
    title          text NOT NULL,
    discipline     text NOT NULL,
    difficulty     text NOT NULL,
    period         tstzrange NOT NULL,
    capacity_limit smallint NOT NULL,
    status         text DEFAULT 'scheduled'::text NOT NULL,
    CONSTRAINT workout_class_pkey PRIMARY KEY (class_id),
    CONSTRAINT fk_workout_class_hall FOREIGN KEY (hall_id) REFERENCES hall(hall_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_workout_class_trainer FOREIGN KEY (trainer_id) REFERENCES trainer(trainer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ex_workout_class_hall_overlap EXCLUDE USING gist (hall_id WITH =, period WITH &&) WHERE ((status <> 'cancelled'::text)),
    CONSTRAINT ck_workout_class_capacity CHECK (((capacity_limit >= 1) AND (capacity_limit <= 200))),
    CONSTRAINT ck_workout_class_difficulty CHECK ((difficulty = ANY (ARRAY['beginner'::text, 'intermediate'::text, 'advanced'::text]))),
    CONSTRAINT ck_workout_class_period CHECK (((NOT isempty(period)) AND lower_inc(period) AND (NOT upper_inc(period)))),
    CONSTRAINT ck_workout_class_status CHECK ((status = ANY (ARRAY['scheduled'::text, 'completed'::text, 'cancelled'::text])))
);

CREATE TABLE enrollment (
    class_id          bigint NOT NULL,
    client_id         bigint NOT NULL,
    enrolled_at       timestamp with time zone DEFAULT now() NOT NULL,
    attendance_status text DEFAULT 'registered'::text NOT NULL,
    rating            smallint,
    CONSTRAINT pk_enrollment PRIMARY KEY (class_id, client_id),
    CONSTRAINT fk_enrollment_class FOREIGN KEY (class_id) REFERENCES workout_class(class_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_enrollment_client FOREIGN KEY (client_id) REFERENCES client(client_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_enrollment_attendance CHECK ((attendance_status = ANY (ARRAY['registered'::text, 'attended'::text, 'no_show'::text, 'cancelled'::text]))),
    CONSTRAINT ck_enrollment_rating CHECK (((rating IS NULL) OR ((rating >= 1) AND (rating <= 5))))
);

-- ---------------------------------------------------------------------
-- Индексы
-- ---------------------------------------------------------------------

CREATE INDEX ix_enrollment_attendance_rating ON enrollment USING btree (attendance_status, rating) WHERE (attendance_status = 'attended'::text);
CREATE INDEX ix_enrollment_client_id ON enrollment USING btree (client_id);
CREATE INDEX ix_workout_class_hall_id ON workout_class USING btree (hall_id);
CREATE INDEX ix_workout_class_scheduled_period ON workout_class USING gist (period) WHERE (status = 'scheduled'::text);
CREATE INDEX ix_workout_class_trainer_id ON workout_class USING btree (trainer_id);

-- ---------------------------------------------------------------------
-- Данные
-- ---------------------------------------------------------------------

INSERT INTO hall (hall_id, code, title, floor, area_sqm, max_capacity) OVERRIDING SYSTEM VALUE VALUES
  (1, 'H-101', 'Main Cardio Arena', 1, 240.00, 35),
  (2, 'H-102', 'Cycling Studio', 1, 110.50, 22),
  (3, 'H-103', 'Functional Cross Zone', 1, 185.00, 25),
  (4, 'H-201', 'Zen Yoga Loft', 2, 130.00, 20),
  (5, 'H-202', 'Pilates & Stretch Room', 2, 95.00, 16),
  (6, 'H-203', 'Dance & Rhythm Hall', 2, 160.00, 30),
  (7, 'H-301', 'Martial Arts Dojo', 3, 175.50, 24),
  (8, 'H-302', 'Core & Balance Studio', 3, 80.00, 14),
  (9, 'H-303', 'VIP Small Group Suite', 3, 65.00, 8);

INSERT INTO trainer (trainer_id, full_name, email, specialization, hourly_rate, hired_at, is_active) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Alexey Gromov', 'a.gromov@fitclub.local', 'CrossFit', 2800.00, '2021-03-15', true),
  (2, 'Elena Sokolova', 'e.sokolova@fitclub.local', 'Yoga', 2400.00, '2020-09-01', true),
  (3, 'Dmitry Volkov', 'd.volkov@fitclub.local', 'Cycling', 2500.00, '2022-01-10', true),
  (4, 'Marina Morozova', 'm.morozova@fitclub.local', 'Pilates', 2300.00, '2021-11-20', true),
  (5, 'Sergey Lebedev', 's.lebedev@fitclub.local', 'Boxing', 3000.00, '2019-05-14', true),
  (6, 'Anna Kozlova', 'a.kozlova@fitclub.local', 'Dance', 2200.00, '2023-02-01', true),
  (7, 'Maxim Novikov', 'm.novikov@fitclub.local', 'Functional', 2600.00, '2022-06-18', true),
  (8, 'Olga Pavlova', 'o.pavlova@fitclub.local', 'Stretching', 2100.00, '2023-08-12', true),
  (9, 'Igor Stepanov', 'i.stepanov@fitclub.local', 'Martial Arts', 3200.00, '2018-10-05', true),
  (10, 'Natalia Orlova', 'n.orlova@fitclub.local', 'Yoga', 2450.00, '2022-04-22', true),
  (11, 'Pavel Andreev', 'p.andreev@fitclub.local', 'Cycling', 2350.00, '2024-01-15', true),
  (12, 'Victoria Zaitseva', 'v.zaitseva@fitclub.local', 'Pilates', 2250.00, '2023-05-30', true),
  (13, 'Roman Belyaev', 'r.belyaev@fitclub.local', 'CrossFit', 2750.00, '2021-07-19', false),
  (14, 'Tatiana Kiseleva', 't.kiseleva@fitclub.local', 'Dance', 2150.00, '2020-12-03', false),
  (15, 'Kirill Makarov', 'k.makarov@fitclub.local', 'Core', 2000.00, '2024-09-01', true);

INSERT INTO client (client_id, full_name, email, phone, birth_date, membership_tier, joined_at) OVERRIDING SYSTEM VALUE VALUES
  (1, 'Ivan Petrov', 'ivan.petrov@mail.local', '+79001112201', '1995-04-12', 'vip', '2023-01-15'),
  (2, 'Maria Smirnova', 'maria.smirnova@mail.local', '+79001112202', '1998-08-23', 'standard', '2023-03-10'),
  (3, 'Artem Kuznetsov', 'artem.kuznetsov@mail.local', '+79001112203', '1991-12-05', 'vip', '2022-11-01'),
  (4, 'Daria Popova', 'daria.popova@mail.local', '+79001112204', '2000-02-19', 'basic', '2024-02-14'),
  (5, 'Nikita Vasiliev', 'nikita.vasiliev@mail.local', '+79001112205', '1993-07-30', 'standard', '2023-06-20'),
  (6, 'Ekaterina Petrova', 'ekaterina.p@mail.local', '+79001112206', '1997-11-11', 'vip', '2022-09-05'),
  (7, 'Andrey Sokolov', 'andrey.sokolov@mail.local', '+79001112207', '1988-03-25', 'standard', '2023-08-18'),
  (8, 'Alina Mikhailova', 'alina.m@mail.local', '+79001112208', '2001-06-14', 'basic', '2024-05-01'),
  (9, 'Denis Fedorov', 'denis.fedorov@mail.local', '+79001112209', '1994-09-09', 'standard', '2023-10-12'),
  (10, 'Svetlana Morozova', 'svetlana.m@mail.local', '+79001112210', '1990-01-28', 'vip', '2022-05-19'),
  (11, 'Egor Volkov', 'egor.volkov@mail.local', '+79001112211', '1999-05-03', 'basic', '2024-07-22'),
  (12, 'Polina Alexeeva', 'polina.a@mail.local', '+79001112212', '1996-10-17', 'standard', '2023-12-01'),
  (13, 'Mikhail Lebedev', 'mikhail.l@mail.local', '+79001112213', '1985-12-30', 'vip', '2021-08-14'),
  (14, 'Ksenia Semenova', 'ksenia.s@mail.local', '+79001112214', '2002-04-08', 'basic', '2024-09-10'),
  (15, 'Vladimir Egorov', 'vladimir.e@mail.local', '+79001112215', '1992-08-19', 'standard', '2023-04-27'),
  (16, 'Yulia Nikolaeva', 'yulia.n@mail.local', '+79001112216', '1997-03-02', 'basic', '2024-11-03');

INSERT INTO workout_class (class_id, hall_id, trainer_id, title, discipline, difficulty, period, capacity_limit, status) OVERRIDING SYSTEM VALUE VALUES
  (1, 1, 1, 'Morning CrossFit WOD', 'CrossFit', 'advanced', tstzrange('2026-11-10 09:00:00+03', '2026-11-10 10:00:00+03', '[)'), 20, 'completed'),
  (2, 2, 3, 'Power Spin Sprint', 'Cycling', 'intermediate', tstzrange('2026-11-10 10:30:00+03', '2026-11-10 11:30:00+03', '[)'), 18, 'completed'),
  (3, 4, 2, 'Hatha Yoga Flow', 'Yoga', 'beginner', tstzrange('2026-11-10 12:00:00+03', '2026-11-10 13:15:00+03', '[)'), 16, 'completed'),
  (4, 5, 4, 'Classical Mat Pilates', 'Pilates', 'beginner', tstzrange('2026-11-11 10:00:00+03', '2026-11-11 11:00:00+03', '[)'), 14, 'completed'),
  (5, 7, 5, 'Heavy Bag Boxing', 'Boxing', 'intermediate', tstzrange('2026-11-11 18:00:00+03', '2026-11-11 19:30:00+03', '[)'), 16, 'completed'),
  (6, 6, 6, 'Latina Cardio Dance', 'Dance', 'beginner', tstzrange('2026-11-12 19:00:00+03', '2026-11-12 20:00:00+03', '[)'), 25, 'completed'),
  (7, 3, 7, 'Full Body Functional', 'Functional', 'intermediate', tstzrange('2026-11-13 18:30:00+03', '2026-11-13 19:30:00+03', '[)'), 20, 'completed'),
  (8, 5, 8, 'Evening Deep Stretch', 'Stretching', 'beginner', tstzrange('2026-11-14 20:00:00+03', '2026-11-14 21:00:00+03', '[)'), 15, 'completed'),
  (9, 4, 10, 'Vinyasa Balance', 'Yoga', 'intermediate', tstzrange('2026-11-15 11:00:00+03', '2026-11-15 12:15:00+03', '[)'), 16, 'completed'),
  (10, 1, 1, 'Extreme Metcon', 'CrossFit', 'advanced', tstzrange('2026-11-16 10:00:00+03', '2026-11-16 11:00:00+03', '[)'), 18, 'cancelled'),
  (11, 2, 11, 'Endurance Ride 60', 'Cycling', 'advanced', tstzrange('2026-12-10 18:00:00+03', '2026-12-10 19:00:00+03', '[)'), 20, 'scheduled'),
  (12, 4, 2, 'Sunrise Yoga', 'Yoga', 'beginner', tstzrange('2026-12-11 08:30:00+03', '2026-12-11 09:30:00+03', '[)'), 16, 'scheduled'),
  (13, 7, 9, 'Kickboxing Fundamentals', 'Martial Arts', 'beginner', tstzrange('2026-12-11 19:00:00+03', '2026-12-11 20:30:00+03', '[)'), 18, 'scheduled'),
  (14, 8, 15, 'Core & Posture Lab', 'Core', 'beginner', tstzrange('2026-12-12 12:00:00+03', '2026-12-12 13:00:00+03', '[)'), 12, 'scheduled');

INSERT INTO enrollment (class_id, client_id, enrolled_at, attendance_status, rating) VALUES
  (1, 1, '2026-11-08 14:00:00+03', 'attended', 5),
  (1, 3, '2026-11-08 15:20:00+03', 'attended', 5),
  (1, 5, '2026-11-09 09:10:00+03', 'no_show', NULL),
  (1, 7, '2026-11-09 11:45:00+03', 'attended', 4),
  (2, 1, '2026-11-08 14:05:00+03', 'attended', 4),
  (2, 2, '2026-11-09 12:00:00+03', 'attended', 5),
  (2, 6, '2026-11-09 16:30:00+03', 'attended', NULL),
  (2, 9, '2026-11-10 08:00:00+03', 'no_show', NULL),
  (3, 2, '2026-11-08 18:10:00+03', 'attended', 5),
  (3, 4, '2026-11-09 10:15:00+03', 'attended', 5),
  (3, 8, '2026-11-09 19:00:00+03', 'attended', 4),
  (3, 10, '2026-11-10 09:30:00+03', 'attended', 5),
  (4, 4, '2026-11-10 11:00:00+03', 'attended', 4),
  (4, 12, '2026-11-10 14:20:00+03', 'attended', 5),
  (4, 14, '2026-11-11 08:15:00+03', 'no_show', NULL),
  (5, 3, '2026-11-10 13:00:00+03', 'attended', 5),
  (5, 7, '2026-11-10 17:40:00+03', 'attended', 5),
  (5, 13, '2026-11-11 12:10:00+03', 'attended', 4),
  (6, 6, '2026-11-11 10:00:00+03', 'attended', 5),
  (6, 8, '2026-11-11 15:50:00+03', 'attended', 5),
  (6, 11, '2026-11-12 11:30:00+03', 'no_show', NULL),
  (7, 1, '2026-11-12 09:00:00+03', 'attended', 5),
  (7, 5, '2026-11-12 14:15:00+03', 'attended', 3),
  (8, 10, '2026-11-13 16:00:00+03', 'attended', 5),
  (9, 2, '2026-11-14 12:30:00+03', 'attended', 5),
  (11, 1, '2026-12-05 10:00:00+03', 'registered', NULL),
  (11, 3, '2026-12-05 11:20:00+03', 'registered', NULL),
  (12, 10, '2026-12-06 09:45:00+03', 'registered', NULL);

-- ---------------------------------------------------------------------
-- Счётчики идентификаторов
-- ---------------------------------------------------------------------

SELECT setval(pg_get_serial_sequence('hall', 'hall_id'), (SELECT max(hall_id) FROM hall), true) AS hall_seq,
       setval(pg_get_serial_sequence('trainer', 'trainer_id'), (SELECT max(trainer_id) FROM trainer), true) AS trainer_seq,
       setval(pg_get_serial_sequence('client', 'client_id'), (SELECT max(client_id) FROM client), true) AS client_seq,
       setval(pg_get_serial_sequence('workout_class', 'class_id'), (SELECT max(class_id) FROM workout_class), true) AS class_seq;

COMMIT;