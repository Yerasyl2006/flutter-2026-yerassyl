@echo off
cd /d "%~dp0"
set "PUB_CACHE=%CD%\.pub-cache"
call flutter run --dart-define-from-file=env/local.json
pause
