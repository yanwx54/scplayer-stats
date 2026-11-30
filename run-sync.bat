@echo off
rem Daily sync + push to server (called by Windows Task Scheduler)
rem Incremental by default; auto-full when last full sync is older than 7 days.
rem Force full: node local-sync.js --full
rem Chrome is started/stopped automatically and inherits the system proxy.
rem Retry: up to 3 attempts with 10/20 min backoff (eloboard is intermittently unreachable).
rem Log: sync-local.log
cd /d "%~dp0"

set MAX_TRY=3
set TRY=0

:attempt
set /a TRY+=1
echo ===== %date% %time% attempt %TRY% ===== >> sync-local.log
node local-sync.js >> sync-local.log 2>&1
set RC=%ERRORLEVEL%

if "%RC%"=="0" goto done
if %TRY% GEQ %MAX_TRY% goto giveup

if %TRY%==1 goto wait600
goto wait1200

:wait600
echo [retry] attempt %TRY% failed rc=%RC%, waiting 600s >> sync-local.log
timeout /t 600 /nobreak >nul
goto attempt

:wait1200
echo [retry] attempt %TRY% failed rc=%RC%, waiting 1200s >> sync-local.log
timeout /t 1200 /nobreak >nul
goto attempt

:giveup
echo [giveup] all %MAX_TRY% attempts failed, rc=%RC% >> sync-local.log
exit /b %RC%

:done
echo [done] attempt %TRY% succeeded >> sync-local.log
exit /b 0
