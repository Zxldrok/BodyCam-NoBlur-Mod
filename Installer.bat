@echo off
setlocal EnableDelayedExpansion
title BodyCam NoBlur - Installer v1.0

set "EXE=Bodycam-Win64-Shipping.exe"
set "PAK=pakchunk99-Mods_NoBlur_Updated_P.pak"
set "HERE=%~dp0"

echo.
echo ======================================================
echo   BodyCam NoBlur / Face Censor Removal - Installer 1.0
echo ======================================================
echo.

rem --- The game must be closed ---
tasklist /FI "IMAGENAME eq %EXE%" 2>nul | find /I "%EXE%" >nul
if %errorlevel% equ 0 (
    echo [ERROR] Close the game before installing.
    echo.
    pause
    exit /b 1
)

rem --- Locate the game ---
set "GAMEDIR="
if not "%~1"=="" (
    if exist "%~1\%EXE%" set "GAMEDIR=%~1"
)

if not defined GAMEDIR (
    if exist "%USERPROFILE%\Desktop\Jeux\Bodycam-AnkerGames\Bodycam\Bodycam\%EXE%" (
        set "GAMEDIR=%USERPROFILE%\Desktop\Jeux\Bodycam-AnkerGames\Bodycam\Bodycam"
    )
)

if not defined GAMEDIR (
    echo Looking for %EXE% ...
    for %%P in ("%USERPROFILE%\Desktop" "%USERPROFILE%\Downloads" "%USERPROFILE%\Documents" "C:\Program Files" "C:\Program Files (x86)" "D:\" "E:\") do (
        if exist %%~P (
            for /f "delims=" %%F in ('dir /b /s /a-d "%%~P\%EXE%" 2^>nul') do (
                if not defined GAMEDIR set "GAMEDIR=%%~dpF"
            )
        )
    )
)

if not defined GAMEDIR (
    echo Game not found automatically.
    set /p "GAMEDIR=Enter the folder containing %EXE%: "
)

if not exist "%GAMEDIR%\%EXE%" (
    echo [ERROR] Invalid game folder: !GAMEDIR!
    echo Tip: drag the game folder onto Installer.bat
    echo.
    pause
    exit /b 1
)

for %%G in ("%GAMEDIR%\..\..") do set "ROOT=%%~fG"
set "PAKS=%ROOT%\Content\Paks"
set "UE4SS=%GAMEDIR%\ue4ss"

echo Game folder : !GAMEDIR!
echo Game root   : !ROOT!
echo.

rem --- Proxy DLL ---
copy /Y "!HERE!Files\dwmapi.dll" "!GAMEDIR!\dwmapi.dll" >nul
if errorlevel 1 goto fail

rem --- UE4SS ---
if not exist "!UE4SS!" (
    echo Installing RE-UE4SS v4.0.0 ...
    xcopy /E /I /Y /Q "!HERE!Files\UE4SS\*" "!UE4SS!\" >nul
    if errorlevel 1 goto fail
) else (
    echo RE-UE4SS already present: keeping your DLL and settings.
    xcopy /E /I /Y /Q "!HERE!Files\UE4SS\Mods\NoBlur\*" "!UE4SS!\Mods\NoBlur\" >nul
    if errorlevel 1 goto fail
    findstr /I /C:"NoBlur : 1" "!UE4SS!\Mods\mods.txt" >nul
    if errorlevel 1 >>"!UE4SS!\Mods\mods.txt" echo NoBlur : 1
)

rem --- PAK ---
copy /Y "!HERE!Files\!PAK!" "!PAKS!\!PAK!" >nul
if errorlevel 1 goto fail

rem --- Disable the stale UnBodycam PAK ---
if exist "!PAKS!\pakchunk99-Mods_UnBodycam_P.pak" (
    move /Y "!PAKS!\pakchunk99-Mods_UnBodycam_P.pak" "!PAKS!\pakchunk99-Mods_UnBodycam_P.pak.disabled" >nul 2>&1
    echo Old UnBodycam PAK renamed to .disabled
)

echo.
echo [OK] Installation complete. You can launch the game now.
echo Logs: Binaries\Win64\ue4ss\UE4SS.log and NoBlur_log.txt
echo.
pause
exit /b 0

:fail
echo.
echo [ERROR] A copy operation failed. Check that the game is closed
echo and that you have write access to the game folder.
echo.
pause
exit /b 1
