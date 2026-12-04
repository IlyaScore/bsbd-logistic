-- Функции безопасности и аудита

SET ROLE app_owner;

BEGIN;

-- Функция аудита подключений
CREATE OR REPLACE FUNCTION audit.log_login() RETURNS event_trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, audit AS $$
BEGIN
    IF pg_is_in_recovery() THEN
        RETURN;
    END IF;

    INSERT INTO audit.login_log (database_username, client_ip,
        application_name, login_result)
    VALUES (session_user, inet_client_addr(),
        current_setting('application_name', true),  'success');
END;
$$;

COMMENT ON FUNCTION audit.log_login() IS 'Регистрирует успешные подключения пользователей PostgreSQL.';


-- Функция аудита изменений данных
CREATE OR REPLACE FUNCTION audit.log_data_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, audit AS $$
DECLARE v_row JSONB; v_record_id TEXT;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_row := to_jsonb(OLD);
    ELSE
        v_row := to_jsonb(NEW);
    END IF;

    IF TG_TABLE_NAME = 'route_access' THEN
        v_record_id := v_row ->> 'user_id' || ':' || v_row ->> 'route_id';
    ELSE
        v_record_id := COALESCE(v_row ->> 'user_id', v_row ->> 'client_id',
            v_row ->> 'route_id', v_row ->> 'cargo_id');
    END IF;

    INSERT INTO audit.data_access_log (database_username, application_username,
        operation, schema_name, table_name, record_id, client_ip)
    VALUES (session_user, current_setting('app.username', true),
        TG_OP, TG_TABLE_SCHEMA, TG_TABLE_NAME, v_record_id, inet_client_addr());

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$;

COMMENT ON FUNCTION audit.log_data_change() IS 'Регистрирует изменения данных в таблицах приложения.';

COMMIT;

RESET ROLE;