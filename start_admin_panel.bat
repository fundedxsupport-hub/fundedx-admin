@echo off
cd /d "%~dp0"
flutter run -d chrome --web-hostname fundedx-admin.local --web-port 5000
