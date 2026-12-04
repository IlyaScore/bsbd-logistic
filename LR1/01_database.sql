-- Создание базы данных
CREATE DATABASE logistics_security
    WITH
    OWNER = app_owner
    ENCODING = 'UTF8'
    TEMPLATE = template0;

-- Описание базы данных
COMMENT ON DATABASE logistics_security IS
    'Защищённая база данных логистической компании.';

-- Запрет подключения к базе для PUBLIC
REVOKE ALL PRIVILEGES
ON DATABASE logistics_security
FROM PUBLIC;
