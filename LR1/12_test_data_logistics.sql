SET ROLE app_owner;

BEGIN;

-- 1. Справочник уровней чувствительности
INSERT INTO ref.cargo_sensitivity
    (sensitivity_code, sensitivity_name, description)
VALUES
    ('PUBLIC',       'Публичный',       'Информация, допустимая к открытому распространению.'),
    ('INTERNAL',     'Внутренний',      'Служебная информация логистической компании.'),
    ('CONFIDENTIAL', 'Конфиденциальный','Информация ограниченного доступа.'),
    ('RESTRICTED',   'Строго ограниченный','Персональные и финансовые сведения.')
ON CONFLICT (sensitivity_code) DO NOTHING;

-- 2. Справочник статусов маршрутов
INSERT INTO ref.route_status
    (status_code, status_name, description)
VALUES
    ('PLANNED',    'Запланирован', 'Маршрут создан и ожидает отправления.'),
    ('IN_TRANSIT', 'В пути',       'Перевозка выполняется.'),
    ('COMPLETED',  'Завершён',     'Перевозка успешно завершена.'),
    ('CANCELLED',  'Отменён',      'Маршрут отменён.')
ON CONFLICT (status_code) DO NOTHING;

-- 3. Учётные записи сотрудников (10 строк)
INSERT INTO app.user_account
    (username, password_hash, full_name, email, phone, job_title, account_status)
VALUES
    ('ivanov',   'DEMO_HASH_NOT_FOR_AUTH_01', 'Иванов Иван Иванович',       'ivanov@example.test',   '+7-900-100-00-01', 'Директор',              'active'),
    ('petrova',  'DEMO_HASH_NOT_FOR_AUTH_02', 'Петрова Анна Сергеевна',     'petrova@example.test',  '+7-900-100-00-02', 'Логист',                 'active'),
    ('sidorov',  'DEMO_HASH_NOT_FOR_AUTH_03', 'Сидоров Алексей Петрович',   'sidorov@example.test',  '+7-900-100-00-03', 'Диспетчер',              'active'),
    ('smirnova', 'DEMO_HASH_NOT_FOR_AUTH_04', 'Смирнова Елена Викторовна',  'smirnova@example.test', '+7-900-100-00-04', 'Менеджер по работе с клиентами', 'active'),
    ('volkov',   'DEMO_HASH_NOT_FOR_AUTH_05', 'Волков Дмитрий Андреевич',   'volkov@example.test',   '+7-900-100-00-05', 'Водитель-координатор',   'active'),
    ('kozlova',  'DEMO_HASH_NOT_FOR_AUTH_06', 'Козлова Мария Олеговна',     'kozlova@example.test',  '+7-900-100-00-06', 'Логист',                 'active'),
    ('novikov',  'DEMO_HASH_NOT_FOR_AUTH_07', 'Новиков Павел Игоревич',     'novikov@example.test',  '+7-900-100-00-07', 'Специалист по грузам',   'active'),
    ('lebedeva', 'DEMO_HASH_NOT_FOR_AUTH_08', 'Лебедева Ольга Николаевна',  'lebedeva@example.test', '+7-900-100-00-08', 'Бухгалтер',              'active'),
    ('morozov',  'DEMO_HASH_NOT_FOR_AUTH_09', 'Морозов Сергей Евгеньевич',  'morozov@example.test',  '+7-900-100-00-09', 'Диспетчер',              'active'),
    ('egorova',  'DEMO_HASH_NOT_FOR_AUTH_10', 'Егорова Наталья Павловна',   'egorova@example.test',  '+7-900-100-00-10', 'Менеджер',               'active')
ON CONFLICT (username) DO NOTHING;

-- 4. Клиенты (10 строк)
INSERT INTO app.client
    (company_name, contact_person, email, phone, legal_address, tax_identifier)
VALUES
    ('ООО Альфа-Транс',       'Андрей Кузнецов', 'alpha@example.test',   '+7-913-200-00-01', 'г. Новосибирск, ул. Логистическая, 1', 'TEST-TAX-0001'),
    ('ООО Вектор',            'Мария Орлова',    'vector@example.test',  '+7-913-200-00-02', 'г. Новосибирск, ул. Транспортная, 2', 'TEST-TAX-0002'),
    ('АО СибирьКарго',        'Илья Фомин',      'sibir@example.test',   '+7-913-200-00-03', 'г. Омск, ул. Центральная, 3',         'TEST-TAX-0003'),
    ('ООО Магистраль',        'Елена Белова',    'magistral@example.test','+7-913-200-00-04','г. Томск, ул. Промышленная, 4',       'TEST-TAX-0004'),
    ('ООО ВостокСнаб',        'Павел Громов',    'vostok@example.test',  '+7-913-200-00-05', 'г. Красноярск, ул. Складская, 5',     'TEST-TAX-0005'),
    ('ООО СеверТрейд',        'Ольга Миронова',  'north@example.test',   '+7-913-200-00-06', 'г. Кемерово, ул. Заводская, 6',       'TEST-TAX-0006'),
    ('АО РегионПоставка',     'Денис Соколов',   'region@example.test',  '+7-913-200-00-07', 'г. Барнаул, ул. Рабочая, 7',           'TEST-TAX-0007'),
    ('ООО ГрузКомплект',      'Ирина Волкова',   'cargo@example.test',   '+7-913-200-00-08', 'г. Новосибирск, ул. Деловая, 8',      'TEST-TAX-0008'),
    ('ООО ТехноИмпорт',       'Роман Захаров',   'techno@example.test',  '+7-913-200-00-09', 'г. Иркутск, ул. Индустриальная, 9',   'TEST-TAX-0009'),
    ('ООО УралЛогистика',     'Светлана Павлова','ural@example.test',    '+7-913-200-00-10', 'г. Екатеринбург, ул. Путевая, 10',   'TEST-TAX-0010')
ON CONFLICT (tax_identifier) DO NOTHING;

-- 5. Маршруты (10 строк). Для каждого маршрута назначен сотрудник-создатель.
INSERT INTO app.route
    (route_code, origin, destination, planned_departure, planned_arrival, status_id, created_by)
SELECT
    v.route_code,
    v.origin,
    v.destination,
    v.departure_at::timestamptz,
    v.arrival_at::timestamptz,
    rs.status_id,
    ua.user_id
FROM (VALUES
    ('R-TEST-001', 'Новосибирск', 'Омск',          '2026-12-10 08:00:00+07', '2026-12-10 18:00:00+07', 'PLANNED',    'ivanov'),
    ('R-TEST-002', 'Новосибирск', 'Томск',         '2026-12-11 07:00:00+07', '2026-12-11 13:00:00+07', 'IN_TRANSIT', 'petrova'),
    ('R-TEST-003', 'Омск',        'Красноярск',    '2026-12-12 06:00:00+07', '2026-12-13 06:00:00+07', 'PLANNED',    'sidorov'),
    ('R-TEST-004', 'Томск',       'Кемерово',      '2026-12-13 09:00:00+07', '2026-12-13 15:00:00+07', 'COMPLETED',  'smirnova'),
    ('R-TEST-005', 'Барнаул',    'Новосибирск',   '2026-12-14 08:00:00+07', '2026-12-14 14:00:00+07', 'PLANNED',    'volkov'),
    ('R-TEST-006', 'Красноярск', 'Иркутск',       '2026-12-15 05:00:00+07', '2026-12-16 05:00:00+07', 'IN_TRANSIT', 'kozlova'),
    ('R-TEST-007', 'Кемерово',   'Омск',          '2026-12-16 07:00:00+07', '2026-12-17 01:00:00+07', 'PLANNED',    'novikov'),
    ('R-TEST-008', 'Иркутск',    'Томск',         '2026-12-17 06:00:00+07', '2026-12-18 02:00:00+07', 'CANCELLED',  'lebedeva'),
    ('R-TEST-009', 'Омск',       'Барнаул',       '2026-12-18 08:00:00+07', '2026-12-18 17:00:00+07', 'PLANNED',    'morozov'),
    ('R-TEST-010', 'Новосибирск','Екатеринбург',  '2026-12-19 04:00:00+07', '2026-12-20 04:00:00+07', 'PLANNED',    'egorova')
) AS v(route_code, origin, destination, departure_at, arrival_at, status_code, username)
JOIN ref.route_status AS rs ON rs.status_code = v.status_code
JOIN app.user_account AS ua ON ua.username = v.username
ON CONFLICT (route_code) DO NOTHING;

-- 6. Грузы (10 строк), связанные с клиентами, маршрутами и уровнями чувствительности.
INSERT INTO app.cargo
    (cargo_code, cargo_name, description, weight, declared_value, client_id, route_id, sensitivity_id)
SELECT
    v.cargo_code,
    v.cargo_name,
    v.description,
    v.weight,
    v.declared_value,
    c.client_id,
    r.route_id,
    s.sensitivity_id
FROM (VALUES
    ('C-TEST-001', 'Электронное оборудование', 'Партия офисной электроники',       850.000::numeric, 1250000.00::numeric, 'TEST-TAX-0001', 'R-TEST-001', 'CONFIDENTIAL'),
    ('C-TEST-002', 'Медицинские расходные материалы', 'Упакованные медицинские изделия', 420.500::numeric, 780000.00::numeric, 'TEST-TAX-0002', 'R-TEST-002', 'RESTRICTED'),
    ('C-TEST-003', 'Строительные материалы', 'Паллеты со строительными материалами', 5200.000::numeric, 340000.00::numeric, 'TEST-TAX-0003', 'R-TEST-003', 'INTERNAL'),
    ('C-TEST-004', 'Продукты длительного хранения', 'Коробки с упакованными продуктами', 1100.000::numeric, 215000.00::numeric, 'TEST-TAX-0004', 'R-TEST-004', 'PUBLIC'),
    ('C-TEST-005', 'Автозапчасти', 'Комплект запасных частей',                    760.250::numeric, 490000.00::numeric, 'TEST-TAX-0005', 'R-TEST-005', 'CONFIDENTIAL'),
    ('C-TEST-006', 'Промышленное оборудование', 'Узлы промышленного оборудования', 3100.000::numeric, 2150000.00::numeric, 'TEST-TAX-0006', 'R-TEST-006', 'RESTRICTED'),
    ('C-TEST-007', 'Текстильная продукция', 'Текстиль в транспортной упаковке',     640.000::numeric, 180000.00::numeric, 'TEST-TAX-0007', 'R-TEST-007', 'INTERNAL'),
    ('C-TEST-008', 'Компьютерная техника', 'Партия компьютерной техники',           930.000::numeric, 1680000.00::numeric, 'TEST-TAX-0008', 'R-TEST-008', 'CONFIDENTIAL'),
    ('C-TEST-009', 'Хозяйственные товары', 'Смешанная партия хозяйственных товаров', 1250.000::numeric, 275000.00::numeric, 'TEST-TAX-0009', 'R-TEST-009', 'PUBLIC'),
    ('C-TEST-010', 'Лабораторное оборудование', 'Точное измерительное оборудование', 385.750::numeric, 3200000.00::numeric, 'TEST-TAX-0010', 'R-TEST-010', 'RESTRICTED')
) AS v(cargo_code, cargo_name, description, weight, declared_value, tax_identifier, route_code, sensitivity_code)
JOIN app.client AS c ON c.tax_identifier = v.tax_identifier
JOIN app.route AS r ON r.route_code = v.route_code
JOIN ref.cargo_sensitivity AS s ON s.sensitivity_code = v.sensitivity_code
ON CONFLICT (cargo_code) DO NOTHING;

-- 7. Назначения доступа сотрудников к маршрутам (10 строк, M:N).
INSERT INTO app.route_access
    (user_id, route_id, access_level, granted_by)
SELECT
    ua.user_id,
    r.route_id,
    v.access_level,
    grantor.user_id
FROM (VALUES
    ('ivanov',   'R-TEST-001', 'manage', 'ivanov'),
    ('petrova',  'R-TEST-002', 'write',  'ivanov'),
    ('sidorov',  'R-TEST-003', 'read',   'petrova'),
    ('smirnova', 'R-TEST-004', 'write',  'ivanov'),
    ('volkov',   'R-TEST-005', 'read',   'sidorov'),
    ('kozlova',  'R-TEST-006', 'manage', 'ivanov'),
    ('novikov',  'R-TEST-007', 'write',  'kozlova'),
    ('lebedeva', 'R-TEST-008', 'read',   'ivanov'),
    ('morozov',  'R-TEST-009', 'write',  'sidorov'),
    ('egorova',  'R-TEST-010', 'manage', 'ivanov')
) AS v(username, route_code, access_level, grantor_username)
JOIN app.user_account AS ua ON ua.username = v.username
JOIN app.route AS r ON r.route_code = v.route_code
JOIN app.user_account AS grantor ON grantor.username = v.grantor_username
ON CONFLICT (user_id, route_id) DO NOTHING;

-- 8. Промежуточные записи импорта (10 строк).
INSERT INTO stg.cargo_import
    (source_file, cargo_code, cargo_name, client_identifier, route_code,
     weight, imported_by, processing_status, error_message)
SELECT
    v.source_file, v.cargo_code, v.cargo_name, v.client_identifier, v.route_code,
    v.weight, session_user, v.processing_status, v.error_message
FROM (VALUES
    ('cargo_batch_2026_01.csv', 'IMP-001', 'Тестовый груз 001', 'TEST-TAX-0001', 'R-TEST-001', 100.000::numeric, 'processed', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-002', 'Тестовый груз 002', 'TEST-TAX-0002', 'R-TEST-002', 200.000::numeric, 'processed', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-003', 'Тестовый груз 003', 'TEST-TAX-0003', 'R-TEST-003', 300.000::numeric, 'new', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-004', 'Тестовый груз 004', 'TEST-TAX-0004', 'R-TEST-004', 400.000::numeric, 'new', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-005', 'Тестовый груз 005', 'TEST-TAX-0005', 'R-TEST-005', 500.000::numeric, 'processed', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-006', 'Тестовый груз 006', 'TEST-TAX-0006', 'R-TEST-006', 600.000::numeric, 'new', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-007', 'Тестовый груз 007', 'TEST-TAX-0007', 'R-TEST-007', 700.000::numeric, 'error', 'Демонстрационная ошибка проверки записи.'),
    ('cargo_batch_2026_01.csv', 'IMP-008', 'Тестовый груз 008', 'TEST-TAX-0008', 'R-TEST-008', 800.000::numeric, 'processed', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-009', 'Тестовый груз 009', 'TEST-TAX-0009', 'R-TEST-009', 900.000::numeric, 'new', NULL::text),
    ('cargo_batch_2026_01.csv', 'IMP-010', 'Тестовый груз 010', 'TEST-TAX-0010', 'R-TEST-010', 1000.000::numeric, 'processed', NULL::text)
) AS v(source_file, cargo_code, cargo_name, client_identifier, route_code,
       weight, processing_status, error_message)
WHERE NOT EXISTS (
    SELECT 1
    FROM stg.cargo_import AS existing
    WHERE existing.cargo_code = v.cargo_code
);

COMMIT;

RESET ROLE;


SELECT 'app.user_account' AS table_name, COUNT(*) AS row_count
FROM app.user_account
WHERE username IN ('ivanov','petrova','sidorov','smirnova','volkov',
                   'kozlova','novikov','lebedeva','morozov','egorova')
UNION ALL
SELECT 'app.client', COUNT(*)
FROM app.client
WHERE tax_identifier BETWEEN 'TEST-TAX-0001' AND 'TEST-TAX-0010'
UNION ALL
SELECT 'app.route', COUNT(*)
FROM app.route
WHERE route_code BETWEEN 'R-TEST-001' AND 'R-TEST-010'
UNION ALL
SELECT 'app.cargo', COUNT(*)
FROM app.cargo
WHERE cargo_code BETWEEN 'C-TEST-001' AND 'C-TEST-010'
UNION ALL
SELECT 'app.route_access', COUNT(*)
FROM app.route_access AS ra
JOIN app.route AS r ON r.route_id = ra.route_id
WHERE r.route_code BETWEEN 'R-TEST-001' AND 'R-TEST-010'
UNION ALL
SELECT 'stg.cargo_import', COUNT(*)
FROM stg.cargo_import
WHERE cargo_code BETWEEN 'IMP-001' AND 'IMP-010'
ORDER BY table_name;

-- Дополнительная проверка внешних ключей и связей:
SELECT
    c.cargo_code,
    cl.company_name,
    r.route_code,
    cs.sensitivity_name
FROM app.cargo AS c
JOIN app.client AS cl ON cl.client_id = c.client_id
JOIN app.route AS r ON r.route_id = c.route_id
JOIN ref.cargo_sensitivity AS cs ON cs.sensitivity_id = c.sensitivity_id
WHERE c.cargo_code BETWEEN 'C-TEST-001' AND 'C-TEST-010'
ORDER BY c.cargo_code;
