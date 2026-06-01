@echo on
:: Se activa que se muestren los comandos en pantalla, solo se ven los mensajes
setlocal EnableDelayedExpansion
:: Activa variables dinamicas dentro de bloques (necesario para !variable!)
title Organizador de Produccion - Activo
:: Titulo que aparece en la barra de la ventana negra
color 0A
:: Color verde (0=fondo negro, A=letras verdes)

:: ================================================
:: CONFIGURACION - Si cambias de PC solo modifica estas 3 lineas
:: ================================================
set "ENTRADA=%USERPROFILE%\Desktop\Entrada_Produccion"
:: Carpeta donde el trabajador pone sus archivos (se crea sola si no existe)
set "BASE=%USERPROFILE%\Desktop\Produccion"
:: Carpeta principal donde se organizara todo por Año\Mes\Dia (debes crearla tu a mano)
set "MINUTOS_INACTIVO=10"
:: Minutos sin usar el mouse/teclado para generar el reporte automaticamente
:: ================================================

:: Verifica que la carpeta Produccion existe, si no avisa y se detiene
if not exist "%BASE%" (
    echo.
    echo  [ERROR] No existe la carpeta Produccion en el escritorio.
    echo  Creala a mano y vuelve a ejecutar.
    echo.
    pause
    exit /b
)

:: Crea la carpeta Entrada_Produccion si no existe todavia
if not exist "%ENTRADA%" mkdir "%ENTRADA%"

:: Muestra el encabezado informativo al iniciar
echo.
echo  ==========================================
echo    ORGANIZADOR DE PRODUCCION - ACTIVO
echo  ==========================================
echo.
echo  Entrada : %ENTRADA%
echo  Destino : %BASE%\ANIO\MES\DIA\
echo  Revisa  : cada 3 minutos
echo  Reporte : a los %MINUTOS_INACTIVO% min sin uso
echo.
echo  NO cierres esta ventana.
echo  ==========================================
echo.

:BUCLE_PRINCIPAL
:: Este bloque se repite infinitamente cada 3 minutos

:: Lee el año actual desde el sistema usando PowerShell
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format yyyy"') do set "ANIO=%%a"
:: Lee el mes actual en numero (01-12)
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format MM"') do set "MES_NUM=%%a"
:: Lee el dia actual (01-31)
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format dd"') do set "DIA=%%a"
:: Lee la hora actual en formato 24hrs
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format HH"') do set "HORA=%%a"
:: Lee los minutos actuales
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format mm"') do set "MIN=%%a"
:: Lee los segundos actuales
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format ss"') do set "SEG=%%a"

:: Convierte el numero de mes a nombre en español
if "%MES_NUM%"=="01" set "MES=Enero"
if "%MES_NUM%"=="02" set "MES=Febrero"
if "%MES_NUM%"=="03" set "MES=Marzo"
if "%MES_NUM%"=="04" set "MES=Abril"
if "%MES_NUM%"=="05" set "MES=Mayo"
if "%MES_NUM%"=="06" set "MES=Junio"
if "%MES_NUM%"=="07" set "MES=Julio"
if "%MES_NUM%"=="08" set "MES=Agosto"
if "%MES_NUM%"=="09" set "MES=Septiembre"
if "%MES_NUM%"=="10" set "MES=Octubre"
if "%MES_NUM%"=="11" set "MES=Noviembre"
if "%MES_NUM%"=="12" set "MES=Diciembre"

:: Arma la ruta completa del dia: Produccion\2026\Mayo\31
set "DESTINO=%BASE%\%ANIO%\%MES%\%DIA%"
:: Si la carpeta del dia no existe la crea automaticamente
if not exist "%DESTINO%" mkdir "%DESTINO%"

:: Contador de archivos movidos en esta revision
set "MOVIDOS=0"

:: Recorre todos los archivos dentro de Entrada_Produccion
for %%f in ("%ENTRADA%\*.*") do (
    if exist "%%f" (
        set "NOMBRE=%%~nf"
        :: Extrae el nombre del archivo sin extension
        set "EXT=%%~xf"
        :: Extrae solo la extension del archivo (.txt, .xlsx, etc)
        set "NUEVO=%HORA%%MIN%%SEG%_!NOMBRE!!EXT!"
        :: Arma el nuevo nombre con hora al inicio: 193045_miarchivo.txt
        :: Asi se sabe exactamente a que hora se guardo cada archivo
        if not exist "%DESTINO%\!NUEVO!" (
            :: Si no existe un archivo con ese nombre, lo mueve con el nombre nuevo
            move /y "%%f" "%DESTINO%\!NUEVO!" >nul 2>&1
            echo  [%HORA%:%MIN%:%SEG%] Movido: !NUEVO!
            set /a MOVIDOS+=1
        ) else (
            :: Si ya existe ese nombre exacto, lo mueve con el nombre original sin hora
            move /y "%%f" "%DESTINO%\!NOMBRE!!EXT!" >nul 2>&1
            echo  [%HORA%:%MIN%:%SEG%] Movido: !NOMBRE!!EXT!
            set /a MOVIDOS+=1
        )
    )
)

:: Si no habia archivos nuevos lo indica en pantalla
if %MOVIDOS%==0 (
    echo  [%HORA%:%MIN%] Sin archivos nuevos. Revisando en 3 minutos...
)

:: Detecta cuantos segundos lleva la PC sin que el usuario use mouse o teclado
for /f "delims=" %%i in ('powershell -NoProfile -Command "
Add-Type -TypeDefinition @\"
using System;
using System.Runtime.InteropServices;
public class IdleTime {
    [DllImport(\"\"user32.dll\"\")] public static extern bool GetLastInputInfo(ref LASTINPUTINFO p);
    public struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
    public static uint Get() {
        LASTINPUTINFO l = new LASTINPUTINFO();
        l.cbSize = (uint)System.Runtime.InteropServices.Marshal.SizeOf(l);
        GetLastInputInfo(ref l);
        return ((uint)Environment.TickCount - l.dwTime) / 1000;
    }
}
\"@
[IdleTime]::Get()
" 2^>nul') do set "SEG_INACTIVO=%%i"

:: Convierte los segundos inactivos a minutos
if defined SEG_INACTIVO (
    set /a "MINS_INACTIVO=!SEG_INACTIVO! / 60"
) else (
    set "MINS_INACTIVO=0"
    :: Si no pudo leer la inactividad asume 0 para no generar reporte
)

:: Si supera los minutos configurados Y no se genero reporte hoy, lo genera
if !MINS_INACTIVO! GEQ %MINUTOS_INACTIVO% (
    set "REPORTE_HOY=%DESTINO%\REPORTE_%DIA%-%MES%-%ANIO%.txt"
    if not exist "!REPORTE_HOY!" (
        :: Solo genera el reporte una vez por dia
        echo.
        echo  [%HORA%:%MIN%] PC inactiva !MINS_INACTIVO! min. Generando reporte...
        call :GENERAR_REPORTE
        :: Llama a la seccion de generar reporte mas abajo
        echo  [%HORA%:%MIN%] Reporte listo.
        echo.
    )
)

:: Espera 3 minutos antes de volver a revisar (180 segundos)
timeout /t 180 /nobreak >nul
goto BUCLE_PRINCIPAL
:: Vuelve al inicio del bucle


:: ================================================
:GENERAR_REPORTE
:: Esta seccion se ejecuta cuando la PC lleva X minutos inactiva
:: Genera un reporte TXT y PDF con todos los archivos del dia
:: ================================================

:: Vuelve a leer fecha y hora para el reporte (puede haber pasado tiempo)
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format yyyy"') do set "ANIO_R=%%a"
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format MM"') do set "MES_NUM_R=%%a"
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format dd"') do set "DIA_R=%%a"
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format HH"') do set "HORA_R=%%a"
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format mm"') do set "MIN_R=%%a"

:: Convierte numero de mes a nombre para el reporte
if "%MES_NUM_R%"=="01" set "MES_R=Enero"
if "%MES_NUM_R%"=="02" set "MES_R=Febrero"
if "%MES_NUM_R%"=="03" set "MES_R=Marzo"
if "%MES_NUM_R%"=="04" set "MES_R=Abril"
if "%MES_NUM_R%"=="05" set "MES_R=Mayo"
if "%MES_NUM_R%"=="06" set "MES_R=Junio"
if "%MES_NUM_R%"=="07" set "MES_R=Julio"
if "%MES_NUM_R%"=="08" set "MES_R=Agosto"
if "%MES_NUM_R%"=="09" set "MES_R=Septiembre"
if "%MES_NUM_R%"=="10" set "MES_R=Octubre"
if "%MES_NUM_R%"=="11" set "MES_R=Noviembre"
if "%MES_NUM_R%"=="12" set "MES_R=Diciembre"

:: Rutas de los archivos de reporte que se van a crear
set "DEST_R=%BASE%\%ANIO_R%\%MES_R%\%DIA_R%"
set "REPORTE_TXT=%DEST_R%\REPORTE_%DIA_R%-%MES_R%-%ANIO_R%.txt"
:: Ruta del reporte en formato texto plano
set "REPORTE_HTML=%TEMP%\reporte_prod.html"
:: HTML temporal que se usa para generar el PDF (se borra al final)
set "REPORTE_PDF=%DEST_R%\REPORTE_%DIA_R%-%MES_R%-%ANIO_R%.pdf"
:: Ruta del reporte en formato PDF

:: Cuenta cuantos archivos hay en la carpeta del dia (excluye los reportes)
set "TOTAL=0"
for %%f in ("%DEST_R%\*.*") do (
    set "NX=%%~nxf"
    echo !NX! | findstr /i "REPORTE" >nul 2>&1
    :: Busca si el nombre contiene la palabra REPORTE
    if errorlevel 1 set /a TOTAL+=1
    :: Si NO es un reporte lo cuenta
)

:: ---- Genera el archivo TXT del reporte ----
(
echo ============================================
echo   REPORTE DE PRODUCCION
echo   Fecha  : %DIA_R% de %MES_R% de %ANIO_R%
echo   Cierre : %HORA_R%:%MIN_R% hrs
echo   Total  : %TOTAL% archivos
echo ============================================
echo.
echo   HORA        ARCHIVO
echo   --------    --------------------------------
) > "%REPORTE_TXT%"
:: El > crea el archivo nuevo, si ya existe lo sobreescribe

:: Agrega cada archivo con su hora al reporte TXT
for %%f in ("%DEST_R%\*.*") do (
    set "NX=%%~nxf"
    echo !NX! | findstr /i "REPORTE" >nul 2>&1
    if errorlevel 1 (
        :: Solo agrega los archivos que NO son reportes
        set "HF=%%~nf"
        set "HH=!HF:~0,2!"
        :: Extrae las primeras 2 letras del nombre = hora
        set "HM=!HF:~2,2!"
        :: Extrae letras 3 y 4 del nombre = minutos
        set "HS=!HF:~4,2!"
        :: Extrae letras 5 y 6 del nombre = segundos
        echo   !HH!:!HM!:!HS!    %%~nxf >> "%REPORTE_TXT%"
        :: El >> agrega al final sin borrar lo anterior
    )
)

:: Agrega el pie del reporte TXT con la ruta donde esta guardado
(
echo.
echo ============================================
echo   Ruta: %DEST_R%
echo ============================================
) >> "%REPORTE_TXT%"

:: ---- Genera el archivo HTML temporal para convertir a PDF ----
:: Crea un HTML con estilos para que el PDF se vea profesional
(
echo ^<!DOCTYPE html^>^<html lang="es"^>^<head^>^<meta charset="UTF-8"^>
echo ^<title^>Reporte %DIA_R%/%MES_R%/%ANIO_R%^</title^>
echo ^<style^>body{font-family:Arial,sans-serif;margin:40px;color:#222}h1{color:#1a5276;border-bottom:2px solid #1a5276;padding-bottom:8px}.info{background:#eaf4fb;padding:12px 18px;border-radius:6px;margin-bottom:20px}.info p{margin:4px 0;font-size:14px}table{width:100%%;border-collapse:collapse}th{background:#1a5276;color:white;padding:8px 12px;text-align:left}td{padding:7px 12px;border-bottom:1px solid #ddd}tr:nth-child(even){background:#f2f2f2}.footer{margin-top:24px;font-size:11px;color:#999;border-top:1px solid #ddd;padding-top:8px}^</style^>^</head^>^<body^>
echo ^<h1^>Reporte de Produccion^</h1^>
echo ^<div class="info"^>
echo ^<p^>^<strong^>Fecha:^</strong^> %DIA_R% de %MES_R% de %ANIO_R%^</p^>
echo ^<p^>^<strong^>Hora de cierre:^</strong^> %HORA_R%:%MIN_R% hrs^</p^>
echo ^<p^>^<strong^>Total de archivos:^</strong^> %TOTAL%^</p^>
echo ^<p^>^<strong^>Ruta:^</strong^> %DEST_R%^</p^>
echo ^</div^>
echo ^<table^>^<tr^>^<th^>Hora guardado^</th^>^<th^>Nombre del archivo^</th^>^</tr^>
) > "%REPORTE_HTML%"

:: Agrega cada archivo como fila en la tabla del HTML
for %%f in ("%DEST_R%\*.*") do (
    set "NX=%%~nxf"
    echo !NX! | findstr /i "REPORTE" >nul 2>&1
    if errorlevel 1 (
        set "HF=%%~nf"
        set "HH=!HF:~0,2!"
        set "HM=!HF:~2,2!"
        set "HS=!HF:~4,2!"
        echo ^<tr^>^<td^>!HH!:!HM!:!HS!^</td^>^<td^>%%~nxf^</td^>^</tr^> >> "%REPORTE_HTML%"
    )
)

:: Cierra las etiquetas del HTML
(
echo ^</table^>
echo ^<div class="footer"^>Generado automaticamente - Organizador de Produccion^</div^>
echo ^</body^>^</html^>
) >> "%REPORTE_HTML%"

:: Intenta generar el PDF usando Microsoft Edge en modo silencioso
:: Si Edge no esta disponible intenta con Google Chrome
:: Si ninguno funciona solo queda el TXT (en Windows 7/8 es lo mas probable)
powershell -NoProfile -Command "
try {
    Start-Process 'msedge.exe' -ArgumentList '--headless','--disable-gpu','--no-sandbox',('--print-to-pdf="""%REPORTE_PDF:\=\\%"""'),('file:///%REPORTE_HTML:\=/%') -Wait -NoNewWindow -EA Stop
} catch {
    try {
        Start-Process 'chrome.exe' -ArgumentList '--headless','--disable-gpu','--no-sandbox',('--print-to-pdf="""%REPORTE_PDF:\=\\%"""'),('file:///%REPORTE_HTML:\=/%') -Wait -NoNewWindow -EA Stop
    } catch {}
}
" >nul 2>&1

:: Borra el HTML temporal, ya no se necesita
del "%REPORTE_HTML%" >nul 2>&1
goto :eof
:: Regresa al punto donde fue llamado (call :GENERAR_REPORTE)
