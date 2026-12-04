#!/bin/bash

echo "Проверка подключений логин-ролей"
echo "================================"

roles=(
    login_reader
    login_writer
    login_auditor
    login_ddl_admin
    login_dml_admin
    login_security_admin
)

for role in "${roles[@]}"
do
    echo
    echo "Проверка подключения: $role"
    echo "--------------------------------"

    psql -X \
        -h 127.0.0.1 \
        -p 5432 \
        -U "$role" \
        -d logistics_security \
        -W \
        -c "SELECT session_user, current_database();"

    if [ $? -eq 0 ]; then
        echo "Результат: ПОДКЛЮЧЕНИЕ УСПЕШНО"
    else
        echo "Результат: ОШИБКА ПОДКЛЮЧЕНИЯ"
    fi
done

echo
echo "Проверка всех логин-ролей завершена."