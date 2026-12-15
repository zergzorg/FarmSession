# Local build / Локальная сборка

Run from the repository root with Python 3.10+, curl and LuaJIT. Close WoW first. The default destination is the source tree. Use a separate working copy for extended data.

Из корня репозитория при закрытой игре выбери одну команду. Нужны Python 3.10+, curl и LuaJIT.

- Public catalog / публичная база — `python3 tools/catalog.py`
- Optional local Farm Ticker atlas and Classic references / расширенный атлас и справочные данные Classic — `python3 tools/extended.py`
- Tests / проверки — `sh tools/check.sh`

To update the installed copy, append `--addon "/path/to/Interface/AddOns/FarmSession"`. On changes the previous database is saved as Catalog.lua.bak. Restore it by renaming it to Catalog.lua with the game closed. Never publish extended builds.

Для установленного аддона добавь к команде генератора `--addon "/путь/к/Interface/AddOns/FarmSession"`. При замене предыдущая база сохраняется в Catalog.lua.bak. Для отката верни ей имя Catalog.lua. Расширенную сборку используй локально.
