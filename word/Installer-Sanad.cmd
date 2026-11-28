@echo off
setlocal
title Sanad - Installation pour Microsoft Word
echo.
echo   ==============================================
echo     Sanad - Installation pour Microsoft Word
echo   ==============================================
echo.
echo   Ce programme ajoute le complement Sanad a Word et installe
echo   les polices coraniques KFGQPC (Hafs, Warsh, Qalun),
echo   pour votre compte Windows uniquement, sans droits administrateur.
echo.

tasklist /FI "IMAGENAME eq WINWORD.EXE" 2>nul | find /I "WINWORD.EXE" >nul
if not errorlevel 1 (
  echo   Word est ouvert. Enregistrez vos documents, fermez Word,
  echo   puis appuyez sur une touche pour continuer.
  pause >nul
)
tasklist /FI "IMAGENAME eq WINWORD.EXE" 2>nul | find /I "WINWORD.EXE" >nul
if not errorlevel 1 (
  echo.
  echo   Word est toujours ouvert. Fermez Word, puis relancez ce fichier.
  echo.
  pause
  exit /b 1
)

set "SANAD_DIR=%APPDATA%\Sanad"
set "SANAD_MAN=%SANAD_DIR%\manifest.xml"
set "SANAD_SITE=https://sanad-word.github.io/word"
set "SANAD_URL=%SANAD_SITE%/manifest.xml"
set "SANAD_LIST=%SANAD_DIR%\polices.txt"
set "FONT_DIR=%LOCALAPPDATA%\Microsoft\Windows\Fonts"
set "FONT_KEY=HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
set "FONT_KEY_ALL=HKLM\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
set "FONTS_NEW="
set "FONTS_FAILED="

if not exist "%SANAD_DIR%" mkdir "%SANAD_DIR%"

echo   Telechargement du manifeste Sanad...
call :download "%SANAD_URL%" "%SANAD_MAN%"
if not exist "%SANAD_MAN%" (
  echo.
  echo   ERREUR : impossible de telecharger le manifeste.
  echo   Verifiez votre connexion Internet puis relancez ce fichier.
  echo.
  pause
  exit /b 1
)

reg add "HKCU\Software\Microsoft\Office\16.0\WEF\Developer" /v "%SANAD_MAN%" /t REG_SZ /d "%SANAD_MAN%" /f >nul
if errorlevel 1 (
  echo.
  echo   ERREUR : impossible d'enregistrer Sanad pour Word.
  echo.
  pause
  exit /b 1
)

echo   Polices coraniques KFGQPC...
call :font hafs.18.ttf "KFGQPC HAFS Uthmanic Script" a0636e68e375af9552470d67773936f54d536e6586ce2608311b2fe7f9cbec3a
call :font warsh.10.ttf "KFGQPC WARSH Uthmanic Script" e6347a1b4cf0ca32e9cb187a7db8c9ecee0d5e384269ca6a943373a34ff747fb
call :font qaloon.10.ttf "KFGQPC QALOON Uthmanic Script" 95e7f9268fd4ab9f8b79d2ed3827e0c8a78f80195c02c6cbadb97c90d837b1e3

echo.
echo   Sanad est installe.
echo   Ouvrez Word : les boutons de Sanad sont dans l'onglet "Sanad".
echo   Avec Word 2016, 2019 ou 2021 : Insertion ^> Mes complements ^> Sanad.
if defined FONTS_NEW (
  echo.
  echo   Si Word ne propose pas les polices KFGQPC dans sa liste,
  echo   fermez votre session Windows puis rouvrez-la.
)
if defined FONTS_FAILED (
  echo.
  echo   Une police n'a pas pu etre installee.
  echo   Sanad fonctionne sans elles, mais le texte coranique s'affiche
  echo   alors avec une autre police. Relancez ce fichier pour reessayer.
)
echo.
echo   Licence des polices : %SANAD_SITE%/fonts/LICENCE-KFGQPC.txt
echo   Pour desinstaller : lancez "Desinstaller-Sanad.cmd".
echo.
pause
exit /b 0

rem ---------------------------------------------------------------------------
rem :download <adresse> <fichier>
:download
if exist "%~2" del /q "%~2"
curl.exe -fsSL -o "%~2" "%~1" 2>nul
if not exist "%~2" (
  set "DL_URL=%~1"
  set "DL_OUT=%~2"
  powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; Invoke-WebRequest -UseBasicParsing -Uri $env:DL_URL -OutFile $env:DL_OUT" >nul 2>&1
)
exit /b 0

rem ---------------------------------------------------------------------------
rem :font <fichier> <famille> <sha256>
rem Une police deja installee (pour ce compte ou pour l'ordinateur) n'est pas
rem remplacee. Le fichier telecharge est installe seulement si son empreinte
rem SHA-256 est la bonne. Chaque police installee est notee dans polices.txt
rem pour que Desinstaller-Sanad.cmd retire celles-la, et elles seules.
:font
reg query "%FONT_KEY%" 2>nul | find /I "%~2" >nul
if not errorlevel 1 (
  echo     %~2 : deja installee.
  exit /b 0
)
reg query "%FONT_KEY_ALL%" 2>nul | find /I "%~2" >nul
if not errorlevel 1 (
  echo     %~2 : deja installee.
  exit /b 0
)
set "FONT_TMP=%TEMP%\sanad-%~1"
call :download "%SANAD_SITE%/fonts/%~1" "%FONT_TMP%"
if not exist "%FONT_TMP%" goto font_failed
certutil -hashfile "%FONT_TMP%" SHA256 2>nul | findstr /I /X "%~3" >nul
if errorlevel 1 (
  del /q "%FONT_TMP%"
  goto font_failed
)
if not exist "%FONT_DIR%" mkdir "%FONT_DIR%"
copy /y "%FONT_TMP%" "%FONT_DIR%\%~1" >nul
del /q "%FONT_TMP%"
if not exist "%FONT_DIR%\%~1" goto font_failed
reg add "%FONT_KEY%" /v "%~2 Regular (TrueType)" /t REG_SZ /d "%FONT_DIR%\%~1" /f >nul
if errorlevel 1 (
  del /q "%FONT_DIR%\%~1"
  goto font_failed
)
>>"%SANAD_LIST%" echo %~1^|%~2 Regular (TrueType)
set "FONTS_NEW=1"
echo     %~2 : installee.
exit /b 0
:font_failed
set "FONTS_FAILED=1"
echo     %~2 : ECHEC (telechargement ou empreinte incorrecte).
exit /b 0
