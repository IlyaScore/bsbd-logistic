-- Таблицы аудита

SET ROLE app_owner;

BEGIN;

-- Журнал подключений
CREATE TABLE audit.login_log (
    login_log_id BIGINT GENERATED ALWAYS AS IDENTITY,
    login_time TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    database_username VARCHAR(63) NOT NULL,
    client_ip INET,
    application_name TEXT,
    login_result VARCHAR(20) NOT NULL DEFAULT 'success',

    CONSTRAINT pk_login_log PRIMARY KEY (login_log_id),

    CONSTRAINT chk_login_log_result CHECK (login_result IN ('success', 'failure'))
);

COMMENT ON TABLE audit.login_log IS 'Журнал регистрации событий подключения к системе.';

COMMENT ON COLUMN audit.login_log.login_log_id IS 'Уникальный идентификатор события подключения.';

COMMENT ON COLUMN audit.login_log.login_time IS 'Дата и время события подключения.';

COMMENT ON COLUMN audit.login_log.database_username IS 'Имя пользователя PostgreSQL.';

COMMENT ON COLUMN audit.login_log.client_ip IS 'IP-адрес клиента, инициировавшего подключение.';

COMMENT ON COLUMN audit.login_log.application_name IS 'Наименование клиентского приложения.';

COMMENT ON COLUMN audit.login_log.login_result IS 'Результат попытки подключения.';


-- Журнал доступа к данным
CREATE TABLE audit.data_access_log (
    access_log_id BIGINT GENERATED ALWAYS AS IDENTITY,
    event_time TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    database_username VARCHAR(63) NOT NULL,
    application_username VARCHAR(50),
    operation VARCHAR(20) NOT NULL,
    schema_name VARCHAR(63) NOT NULL,
    table_name VARCHAR(63) NOT NULL,
    record_id TEXT,
    client_ip INET,

    CONSTRAINT pk_data_access_log PRIMARY KEY (access_log_id),

    CONSTRAINT chk_data_access_operation CHECK (operation IN ('SELECT', 'INSERT', 'UPDATE', 'DELETE'))
);

COMMENT ON TABLE audit.data_access_log IS 'Журнал регистрации операций доступа к данным.';

COMMENT ON COLUMN audit.data_access_log.access_log_id IS 'Уникальный идентификатор события аудита.';

COMMENT ON COLUMN audit.data_access_log.event_time IS 'Дата и время операции.';

COMMENT ON COLUMN audit.data_access_log.database_username IS 'Имя пользователя PostgreSQL, выполнившего операцию.';

COMMENT ON COLUMN audit.data_access_log.application_username IS 'Логин сотрудника в приложении, если он известен.';

COMMENT ON COLUMN audit.data_access_log.operation IS 'Тип операции над данными.';

COMMENT ON COLUMN audit.data_access_log.schema_name IS 'Имя схемы, в которой находится объект.';

COMMENT ON COLUMN audit.data_access_log.table_name IS 'Имя таблицы, к которой обращались.';

COMMENT ON COLUMN audit.data_access_log.record_id IS 'Идентификатор затронутой записи, если известен.';

COMMENT ON COLUMN audit.data_access_log.client_ip IS 'IP-адрес клиента.';

COMMIT;

RESET ROLE;