@echo off
rem Doble clic para instalar la base de datos (si hace falta) y arrancar la app.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ejecutar.ps1"
pause
