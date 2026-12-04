-- Триггеры аудита изменений и подключений

BEGIN;

-- Аудит учётных записей сотрудников
DROP TRIGGER IF EXISTS trg_audit_user_account ON app.user_account;
CREATE TRIGGER trg_audit_user_account
AFTER INSERT OR UPDATE OR DELETE ON app.user_account
FOR EACH ROW EXECUTE FUNCTION audit.log_data_change();

-- Аудит клиентов
DROP TRIGGER IF EXISTS trg_audit_client ON app.client;
CREATE TRIGGER trg_audit_client
AFTER INSERT OR UPDATE OR DELETE ON app.client
FOR EACH ROW EXECUTE FUNCTION audit.log_data_change();

-- Аудит маршрутов
DROP TRIGGER IF EXISTS trg_audit_route ON app.route;
CREATE TRIGGER trg_audit_route
AFTER INSERT OR UPDATE OR DELETE ON app.route
FOR EACH ROW EXECUTE FUNCTION audit.log_data_change();

-- Аудит грузов
DROP TRIGGER IF EXISTS trg_audit_cargo ON app.cargo;
CREATE TRIGGER trg_audit_cargo
AFTER INSERT OR UPDATE OR DELETE ON app.cargo
FOR EACH ROW EXECUTE FUNCTION audit.log_data_change();

-- Аудит доступа к маршрутам
DROP TRIGGER IF EXISTS trg_audit_route_access ON app.route_access;
CREATE TRIGGER trg_audit_route_access
AFTER INSERT OR UPDATE OR DELETE ON app.route_access
FOR EACH ROW EXECUTE FUNCTION audit.log_data_change();

-- Описание триггеров
COMMENT ON TRIGGER trg_audit_user_account ON app.user_account IS 'Аудит изменений учётных записей сотрудников.';
COMMENT ON TRIGGER trg_audit_client ON app.client IS 'Аудит изменений данных клиентов.';
COMMENT ON TRIGGER trg_audit_route ON app.route IS 'Аудит изменений логистических маршрутов.';
COMMENT ON TRIGGER trg_audit_cargo ON app.cargo IS 'Аудит изменений информации о грузах.';
COMMENT ON TRIGGER trg_audit_route_access ON app.route_access IS 'Аудит изменений прав доступа к маршрутам.';

-- Event Trigger регистрации подключений
DROP EVENT TRIGGER IF EXISTS trg_audit_login;

CREATE EVENT TRIGGER trg_audit_login
ON login
EXECUTE FUNCTION audit.log_login();

ALTER EVENT TRIGGER trg_audit_login ENABLE ALWAYS;

COMMIT;
