-- Промежуточные таблицы импорта

SET ROLE app_owner;

BEGIN;

CREATE TABLE stg.cargo_import (
    import_id BIGINT GENERATED ALWAYS AS IDENTITY,
    source_file VARCHAR(255) NOT NULL,
    cargo_code VARCHAR(50),
    cargo_name VARCHAR(200),
    client_identifier VARCHAR(30),
    route_code VARCHAR(50),
    weight NUMERIC(12, 3),
    imported_by VARCHAR(63) NOT NULL,
    imported_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processing_status VARCHAR(20) NOT NULL DEFAULT 'new',
    error_message TEXT,

    CONSTRAINT pk_cargo_import PRIMARY KEY (import_id),

    CONSTRAINT chk_cargo_import_weight CHECK (weight IS NULL OR weight > 0),

    CONSTRAINT chk_cargo_import_status CHECK (processing_status IN ('new', 'processed', 'error'))
);

COMMENT ON TABLE stg.cargo_import IS 'Промежуточное хранение данных о грузах перед загрузкой в основную систему.';

COMMENT ON COLUMN stg.cargo_import.import_id IS 'Уникальный идентификатор импортированной записи.';

COMMENT ON COLUMN stg.cargo_import.source_file IS 'Имя исходного файла импорта.';

COMMENT ON COLUMN stg.cargo_import.cargo_code IS 'Код груза из импортируемого файла.';

COMMENT ON COLUMN stg.cargo_import.cargo_name IS 'Наименование груза из импортируемого файла.';

COMMENT ON COLUMN stg.cargo_import.client_identifier IS 'Идентификатор клиента из импортируемого файла.';

COMMENT ON COLUMN stg.cargo_import.route_code IS 'Код маршрута из импортируемого файла.';

COMMENT ON COLUMN stg.cargo_import.weight IS 'Масса груза из импортируемого файла.';

COMMENT ON COLUMN stg.cargo_import.imported_by IS 'Пользователь PostgreSQL, выполнивший импорт.';

COMMENT ON COLUMN stg.cargo_import.imported_at IS 'Дата и время импорта записи.';

COMMENT ON COLUMN stg.cargo_import.processing_status IS 'Состояние обработки импортированной записи.';

COMMENT ON COLUMN stg.cargo_import.error_message IS 'Описание ошибки обработки, если она возникла.';

COMMIT;

RESET ROLE;