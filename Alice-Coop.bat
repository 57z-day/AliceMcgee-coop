@echo off
chcp 65001 >nul
title Alice Coop - Lanzador
cd /d "%~dp0"

if not exist alice.exe (
  echo No encuentro alice.exe en esta carpeta.
  echo Copia este archivo a la carpeta "bin" del juego y vuelve a abrirlo.
  pause
  exit /b 1
)

:menu
cls
echo ==========================================
echo    American McGee's Alice - Modo Coop
echo ==========================================
echo.
echo   1 - Ser HOST (crear la partida)
echo   2 - Ser CLIENTE (unirme a un host)
echo   3 - Ver mi IP en esta red
echo   4 - Salir
echo.
set /p op="Elige una opcion: "
if "%op%"=="1" goto host
if "%op%"=="2" goto cliente
if "%op%"=="3" goto ip
if "%op%"=="4" exit /b 0
goto menu

:host
cls
echo Iniciando como HOST con sv_maxclients 2...
echo.
echo Cuando el juego abra: elige "Nueva partida" o carga una partida.
echo Dile al otro jugador tu IP (opcion 3 del menu).
echo.
start "" alice.exe -RunningFromAlice2 +set sv_maxclients 2
exit /b 0

:cliente
cls
set "IPGUARDADA="
if exist coop-ip.txt set /p IPGUARDADA=<coop-ip.txt
if defined IPGUARDADA (
  echo IP guardada: %IPGUARDADA%
  set /p IPNUEVA="Pulsa ENTER para usarla, o escribe otra IP: "
) else (
  set /p IPNUEVA="Escribe la IP del host (ejemplo 192.168.1.50): "
)
if defined IPNUEVA (set "IPHOST=%IPNUEVA%") else (set "IPHOST=%IPGUARDADA%")
if not defined IPHOST (
  echo No escribiste ninguna IP.
  pause
  goto menu
)
>coop-ip.txt echo %IPHOST%
echo.
echo Iniciando como CLIENTE y conectando a %IPHOST% ...
start "" alice.exe -RunningFromAlice2 +set sv_maxclients 2 +connect %IPHOST%
exit /b 0

:ip
cls
echo Tus direcciones IP (usa la que empieza por 192.168. o 10.):
echo.
ipconfig | findstr /i "IPv4"
echo.
pause
goto menu
