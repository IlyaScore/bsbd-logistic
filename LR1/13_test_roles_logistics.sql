-- 13_test_roles.sql
-- Проверка разграничения прав ролей БД logistics_security
-- PostgreSQL 17 / pgAdmin Query Tool
--
-- Запускать целиком от имени postgres.
-- Каждая группа проверок выполняется в транзакции и завершается
-- ROLLBACK, поэтому тестовые изменения не сохраняются.

-- Вспомогательная функция возвращает OK или NO при отказе в правах.
-- SECURITY INVOKER (по умолчанию): динамический SQL выполняется
-- с правами текущей роли, установленной через SET LOCAL ROLE.

BEGIN;

CREATE OR REPLACE FUNCTION public.check_access(
    p_label text,
    p_sql text,
    p_expect_denial boolean DEFAULT false
)
RETURNS text
LANGUAGE plpgsql
AS $function$
DECLARE
    v_result text;
    v_expected_denial boolean := p_expect_denial;
BEGIN
    EXECUTE p_sql;

    IF v_expected_denial THEN
        v_result := p_label || ': ОШИБКА (доступ неожиданно разрешён)';
    ELSE
        v_result := p_label || ': OK';
    END IF;

    RAISE NOTICE '%', v_result;
    RETURN v_result;
EXCEPTION
    WHEN insufficient_privilege THEN
        IF v_expected_denial THEN
            v_result := p_label || ': NO (нет прав)';
        ELSE
            v_result := p_label || ': ОШИБКА (нет прав, хотя доступ ожидался)';
        END IF;

        RAISE NOTICE '%', v_result;
        RETURN v_result;
END;
$function$;

-- Разрешаем тестируемым ролям вызывать только вспомогательную функцию.
GRANT EXECUTE ON FUNCTION public.check_access(text, text, boolean)
TO app_reader, app_writer, app_owner, auditor,
   ddl_admin, dml_admin, security_admin;

COMMIT;


-- app_reader
DO $notice$
BEGIN
    RAISE NOTICE E'\n\nПроверка роли app_reader\n';
END;
$notice$;
-- Ожидается: чтение рабочих и справочных данных разрешено;
-- изменение данных и чтение аудита/хеша пароля запрещены.

BEGIN;
SET LOCAL ROLE app_reader;

SELECT public.check_access(
    'SELECT app.user_account',
    'SELECT user_id, username FROM app.user_account LIMIT 1'
);

SELECT public.check_access(
    'SELECT ref.route_status',
    'SELECT 1 FROM ref.route_status LIMIT 1'
);

SELECT public.check_access(
    'SELECT app.user_account.password_hash',
    'SELECT password_hash FROM app.user_account LIMIT 1',
    true
);

SELECT public.check_access(
    'INSERT app.user_account',
    $q$INSERT INTO app.user_account
       (username, password_hash, full_name, email)
       VALUES ('role_test_reader', 'test_hash', 'Тест', 'reader_test@example.invalid')$q$,
    true
);

SELECT public.check_access(
    'SELECT audit.login_log',
    'SELECT 1 FROM audit.login_log LIMIT 1',
    true
);

ROLLBACK;


-- app_writer
DO $notice$
BEGIN
    RAISE NOTICE E'\n\nПроверка роли app_writer\n';
END;
$notice$;
-- Ожидается: SELECT / INSERT / UPDATE в app разрешены;
-- DELETE, DDL, доступ к аудиту и password_hash запрещены.

BEGIN;
SET LOCAL ROLE app_writer;

SELECT public.check_access(
    'SELECT app.user_account',
    'SELECT user_id, username FROM app.user_account LIMIT 1'
);

SELECT public.check_access(
    'INSERT app.user_account',
    $q$INSERT INTO app.user_account
       (username, password_hash, full_name, email)
       VALUES ('role_test_writer', 'test_hash', 'Тест', 'writer_test@example.invalid')$q$
);

SELECT public.check_access(
    'UPDATE app.user_account',
    'UPDATE app.user_account SET full_name = full_name WHERE false'
);

SELECT public.check_access(
    'DELETE app.user_account',
    'DELETE FROM app.user_account WHERE false',
    true
);

SELECT public.check_access(
    'SELECT app.user_account.password_hash',
    'SELECT password_hash FROM app.user_account LIMIT 1',
    true
);

SELECT public.check_access(
    'CREATE TABLE app',
    'CREATE TABLE app.__role_writer_test (id integer)',
    true
);

SELECT public.check_access(
    'SELECT audit.login_log',
    'SELECT 1 FROM audit.login_log LIMIT 1',
    true
);

ROLLBACK;


-- app_owner
DO $notice$
BEGIN
    RAISE NOTICE E'\n\nПроверка роли app_owner\n';
END;
$notice$;
-- Ожидается: полный доступ к объектам приложения, справочникам,
-- staging и аудиту в пределах выданных прав/владения.

BEGIN;
SET LOCAL ROLE app_owner;

SELECT public.check_access(
    'SELECT app.user_account.password_hash',
    'SELECT password_hash FROM app.user_account LIMIT 1'
);

SELECT public.check_access(
    'INSERT app.user_account',
    $q$INSERT INTO app.user_account
       (username, password_hash, full_name, email)
       VALUES ('role_test_owner', 'test_hash', 'Тест', 'owner_test@example.invalid')$q$
);

SELECT public.check_access(
    'UPDATE app.user_account',
    'UPDATE app.user_account SET full_name = full_name WHERE false'
);

SELECT public.check_access(
    'DELETE app.user_account',
    'DELETE FROM app.user_account WHERE false'
);

SELECT public.check_access(
    'SELECT audit.login_log',
    'SELECT 1 FROM audit.login_log LIMIT 1'
);

SELECT public.check_access(
    'CREATE TABLE app',
    'CREATE TABLE app.__role_owner_test (id integer)'
);

SELECT public.check_access(
    'DROP TABLE app (созданная тестовая таблица)',
    'DROP TABLE app.__role_owner_test'
);

ROLLBACK;


-- auditor
DO $notice$
BEGIN
    RAISE NOTICE E'\n\nПроверка роли auditor\n';
END;
$notice$;
-- Ожидается: чтение журналов аудита разрешено;
-- чтение рабочих таблиц и изменение журналов запрещены.

BEGIN;
SET LOCAL ROLE auditor;

SELECT public.check_access(
    'SELECT audit.login_log',
    'SELECT 1 FROM audit.login_log LIMIT 1'
);

SELECT public.check_access(
    'SELECT audit.data_access_log',
    'SELECT 1 FROM audit.data_access_log LIMIT 1'
);

SELECT public.check_access(
    'UPDATE audit.login_log',
    'UPDATE audit.login_log SET database_username = database_username WHERE false',
    true
);

SELECT public.check_access(
    'DELETE audit.login_log',
    'DELETE FROM audit.login_log WHERE false',
    true
);

SELECT public.check_access(
    'SELECT app.user_account',
    'SELECT user_id FROM app.user_account LIMIT 1',
    true
);

ROLLBACK;


-- ddl_admin
DO $notice$
BEGIN
    RAISE NOTICE E'\n\nПроверка роли ddl_admin\n';
END;
$notice$;
-- Ожидается: создание объектов в разрешённых схемах app/ref/stg;
-- нет прав на чтение/изменение чужих таблиц и схему audit.

BEGIN;
SET LOCAL ROLE ddl_admin;

SELECT public.check_access(
    'CREATE TABLE app',
    'CREATE TABLE app.__role_ddl_test (id integer)'
);

SELECT public.check_access(
    'DROP TABLE app (собственная тестовая таблица)',
    'DROP TABLE app.__role_ddl_test'
);

SELECT public.check_access(
    'ALTER TABLE app.user_account (чужая таблица)',
    'ALTER TABLE app.user_account ADD COLUMN __role_test_col integer',
    true
);

SELECT public.check_access(
    'SELECT app.user_account',
    'SELECT user_id FROM app.user_account LIMIT 1',
    true
);

SELECT public.check_access(
    'CREATE TABLE audit',
    'CREATE TABLE audit.__role_ddl_test (id integer)',
    true
);

ROLLBACK;


-- dml_admin
DO $notice$
BEGIN
    RAISE NOTICE E'\n\nПроверка роли dml_admin\n';
END;
$notice$;
-- Ожидается: массовые DML-операции в app/ref/stg разрешены;
-- DDL и изменение аудита запрещены.

BEGIN;
SET LOCAL ROLE dml_admin;

SELECT public.check_access(
    'SELECT app.user_account',
    'SELECT user_id FROM app.user_account LIMIT 1'
);

SELECT public.check_access(
    'INSERT app.user_account',
    $q$INSERT INTO app.user_account
       (username, password_hash, full_name, email)
       VALUES ('role_test_dml', 'test_hash', 'Тест', 'dml_test@example.invalid')$q$
);

SELECT public.check_access(
    'UPDATE app.user_account',
    'UPDATE app.user_account SET full_name = full_name WHERE false'
);

SELECT public.check_access(
    'DELETE app.user_account',
    'DELETE FROM app.user_account WHERE false'
);

SELECT public.check_access(
    'CREATE TABLE app',
    'CREATE TABLE app.__role_dml_test (id integer)',
    true
);

SELECT public.check_access(
    'UPDATE audit.login_log',
    'UPDATE audit.login_log SET database_username = database_username WHERE false',
    true
);

ROLLBACK;


-- security_admin
DO $notice$
BEGIN
    RAISE NOTICE E'\n\nПроверка роли security_admin\n';
END;
$notice$;
-- Проверяем текущие выданные полномочия: роль не должна получать
-- обычный доступ к прикладным данным или право создавать роли.

BEGIN;
SET LOCAL ROLE security_admin;

SELECT public.check_access(
    'CREATE ROLE',
    'CREATE ROLE __role_security_test NOLOGIN',
    true
);

SELECT public.check_access(
    'SELECT app.user_account',
    'SELECT user_id FROM app.user_account LIMIT 1',
    true
);

SELECT public.check_access(
    'CREATE TABLE app',
    'CREATE TABLE app.__role_security_test (id integer)',
    true
);

SELECT public.check_access(
    'SELECT audit.login_log',
    'SELECT 1 FROM audit.login_log LIMIT 1',
    true
);

ROLLBACK;

-- Удаляем вспомогательную функцию после завершения всех проверок.
RESET ROLE;
BEGIN;
DROP FUNCTION public.check_access(text, text, boolean);
COMMIT;