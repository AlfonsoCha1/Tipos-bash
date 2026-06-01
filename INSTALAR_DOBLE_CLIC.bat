@echo off
:: Desactiva que se muestren los comandos en pantalla
setlocal
:: Aísla las variables de este script para no afectar el sistema
title Instalador - Organizador de Produccion
:: Titulo de la ventana
color 0B
:: Color cyan (0=fondo negro, B=letras cyan)

echo.
echo  ==========================================
echo    INSTALADOR - ORGANIZADOR DE PRODUCCION
echo  ==========================================
echo.

:: Ruta del organizador (debe estar en la misma carpeta que este instalador)
set "ORIGEN=%~dp0organizador_produccion.bat"
:: %~dp0 = carpeta donde esta este archivo bat

:: Carpeta de inicio de Windows - todo lo que este aqui se ejecuta al prender la PC
set "STARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"

:: Verifica que el organizador existe junto a este instalador
if not exist "%ORIGEN%" (
    echo  [ERROR] No encuentro el archivo:
    echo  organizador_produccion.bat
    echo.
    echo  Asegurate de tener los 2 archivos juntos en el escritorio:
    echo  - INSTALAR_DOBLE_CLIC.bat
    echo  - organizador_produccion.bat
    echo.
    pause
    exit /b
)

:: Copia el organizador a la carpeta de inicio de Windows
:: Asi se ejecutara automaticamente cada vez que la PC prenda
:: No necesita permisos de administrador
copy /y "%ORIGEN%" "%STARTUP%\organizador_produccion.bat" >nul 2>&1

:: Verifica si la copia fue exitosa
if %errorlevel%==0 (
    echo  [OK] Instalacion completada.
    echo.
    echo  Que significa esto:
    echo  - Cada vez que la PC enciende, el organizador
    echo    arranca SOLO sin que hagas nada.
    echo  - Si hay apagon y vuelve la luz, prende la PC
    echo    y el organizador vuelve a correr solo.
    echo  - El trabajador solo pone sus archivos en:
    echo.
    echo    Escritorio\Entrada_Produccion\
    echo.
    echo  - El script los mueve solos a:
    echo.
    echo    Escritorio\Produccion\2026\Mayo\31\
    echo.
    echo  - A los 10 minutos sin uso se genera el reporte.
    echo.
    echo  NOTA: Para desinstalar, borra el archivo:
    echo  %STARTUP%\organizador_produccion.bat
    echo.

    :: Pregunta si quiere iniciar el organizador ahora mismo sin reiniciar
    set /p "INICIAR=Quieres iniciar el organizador ahora? (s/n): "
    if /i "!INICIAR!"=="s" (
        :: Abre el organizador en una ventana separada
        start "" "%STARTUP%\organizador_produccion.bat"
        echo.
        echo  Organizador iniciado. Revision cada 3 minutos.
    )
) else (
    :: Si fallo la copia muestra error
    echo  [ERROR] No se pudo instalar.
    echo  Intenta ejecutar este archivo como administrador.
)

echo.
pause
:: Espera que el usuario presione una tecla antes de cerrar
