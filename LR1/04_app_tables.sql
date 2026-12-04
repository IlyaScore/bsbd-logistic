-- Основные таблицы

SET ROLE app_owner;

BEGIN;

-- Учётные записи сотрудников
CREATE TABLE app.user_account (
    user_id BIGINT GENERATED ALWAYS AS IDENTITY,
    username VARCHAR(50) NOT NULL,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NOT NULL,
    phone VARCHAR(30),
    job_title VARCHAR(100),
    account_status VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_user_account PRIMARY KEY (user_id),

    CONSTRAINT uq_user_account_username UNIQUE (username),

    CONSTRAINT uq_user_account_email UNIQUE (email),

    CONSTRAINT chk_user_account_status CHECK (account_status IN ('active', 'blocked', 'disabled'))
);

COMMENT ON TABLE app.user_account IS 'Учётные записи сотрудников логистической компании.';

COMMENT ON COLUMN app.user_account.user_id IS 'Уникальный идентификатор сотрудника.';

COMMENT ON COLUMN app.user_account.username IS 'Логин сотрудника в приложении.';

COMMENT ON COLUMN app.user_account.password_hash IS 'Криптографический хеш пароля приложения.';

COMMENT ON COLUMN app.user_account.full_name IS 'Фамилия, имя и отчество сотрудника.';

COMMENT ON COLUMN app.user_account.email IS 'Рабочий адрес электронной почты.';

COMMENT ON COLUMN app.user_account.phone IS 'Рабочий контактный телефон.';

COMMENT ON COLUMN app.user_account.job_title IS 'Должность сотрудника.';

COMMENT ON COLUMN app.user_account.account_status IS 'Состояние учётной записи сотрудника.';

COMMENT ON COLUMN app.user_account.created_at IS 'Дата и время создания учётной записи.';


-- Клиенты
CREATE TABLE app.client (
    client_id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_name VARCHAR(200) NOT NULL,
    contact_person VARCHAR(200),
    email VARCHAR(254),
    phone VARCHAR(30),
    legal_address TEXT,
    tax_identifier VARCHAR(30),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_client PRIMARY KEY (client_id),

    CONSTRAINT uq_client_tax_identifier UNIQUE (tax_identifier)
);

COMMENT ON TABLE app.client IS 'Клиенты логистической компании и их контактная информация.';

COMMENT ON COLUMN app.client.client_id IS 'Уникальный идентификатор клиента.';

COMMENT ON COLUMN app.client.company_name IS 'Наименование организации-клиента.';

COMMENT ON COLUMN app.client.contact_person IS 'Контактное лицо клиента.';

COMMENT ON COLUMN app.client.email IS 'Адрес электронной почты клиента.';

COMMENT ON COLUMN app.client.phone IS 'Контактный телефон клиента.';

COMMENT ON COLUMN app.client.legal_address IS 'Юридический адрес клиента.';

COMMENT ON COLUMN app.client.tax_identifier IS 'Налоговый идентификатор клиента; чувствительные данные.';

COMMENT ON COLUMN app.client.created_at IS 'Дата и время регистрации клиента.';


-- Маршруты
CREATE TABLE app.route (
    route_id BIGINT GENERATED ALWAYS AS IDENTITY,
    route_code VARCHAR(50) NOT NULL,
    origin VARCHAR(200) NOT NULL,
    destination VARCHAR(200) NOT NULL,
    planned_departure TIMESTAMPTZ,
    planned_arrival TIMESTAMPTZ,
    status_id SMALLINT NOT NULL,
    created_by BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_route PRIMARY KEY (route_id),

    CONSTRAINT uq_route_code UNIQUE (route_code),

    CONSTRAINT fk_route_status FOREIGN KEY (status_id)
        REFERENCES ref.route_status (status_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,

    CONSTRAINT fk_route_creator FOREIGN KEY (created_by)
        REFERENCES app.user_account (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,

    CONSTRAINT chk_route_locations CHECK (origin <> destination),

    CONSTRAINT chk_route_dates
        CHECK (planned_arrival IS NULL
            OR planned_departure IS NULL
            OR planned_arrival > planned_departure)
);

COMMENT ON TABLE app.route IS 'Маршруты перевозки грузов.';

COMMENT ON COLUMN app.route.route_id IS 'Уникальный идентификатор маршрута.';

COMMENT ON COLUMN app.route.route_code IS 'Уникальный код маршрута.';

COMMENT ON COLUMN app.route.origin IS 'Пункт отправления.';

COMMENT ON COLUMN app.route.destination IS 'Пункт назначения.';

COMMENT ON COLUMN app.route.planned_departure IS 'Планируемое время отправления.';

COMMENT ON COLUMN app.route.planned_arrival IS 'Планируемое время прибытия.';

COMMENT ON COLUMN app.route.status_id IS 'Текущий статус маршрута.';

COMMENT ON COLUMN app.route.created_by IS 'Сотрудник, создавший маршрут.';

COMMENT ON COLUMN app.route.created_at IS 'Дата и время создания маршрута.';


-- Грузы
CREATE TABLE app.cargo (
    cargo_id BIGINT GENERATED ALWAYS AS IDENTITY,
    cargo_code VARCHAR(50) NOT NULL,
    cargo_name VARCHAR(200) NOT NULL,
    description TEXT,
    weight NUMERIC(12, 3) NOT NULL,
    declared_value NUMERIC(14, 2),
    client_id BIGINT NOT NULL,
    route_id BIGINT NOT NULL,
    sensitivity_id SMALLINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_cargo PRIMARY KEY (cargo_id),

    CONSTRAINT uq_cargo_code UNIQUE (cargo_code),

    CONSTRAINT fk_cargo_client FOREIGN KEY (client_id)
        REFERENCES app.client (client_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,

    CONSTRAINT fk_cargo_route FOREIGN KEY (route_id)
        REFERENCES app.route (route_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,

    CONSTRAINT fk_cargo_sensitivity FOREIGN KEY (sensitivity_id)
        REFERENCES ref.cargo_sensitivity (sensitivity_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,

    CONSTRAINT chk_cargo_weight CHECK (weight > 0),

    CONSTRAINT chk_cargo_declared_value CHECK (declared_value IS NULL OR declared_value >= 0)
);

COMMENT ON TABLE app.cargo IS 'Грузы, сведения о перевозке и принадлежности клиентам.';

COMMENT ON COLUMN app.cargo.cargo_id IS 'Уникальный идентификатор груза.';

COMMENT ON COLUMN app.cargo.cargo_code IS 'Уникальный код груза.';

COMMENT ON COLUMN app.cargo.cargo_name IS 'Наименование груза.';

COMMENT ON COLUMN app.cargo.description IS 'Дополнительное описание груза.';

COMMENT ON COLUMN app.cargo.weight IS 'Масса груза в килограммах.';

COMMENT ON COLUMN app.cargo.declared_value IS 'Заявленная стоимость груза.';

COMMENT ON COLUMN app.cargo.client_id IS 'Клиент, которому принадлежит груз.';

COMMENT ON COLUMN app.cargo.route_id IS 'Маршрут перевозки груза.';

COMMENT ON COLUMN app.cargo.sensitivity_id IS 'Уровень чувствительности информации о грузе.';

COMMENT ON COLUMN app.cargo.created_at IS 'Дата и время регистрации груза.';


-- Связь M:N: сотрудники и маршруты
CREATE TABLE app.route_access (
    user_id BIGINT NOT NULL,
    route_id BIGINT NOT NULL,
    access_level VARCHAR(20) NOT NULL DEFAULT 'read',
    granted_by BIGINT NOT NULL,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_route_access PRIMARY KEY (user_id, route_id),

    CONSTRAINT fk_route_access_user FOREIGN KEY (user_id)
        REFERENCES app.user_account (user_id)
        ON UPDATE RESTRICT ON DELETE CASCADE,

    CONSTRAINT fk_route_access_route FOREIGN KEY (route_id)
        REFERENCES app.route (route_id)
        ON UPDATE RESTRICT ON DELETE CASCADE,

    CONSTRAINT fk_route_access_granted_by FOREIGN KEY (granted_by)
        REFERENCES app.user_account (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,

    CONSTRAINT chk_route_access_level CHECK (access_level IN ('read', 'write', 'manage'))
);

COMMENT ON TABLE app.route_access IS 'Связующая таблица M:N для назначения доступа сотрудников к маршрутам.';

COMMENT ON COLUMN app.route_access.user_id IS 'Сотрудник, которому предоставлен доступ.';

COMMENT ON COLUMN app.route_access.route_id IS 'Маршрут, к которому предоставлен доступ.';

COMMENT ON COLUMN app.route_access.access_level IS 'Уровень доступа сотрудника к маршруту.';

COMMENT ON COLUMN app.route_access.granted_by IS 'Сотрудник, предоставивший доступ.';

COMMENT ON COLUMN app.route_access.granted_at IS 'Дата и время предоставления доступа.';

COMMIT;

RESET ROLE;