-- Создание схем и настройка базовых прав

BEGIN;

-- Основные схемы

CREATE SCHEMA app AUTHORIZATION app_owner;
COMMENT ON SCHEMA app IS 'Основные данные логистического приложения';

CREATE SCHEMA ref AUTHORIZATION app_owner;
COMMENT ON SCHEMA ref IS 'Справочные данные логистической системы';

CREATE SCHEMA audit AUTHORIZATION app_owner;
COMMENT ON SCHEMA audit IS 'Журналы аудита действий и подключений';

CREATE SCHEMA stg AUTHORIZATION app_owner;
COMMENT ON SCHEMA stg IS 'Промежуточная схема для загрузки и обработки данных';

-- Запрет доступа PUBLIC к схемам

REVOKE ALL ON SCHEMA app FROM PUBLIC;
REVOKE ALL ON SCHEMA ref FROM PUBLIC;
REVOKE ALL ON SCHEMA audit FROM PUBLIC;
REVOKE ALL ON SCHEMA stg FROM PUBLIC;

COMMIT;
