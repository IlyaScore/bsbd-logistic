BEGIN;

-- Роли приложения

CREATE ROLE app_reader NOLOGIN;
COMMENT ON ROLE app_reader IS 'Групповая роль для чтения данных приложения';

CREATE ROLE app_writer NOLOGIN;
COMMENT ON ROLE app_writer IS 'Групповая роль для добавления и изменения данных приложения';

CREATE ROLE app_owner NOLOGIN;
COMMENT ON ROLE app_owner IS 'Роль владельца объектов и схем приложения';

CREATE ROLE auditor NOLOGIN;
COMMENT ON ROLE auditor IS 'Роль для просмотра журналов аудита';

-- Административные роли: разделение полномочий

CREATE ROLE ddl_admin NOLOGIN;
COMMENT ON ROLE ddl_admin IS 'Роль администратора структуры базы данных (DDL)';

CREATE ROLE dml_admin NOLOGIN;
COMMENT ON ROLE dml_admin IS 'Роль администратора массовых операций с данными (DML)';

CREATE ROLE security_admin NOLOGIN;
COMMENT ON ROLE security_admin IS 'Роль администратора политик и механизмов безопасности';

COMMIT;

	