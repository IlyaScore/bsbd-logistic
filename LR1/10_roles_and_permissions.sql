-- роли и привилегии

BEGIN;

-- Логин-роли
CREATE ROLE login_reader       LOGIN NOINHERIT;
CREATE ROLE login_writer       LOGIN NOINHERIT;
CREATE ROLE login_auditor      LOGIN NOINHERIT;
CREATE ROLE login_ddl_admin    LOGIN NOINHERIT;
CREATE ROLE login_dml_admin    LOGIN NOINHERIT;
CREATE ROLE login_security_admin LOGIN NOINHERIT;

COMMENT ON ROLE login_reader IS 'Учетная запись для чтения данных приложения.';
COMMENT ON ROLE login_writer IS 'Учетная запись для добавления и изменения данных приложения.';
COMMENT ON ROLE login_auditor IS 'Учетная запись для просмотра журналов аудита.';
COMMENT ON ROLE login_ddl_admin IS 'Учетная запись администратора создания объектов БД.';
COMMENT ON ROLE login_dml_admin IS 'Учетная запись администратора операций DML.';
COMMENT ON ROLE login_security_admin IS 'Учетная запись администратора безопасности.';

-- Разрешение подключаться именно к этой базе данных
GRANT CONNECT ON DATABASE logistics_security TO
    login_reader,
    login_writer,
    login_auditor,
    login_ddl_admin,
    login_dml_admin,
    login_security_admin;

-- Назначение ролей
GRANT app_reader TO login_reader
    WITH INHERIT FALSE, SET TRUE;
GRANT app_writer TO login_writer
    WITH INHERIT FALSE, SET TRUE;
GRANT auditor TO login_auditor
    WITH INHERIT FALSE, SET TRUE;
GRANT ddl_admin TO login_ddl_admin
    WITH INHERIT FALSE, SET TRUE;
GRANT dml_admin TO login_dml_admin
    WITH INHERIT FALSE, SET TRUE;
GRANT security_admin TO login_security_admin
    WITH INHERIT FALSE, SET TRUE;

-- Защита объектов от PUBLIC
REVOKE ALL PRIVILEGES ON ALL TABLES
    IN SCHEMA app, ref, audit, stg FROM PUBLIC;
REVOKE ALL PRIVILEGES ON ALL SEQUENCES
    IN SCHEMA app, ref, audit, stg FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS
    IN SCHEMA app, ref, audit, stg FROM PUBLIC;

-- Привилегии на схемы
GRANT USAGE ON SCHEMA app, ref TO app_reader, app_writer;
GRANT USAGE ON SCHEMA audit TO auditor;
GRANT USAGE, CREATE ON SCHEMA app, ref, stg TO ddl_admin;
GRANT USAGE ON SCHEMA app, ref, stg TO dml_admin;

-- Привилегии на таблицы
GRANT SELECT ON ALL TABLES IN SCHEMA app, ref TO app_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA ref TO app_writer;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA app TO app_writer;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA app, ref, stg
    TO dml_admin;
GRANT SELECT ON ALL TABLES IN SCHEMA audit TO auditor;

-- Привилегии на последовательности

GRANT USAGE ON ALL SEQUENCES IN SCHEMA app TO app_writer;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA app, ref, stg
    TO dml_admin;	

-- Привилегии для новых объектов

ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app, ref
    GRANT SELECT ON TABLES TO app_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA ref
    GRANT SELECT ON TABLES TO app_writer;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app
    GRANT SELECT, INSERT, UPDATE ON TABLES TO app_writer;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app
    GRANT USAGE ON SEQUENCES TO app_writer;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app, ref, stg
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO dml_admin;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app, ref, stg
    GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO dml_admin;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA audit
    GRANT SELECT ON TABLES TO auditor;

-- Запрет EXECUTE для PUBLIC на будущие функции
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner
    REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

-- Отзываем право чтения всей таблицы
REVOKE SELECT ON TABLE app.user_account FROM app_reader, app_writer;

-- Разрешаем чтение только несекретных столбцов
GRANT SELECT (user_id, username, full_name, email, phone, job_title,
    account_status, created_at)
ON TABLE app.user_account TO app_reader, app_writer;

COMMENT ON COLUMN app.user_account.password_hash IS 'Чувствительные данные: хеш пароля. Чтение ограничено.';

COMMIT;