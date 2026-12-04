-- Справочники логистической системы

SET ROLE app_owner;

BEGIN;

-- Уровни чувствительности грузов
CREATE TABLE ref.cargo_sensitivity (
    sensitivity_id SMALLINT GENERATED ALWAYS AS IDENTITY,
    sensitivity_code VARCHAR(30) NOT NULL,
    sensitivity_name VARCHAR(100) NOT NULL,
    description TEXT,

    CONSTRAINT pk_cargo_sensitivity PRIMARY KEY (sensitivity_id),

    CONSTRAINT uq_cargo_sensitivity_code UNIQUE (sensitivity_code),

    CONSTRAINT uq_cargo_sensitivity_name UNIQUE (sensitivity_name)
);

COMMENT ON TABLE ref.cargo_sensitivity IS 'Справочник уровней чувствительности информации о грузах.';

COMMENT ON COLUMN ref.cargo_sensitivity.sensitivity_id IS 'Уникальный идентификатор уровня чувствительности.';

COMMENT ON COLUMN ref.cargo_sensitivity.sensitivity_code IS 'Код уровня чувствительности.';

COMMENT ON COLUMN ref.cargo_sensitivity.sensitivity_name IS 'Наименование уровня чувствительности.';

COMMENT ON COLUMN ref.cargo_sensitivity.description IS 'Описание уровня чувствительности.';


-- Статусы маршрутов
CREATE TABLE ref.route_status (
    status_id SMALLINT GENERATED ALWAYS AS IDENTITY,
    status_code VARCHAR(30) NOT NULL,
    status_name VARCHAR(100) NOT NULL,
    description TEXT,

    CONSTRAINT pk_route_status PRIMARY KEY (status_id),

    CONSTRAINT uq_route_status_code UNIQUE (status_code),

    CONSTRAINT uq_route_status_name UNIQUE (status_name)
);

COMMENT ON TABLE ref.route_status IS 'Справочник статусов логистических маршрутов.';

COMMENT ON COLUMN ref.route_status.status_id IS 'Уникальный идентификатор статуса.';

COMMENT ON COLUMN ref.route_status.status_code IS 'Системный код статуса маршрута.';

COMMENT ON COLUMN ref.route_status.status_name IS 'Наименование статуса маршрута.';

COMMENT ON COLUMN ref.route_status.description IS 'Описание статуса маршрута.';

COMMIT;

RESET ROLE;