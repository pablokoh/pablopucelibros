@echo off
rem Doble clic para volver a exportar la base 'libreria' a database\libreria.sql
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0exportar_bd.ps1"
pause
