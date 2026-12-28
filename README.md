# JustRP — Garry's Mod DarkRP Server

Чистая сборка сервера Garry's Mod (DarkRP) + веб-панель управления (порт `2828`) и чистая схема MySQL без персональных данных игроков.

## Структура проекта
- `server/garrysmod/gamemodes/` — игровой режим DarkRP
- `server/garrysmod/addons/` — все серверные аддоны и скрипты (без тяжёлых бинарных ассетов `justrp_content`)
- `server/garrysmod/lua/` — авторан-скрипты (античит, тестовые боты, публичный пароль и др.)
- `server/garrysmod/cfg/` — конфиги (`server.cfg` и др.)
- `server/garrysmod/data/` — базовые конфиги модулей (`ac_config.txt`, `vcmod`, `craphead_scripts` и др.)
- `webpanel/` — Python веб-панель (`server.py`: детекты античита, скринграбы, выдача доната, промокоды, боты, экран загрузки `/loading`)
- `sql/schema.sql` — структура всех таблиц MySQL (без данных игроков и банов)
- `sql/seed.sql` — базовые настройки сервера и точки ограблений
- `start_gmod.sh` — скрипт запуска `srcds_run`

## Быстрый запуск на новом сервере (Linux)
1. Установите базовый сервер Garry's Mod через SteamCMD (`app_update 4020 validate`) в `server/`.
2. Скопируйте содержимое `server/garrysmod/` из репозитория поверх установленного сервера.
3. При необходимости перенесите карту (`maps/rp_muhosransk_winter.bsp`) и контент-пак (`addons/justrp_content/`).
4. Импортируйте базу данных:
   ```bash
   mysql -u root -p -e "CREATE DATABASE justrp_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
   mysql -u root -p justrp_db < sql/schema.sql
   mysql -u root -p justrp_db < sql/seed.sql
   ```
5. Замените плейсхолдеры (`CHANGE_ME_DB_PASSWORD`, `CHANGE_ME_RCON_PASSWORD`, `YOUR_SERVER_IP`, `CHANGE_ME_JOIN_PASSWORD`) в:
   - `server/garrysmod/gamemodes/darkrp/gamemode/db.lua`
   - `server/garrysmod/addons/system_admin/lua/ba/core/data_sv.lua`
   - `server/garrysmod/addons/system_inventory/lua/itemstore/dataproviders/tmysql4.lua`
   - `server/garrysmod/addons/ch_cryptocurrencies/lua/ch_cryptocurrencies/server/mysql/mysql_connect.lua`
   - `server/garrysmod/addons/addon_sreward/lua/s_reward/sv_sreward_config.lua`
   - `server/garrysmod/cfg/server.cfg`
   - `webpanel/server.py`
6. Запустите сервер (`./start_gmod.sh`) и веб-панель (`python3 webpanel/server.py`).
