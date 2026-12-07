#!/usr/bin/env bash
#
# zabbix_asterisk_pjsip.sh — сбор данных о PJSIP-пирах Asterisk для Zabbix
#
# Режимы работы:
#   discovery — возвращает JSON-массив для LLD (Low-Level Discovery)
#   data      — возвращает JSON-объект {peer:status} для мастер-айтема
# По умолчанию (без аргумента) скрипт работает в режиме data.
#
# Требования:
#   - скрипт должен запускаться от пользователя, у которого есть sudo-доступ
#     на выполнение: sudo -u asterisk asterisk -rx "pjsip show endpoints"
#   - в sudoers должна быть разрешена эта конкретная команда без пароля
#
# Формат вывода:
#   discovery: [{"{#PEER}":"name","{#STATUS}":"Unavailable"}, ...]
#   data:      {"name":"Unavailable", ...}
#

# Получаем режим из первого аргумента; если не передан — по умолчанию "data"
MODE="${1:-data}"

# Выполняем команду Asterisk для получения статуса PJSIP-эндпоинтов.
# Запускаем от имени пользователя asterisk, чтобы избежать проблем с правами.
# Ошибки (stderr) перенаправляем в /dev/null, чтобы не ломать JSON-вывод.
output=$(sudo -u asterisk asterisk -rx "pjsip show endpoints" 2>/dev/null)

# Флаг для корректной расстановки запятых в JSON (не ставить запятую перед первым элементом)
first=1

case "$MODE" in
  discovery)
    # Для LLD нужен JSON-массив: начинаем с "["
    echo -n "["
    ;;
  data)
    # Для мастер-айтема нужен JSON-объект: начинаем с "{"
    echo -n "{"
    ;;
  *)
    # Неизвестный режим: выводим ошибку в stderr и завершаем с кодом 1
    echo "Unknown mode: $MODE" >&2
    exit 1
    ;;
esac

# Проходим по каждой строке вывода asterisk -rx "pjsip show endpoints"
while IFS= read -r line; do
  # Регулярное выражение для парсинга строки вида:
  #   Endpoint: sip-user/10.0.0.5 (Not in use)
  # Извлекаем имя пира (до первого "/" или до конца, если "/" нет)
  # и его статус (одно из: Not in use, Unavailable, In use, Busy, Ringing, Available)
  if [[ "$line" =~ ^[[:space:]]*Endpoint:[[:space:]]+([^[:space:]/]+)[^[:space:]]*[[:space:]]+(Not\ in\ use|Unavailable|In\ use|Busy|Ringing|Available) ]]; then
    peer="${BASH_REMATCH[1]}"
    status="${BASH_REMATCH[2]}"

    # Проверяем, что пир валиден и не является заглушкой "<Endpoint"
    if [[ -n "$peer" && "$peer" != "<Endpoint" ]]; then
      # Если это не первый элемент — добавляем запятую перед следующим
      [[ $first -eq 1 ]] && first=0 || echo -n ","

      if [[ "$MODE" == "discovery" ]]; then
        # В режиме discovery формируем JSON-объект с макросами Zabbix:
        #   {"{#PEER}":"name","{#STATUS}":"status"}
        printf '{"{#PEER}":"%s","{#STATUS}":"%s"}' "$peer" "$status"
      else
        # В режиме data формируем пару ключ-значение для JSON-объекта:
        #   "name":"status"
        printf '"%s":"%s"' "$peer" "$status"
      fi
    fi
  fi
done <<< "$output"

# Завершаем JSON-структуру в зависимости от режима
case "$MODE" in
  discovery)
    # Закрываем JSON-массив
    echo "]"
    ;;
  data)
    # Закрываем JSON-объект
    echo "}"
    ;;
esac
