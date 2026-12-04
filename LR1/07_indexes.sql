-- Индексы

SET ROLE app_owner;

BEGIN;

-- Индексы маршрутов
CREATE INDEX idx_route_status_id ON app.route (status_id);

CREATE INDEX idx_route_created_by ON app.route (created_by);

-- Индексы грузов
CREATE INDEX idx_cargo_client_id ON app.cargo (client_id);

CREATE INDEX idx_cargo_route_id ON app.cargo (route_id);

CREATE INDEX idx_cargo_sensitivity_id ON app.cargo (sensitivity_id);

-- Индексы доступа к маршрутам
CREATE INDEX idx_route_access_route_id ON app.route_access (route_id);

CREATE INDEX idx_route_access_granted_by ON app.route_access (granted_by);

-- Индексы аудита подключений
CREATE INDEX idx_login_log_time ON audit.login_log (login_time);

CREATE INDEX idx_login_log_username ON audit.login_log (database_username);

-- Индексы аудита операций
CREATE INDEX idx_data_access_log_time ON audit.data_access_log (event_time);

CREATE INDEX idx_data_access_log_table ON audit.data_access_log (schema_name, table_name);

-- Индекс импорта
CREATE INDEX idx_cargo_import_status ON stg.cargo_import (processing_status);

COMMIT;

RESET ROLE;