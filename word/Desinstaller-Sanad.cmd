@echo off
setlocal
title Sanad - Desinstallation
echo.
echo   Sanad - Desinstallation du complement Word
echo.

tasklist /FI "IMAGENAME eq WINWORD.EXE" 2>nul | find /I "WINWORD.EXE" >nul
if not errorlevel 1 (
  echo   Fermez Word, puis appuyez sur une touche pour continuer.
  pause >nul
)

set "SANAD_DIR=%APPDATA%\Sanad"
set "SANAD_CAT=%SANAD_DIR%\catalogue"
set "SANAD_MAN=%SANAD_CAT%\manifest.xml"
set "SANAD_OLD=%SANAD_DIR%\manifest.xml"
set "SANAD_LIST=%SANAD_DIR%\polices.txt"
set "WEF_KEY=HKCU\Software\Microsoft\Office\16.0\WEF"
set "SANAD_CAT_ID={5A4D0C1E-7B3F-4E2A-9C61-5A4D00000001}"
set "FONT_DIR=%LOCALAPPDATA%\Microsoft\Windows\Fonts"
set "FONT_KEY=HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts"

rem Catalogue approuve et cle Developer (installation actuelle et precedente).
reg delete "%WEF_KEY%\TrustedCatalogs\%SANAD_CAT_ID%" /f >nul 2>&1
reg delete "%WEF_KEY%\Developer" /v "%SANAD_MAN%" /f >nul 2>&1
reg delete "%WEF_KEY%\Developer" /v "%SANAD_OLD%" /f >nul 2>&1
if exist "%SANAD_MAN%" del /q "%SANAD_MAN%"
rmdir "%SANAD_CAT%" 2>nul
if exist "%SANAD_OLD%" del /q "%SANAD_OLD%"

rem Polices installees par Installer-Sanad.cmd, et elles seules (polices.txt).
if exist "%SANAD_LIST%" (
  if exist "%SANAD_LIST%.reste" del /q "%SANAD_LIST%.reste"
  for /f "usebackq tokens=1,2 delims=|" %%a in ("%SANAD_LIST%") do call :font "%%a" "%%b"
  del /q "%SANAD_LIST%"
  if exist "%SANAD_LIST%.reste" ren "%SANAD_LIST%.reste" polices.txt
)
rmdir "%SANAD_DIR%" 2>nul

echo   Sanad a ete retire de Word.
echo.
pause
exit /b 0

rem :font <fichier> <nom de la valeur dans le registre>
:font
reg delete "%FONT_KEY%" /v "%~2" /f >nul 2>&1
if exist "%FONT_DIR%\%~1" del /q "%FONT_DIR%\%~1" 2>nul
rem Pas de bloc entre parentheses ici : le nom de la valeur contient "(TrueType)".
if not exist "%FONT_DIR%\%~1" goto font_removed
echo   La police %~1 est encore utilisee : elle sera retiree
echo   au prochain lancement de ce fichier, apres redemarrage.
>>"%SANAD_LIST%.reste" echo %~1^|%~2
exit /b 0
:font_removed
echo   Police retiree : %~2
exit /b 0
