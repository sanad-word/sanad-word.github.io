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
set "SANAD_CAT=%SANAD_DIR%\catalogue"
set "SANAD_MAN=%SANAD_CAT%\manifest.xml"
set "SANAD_OLD=%SANAD_DIR%\manifest.xml"
set "SANAD_SITE=https://sanad-word.github.io/word"
set "SANAD_URL=%SANAD_SITE%/manifest.xml"
set "SANAD_GUIDE=https://sanad-word.github.io/guide.html"
set "SANAD_LIST=%SANAD_DIR%\polices.txt"
set "WEF_KEY=HKCU\Software\Microsoft\Office\16.0\WEF"
set "SANAD_CAT_ID={5A4D0C1E-7B3F-4E2A-9C61-5A4D00000001}"
set "FONT_DIR=%LOCALAPPDATA%\Microsoft\Windows\Fonts"
set "FONT_KEY=HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
set "FONT_KEY_ALL=HKLM\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
set "FONTS_NEW="
set "FONTS_FAILED="

rem Le dossier du catalogue est lu par Word comme un dossier partage :
rem \\localhost\C$\... (partage administratif, comptes administrateurs du PC),
rem ou le chemin lui-meme si %APPDATA% est deja sur le reseau.
set "SANAD_UNC=\\localhost\%SANAD_CAT:~0,1%$%SANAD_CAT:~2%"
if "%SANAD_CAT:~0,2%"=="\\" set "SANAD_UNC=%SANAD_CAT%"

if not exist "%SANAD_CAT%" mkdir "%SANAD_CAT%"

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

rem Installation precedente (manifeste dans %SANAD_DIR%, cle Developer).
reg delete "%WEF_KEY%\Developer" /v "%SANAD_OLD%" /f >nul 2>&1
if exist "%SANAD_OLD%" del /q "%SANAD_OLD%"

rem Catalogue approuve (dossier partage) : une fois ajoute dans Word,
rem l'onglet Sanad reste a chaque ouverture. Sinon, cle Developer :
rem Sanad doit etre ouvert depuis Complements dans chaque document.
set "SANAD_MODE=registre"
if exist "%SANAD_UNC%\manifest.xml" set "SANAD_MODE=catalogue"
if "%SANAD_MODE%"=="catalogue" goto catalogue

reg delete "%WEF_KEY%\TrustedCatalogs\%SANAD_CAT_ID%" /f >nul 2>&1
reg add "%WEF_KEY%\Developer" /v "%SANAD_MAN%" /t REG_SZ /d "%SANAD_MAN%" /f >nul
if errorlevel 1 goto reg_failed
goto registered

:catalogue
reg delete "%WEF_KEY%\Developer" /v "%SANAD_MAN%" /f >nul 2>&1
reg add "%WEF_KEY%\TrustedCatalogs\%SANAD_CAT_ID%" /v Id /t REG_SZ /d "%SANAD_CAT_ID%" /f >nul
if errorlevel 1 goto reg_failed
reg add "%WEF_KEY%\TrustedCatalogs\%SANAD_CAT_ID%" /v Url /t REG_SZ /d "%SANAD_UNC%" /f >nul
if errorlevel 1 goto reg_failed
reg add "%WEF_KEY%\TrustedCatalogs\%SANAD_CAT_ID%" /v Flags /t REG_DWORD /d 1 /f >nul
if errorlevel 1 goto reg_failed

:registered

echo   Polices coraniques KFGQPC...
call :font hafs.18.ttf "KFGQPC HAFS Uthmanic Script" a0636e68e375af9552470d67773936f54d536e6586ce2608311b2fe7f9cbec3a
call :font warsh.10.ttf "KFGQPC WARSH Uthmanic Script" e6347a1b4cf0ca32e9cb187a7db8c9ecee0d5e384269ca6a943373a34ff747fb
call :font qaloon.10.ttf "KFGQPC QALOON Uthmanic Script" 95e7f9268fd4ab9f8b79d2ed3827e0c8a78f80195c02c6cbadb97c90d837b1e3

echo.
echo   Sanad est installe.
echo.
if "%SANAD_MODE%"=="catalogue" (
  echo   Derniere etape, une seule fois : ouvrez Word, puis
  echo   Accueil ^> Complements ^> Plus de complements ^(ou Avance^)
  echo   ^> DOSSIER PARTAGE ^> Sanad ^> Ajouter.
  echo   L'onglet "Sanad" sera ensuite la a chaque ouverture de Word.
) else (
  echo   Ouvrez Word, puis Accueil ^> Complements ^> Sanad.
  echo   Votre compte Windows n'est pas administrateur de ce PC :
  echo   refaites ce geste dans chaque nouveau document.
)
echo   Avec Word 2016, 2019 ou 2021 : Insertion ^> Mes complements.
echo.
echo   Le guide de prise en main s'ouvre dans votre navigateur.
start "" "%SANAD_GUIDE%?mode=%SANAD_MODE%"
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

:reg_failed
echo.
echo   ERREUR : impossible d'enregistrer Sanad pour Word.
echo.
pause
exit /b 1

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
