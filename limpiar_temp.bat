@echo off
:: Desactiva que se muestren los comandos en pantalla
setlocal EnableDelayedExpansion
:: Activa variables dinamicas dentro de bloques
title Limpiador Automatico - Activo
:: Titulo de la ventana
color 0C
:: Color rojo (0=fondo negro, C=letras rojas)

:: Muestra el encabezado al iniciar
echo.
echo  ==========================================
echo    LIMPIADOR AUTOMATICO - ACTIVO
echo  ==========================================
echo.
echo  Limpia cada 30 minutos:
echo  - Archivos temporales ^(TEMP^)
echo  - Temporales del sistema ^(Windows\Temp^)
echo  - Prefetch
echo  - Papelera de reciclaje
echo.
echo  NO cierres esta ventana.
echo  ==========================================
echo.

:BUCLE_LIMPIEZA
:: Este bloque se repite infinitamente cada 30 minutos

:: Lee la hora actual para mostrarla en pantalla
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format HH:mm:ss"') do set "HORA_ACT=%%a"

echo  [!HORA_ACT!] Iniciando limpieza...

:: Borra todos los archivos de la carpeta TEMP del usuario actual
:: /f = fuerza borrado de archivos de solo lectura
:: /s = incluye subcarpetas
:: /q = sin pedir confirmacion
del /f /s /q "%TEMP%\*.*" >nul 2>&1
:: Borra las subcarpetas vacias dentro de TEMP del usuario
for /d %%i in ("%TEMP%\*") do rd /s /q "%%i" >nul 2>&1

:: Borra todos los archivos de la carpeta TEMP del sistema Windows
del /f /s /q "C:\Windows\Temp\*.*" >nul 2>&1
:: Borra las subcarpetas vacias dentro de Windows\Temp
for /d %%i in ("C:\Windows\Temp\*") do rd /s /q "%%i" >nul 2>&1

:: Borra los archivos Prefetch (aceleran programas pero acumulan basura)
del /f /s /q "C:\Windows\Prefetch\*.*" >nul 2>&1

:: Vacia la papelera de reciclaje usando PowerShell
:: -Force = no pide confirmacion
:: -ErrorAction SilentlyContinue = si falla no muestra error
powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1

echo  [!HORA_ACT!] Limpieza completada. Proxima en 30 minutos.
echo.

:: Espera 30 minutos (1800 segundos) sin mostrar cuenta regresiva
timeout /t 1800 /nobreak >nul
goto BUCLE_LIMPIEZA
:: Vuelve al inicio del bucle para limpiar de nuevo
