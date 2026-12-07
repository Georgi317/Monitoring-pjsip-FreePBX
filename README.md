# Zabbix PJSIP Peers Monitoring

Готовый шаблон и скрипт для мониторинга PJSIP-пиров Asterisk (FreePBX) в Zabbix.

## Возможности

- Автоматическое обнаружение PJSIP-пиров через LLD (Low-Level Discovery)
- Мониторинг статусов: `In use`, `Unavailable`, `Not in use`, `Busy`, `Ringing`, `Available`
- Готовые триггеры на недоступность, «не в использовании» и отсутствие данных
- Поддержка Zabbix ≥ 7.4 (формат экспорта YAML)

## Требования

- Zabbix Server с поддержкой внешних скриптов (`ExternalScripts`)
- Bash, стандартные утилиты (без внешних зависимостей)
- Пользователь `zabbix` должен иметь sudo-доступ к конкретной команде без пароля
- Asterisk с модулем PJSIP (FreePBX 14–17, Asterisk 16–20)

---

## Пошаговая установка

### 1. Размещение скрипта

Скопируй скрипт в директорию внешних скриптов Zabbix:
```bash
sudo cp zabbix_asterisk_pjsip.sh /usr/lib/zabbix/externalscripts/zabbix_asterisk_pjsip.sh
```

Сделай скрипт исполняемым:
```bash
sudo chmod 755 /usr/lib/zabbix/externalscripts/zabbix_asterisk_pjsip.sh
```


2. Проверка работы скрипта вручную
Запусти от имени пользователя zabbix:
```bash
sudo -u zabbix /usr/lib/zabbix/externalscripts/zabbix_asterisk_pjsip.sh discovery
sudo -u zabbix /usr/lib/zabbix/externalscripts/zabbix_asterisk_pjsip.sh data
```

Проверка JSON-вывода:
```bash
sudo -u zabbix /usr/lib/zabbix/externalscripts/zabbix_asterisk_pjsip.sh discovery | jq .
sudo -u zabbix /usr/lib/zabbix/externalscripts/zabbix_asterisk_pjsip.sh data | jq .
```
Если jq не установлен — можно использовать python -m json.tool или онлайн-валидаторы JSON.

Проверка sudo-команды:
```bash
sudo -u zabbix sudo -l
```
Убедись, что в списке разрешённых команд есть именно та, что указана в sudoers.

5. Импорт шаблона в Zabbix
Зайди в Zabbix UI → Templates.
Нажми «Import» и выбери файл TEMPLATE/Check_pjsip_peers_FreePBX.yaml.
В окне импорта убедись, что выбраны все опции (Templates, Items, Discovery rules, Prototypes, Triggers, Value maps).
Подтверди импорт.
