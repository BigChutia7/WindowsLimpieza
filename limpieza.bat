@echo off
title Script de Limpieza y Optimizacion
color 0A

:: Verificar Permisos de Administrador
net session >nul 2>&1
if %errorLevel% == 0 (
    echo [OK] Permisos de administrador detectados.
) else (
    echo [!] Este script necesita ejecutarse como Administrador.
    echo Por favor, click derecho y "Ejecutar como administrador".
    pause
    exit
)

:MENU
cls
echo ==================================================
echo      MENU DE LIMPIEZA Y OPTIMIZACION
echo ==================================================
echo 1. Limpieza Basica (Temporales, Prefetch, Papelera)
echo 2. Optimizacion de Red y Privacidad (DNS, Portapapeles)
echo 3. Limpieza de Logs y Updates (Eventos, Win Update)
echo 4. Limpieza de Navegadores (Chrome, Edge)
echo 5. Limpieza Profunda (Dumps, Componentes WinSxS - Lento)
echo 6. Abrir Liberador de Espacio en Disco (Windows)
echo.
echo 7. Ver Informacion del Sistema (RAM, CPU, OS)
echo 8. Listar y Buscar Actualizaciones de Drivers
echo.
echo 10. Reparar Sistema (SFC + DISM - Lento)
echo 11. Activar Plan de Energia (Alto Rendimiento)
echo 9. EJECUTAR TODO (Limpieza Completa)
echo 0. Salir
echo ==================================================
set /p op=Selecciona una opcion: 

if "%op%"=="1" goto OP1
if "%op%"=="2" goto OP2
if "%op%"=="3" goto OP3
if "%op%"=="4" goto OP4
if "%op%"=="5" goto OP5
if "%op%"=="6" goto OP6
if "%op%"=="7" goto OP7
if "%op%"=="8" goto OP8
if "%op%"=="9" goto OP9
if "%op%"=="10" goto OP10
if "%op%"=="11" goto OP11
if "%op%"=="0" exit
goto MENU

:OP1
call :CLEAN_BASIC
pause
goto MENU

:OP2
call :CLEAN_NETWORK
pause
goto MENU

:OP3
call :CLEAN_SYSTEM
pause
goto MENU

:OP4
call :CLEAN_BROWSERS
pause
goto MENU

:OP5
call :CLEAN_DEEP
pause
goto MENU

:OP6
call :OPEN_CLEANMGR
goto MENU

:OP7
call :SYS_INFO
pause
goto MENU

:OP8
call :LIST_DRIVERS
pause
goto MENU

:OP9
echo.
echo [!] INICIANDO LIMPIEZA COMPLETA...
echo.
call :CLEAN_BASIC
call :CLEAN_NETWORK
call :CLEAN_SYSTEM
call :CLEAN_BROWSERS
call :CLEAN_DEEP
call :OPEN_CLEANMGR
echo.
echo [!] LIMPIEZA COMPLETA FINALIZADA.
pause
goto MENU

:OP10
call :REPAIR_SYSTEM
pause
goto MENU

:OP11
call :POWER_BOOST
pause
goto MENU

:: -----------------------------------------------------------
:: FUNCIONES
:: -----------------------------------------------------------

:CLEAN_BASIC
echo.
echo [*] --- Ejecutando Limpieza Basica ---
:: Temporales Usuario
del /q/f/s %TEMP%\* >nul 2>&1
rd /s /q %TEMP% >nul 2>&1
mkdir %TEMP% >nul 2>&1
:: Temporales Sistema
del /q/f/s C:\Windows\Temp\* >nul 2>&1
rd /s /q C:\Windows\Temp >nul 2>&1
mkdir C:\Windows\Temp >nul 2>&1
:: Prefetch
del /q/f/s C:\Windows\Prefetch\* >nul 2>&1
:: Papelera
PowerShell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"
echo [OK] Archivos temporales y papelera eliminados.
goto :eof

:CLEAN_NETWORK
echo.
echo [*] --- Ejecutando Optimizacion de Red ---
:: DNS
ipconfig /flushdns
:: Portapapeles
echo off | clip
echo [OK] DNS flusheada y Portapapeles limpio.
goto :eof

:CLEAN_SYSTEM
echo.
echo [*] --- Ejecutando Limpieza de Sistema ---
:: Event Logs
for /F "tokens=*" %%1 in ('wevtutil.exe el') DO wevtutil.exe cl "%%1"
:: Windows Update Cache
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
del /f /s /q %windir%\SoftwareDistribution\Download\* >nul 2>&1
net start wuauserv >nul 2>&1
net start bits >nul 2>&1
echo [OK] Logs de eventos y Cache de Updates eliminados.
goto :eof

:CLEAN_BROWSERS
echo.
echo [*] --- Ejecutando Limpieza de Navegadores ---
if exist "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache" del /q /s /f "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache\*" >nul 2>&1
if exist "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache" del /q /s /f "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache\*" >nul 2>&1
echo [OK] Cache de navegadores eliminada.
goto :eof

:CLEAN_DEEP
echo.
echo [*] --- Ejecutando Limpieza Profunda (Puede tardar) ---
:: Dumps
del /f /q %systemroot%\MEMORY.DMP >nul 2>&1
del /f /s /q %systemroot%\Minidump\* >nul 2>&1
:: WinSxS
dism.exe /online /Cleanup-Image /StartComponentCleanup
echo [OK] Volcados de memoria y Componentes antiguos eliminados.
goto :eof

:OPEN_CLEANMGR
echo.
echo [*] Abriendo Liberador de espacio en disco...
start cleanmgr.exe
goto :eof

:SYS_INFO
echo.
echo ==================================================
echo             INFORMACION DEL SISTEMA
echo ==================================================
systeminfo | findstr /C:"Host Name" /C:"OS Name" /C:"OS Version" /C:"System Type" /C:"Total Physical Memory" /C:"Processor(s)"
echo.
goto :eof

:LIST_DRIVERS
echo.
echo ==================================================
echo             DRIVERS INSTALADOS
echo ==================================================
echo.
echo [*] Listando drivers...
driverquery
echo.
echo [*] Iniciando busqueda de actualizaciones de Windows (Drivers)...
usoclient StartScan
echo [!] Busqueda iniciada en segundo plano.
echo.
echo [*] Abriendo Windows Update para verificar...
start ms-settings:windowsupdate
echo.
echo [!] NOTA: Revisa la ventana de Configuracion para ver e instalar las actualizaciones.
goto :eof

:REPAIR_SYSTEM
echo.
echo ==================================================
echo        REPARACION DE SISTEMA (SFC + DISM)
echo ==================================================
echo [*] Iniciando System File Checker (SFC)...
sfc /scannow
echo.
echo [*] Iniciando DISM (RestoreHealth)...
dism /online /cleanup-image /restorehealth
echo.
echo [OK] Reparacion finalizada. Reinicia si se encontraron errores graves.
goto :eof

:POWER_BOOST
echo.
echo ==================================================
echo        OPTIMIZACION DE ENERGIA
echo ==================================================
echo [*] Verificando planes de energia...
:: Intenta activar Alto Rendimiento
powercfg /s 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
if %errorlevel%==0 (
    echo [OK] Plan de Alto Rendimiento ACTIVADO.
) else (
    echo [!] No se pudo activar el plan estandar. Intentando Maximo Rendimiento...
    :: Intentar Ultimate Performance si existe o duplicar High Perf
    powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1
    powercfg /s e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1
    if %errorlevel%==0 (
         echo [OK] Plan Maximo Rendimiento activado.
    ) else (
         echo [X] No se pudo cambiar el plan automaticamente. Hazlo manual en Panel de Control.
    )
)
echo.
goto :eof
