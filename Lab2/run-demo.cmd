@echo off
cd /d "%~dp0"
set "PUB_CACHE=%CD%\.pub-cache"
call flutter pub get
if errorlevel 1 goto end
call flutter run --dart-define-from-file=env/demo.json
:end
pause
