@echo off
setlocal enabledelayedexpansion
pushd "%~dp0"

set "url=https://repo.anaconda.com/miniconda/Miniconda3-py39_25.9.1-1-Windows-x86_64.exe"
set "filename=Miniconda3-py39_25.9.1-1-Windows-x86_64.exe"
set "install_dir=C:\Miniconda3"

for %%p in ("C:\Miniconda3" "%USERPROFILE%\Miniconda3" "%USERPROFILE%\miniconda3" "%LOCALAPPDATA%\miniconda3" "%LOCALAPPDATA%\Miniconda3" "C:\ProgramData\Miniconda3") do (
    if exist "%%~p\Scripts\conda.exe" (
        echo Miniconda is already installed at: %%~p
        echo You can proceed to run env.bat.
        echo Press any key to exit...
        pause >nul
        popd
        exit /b 0
    )
)

echo Downloading Miniconda 3.9...
curl -L -o "%filename%" "%url%"

if !errorlevel! neq 0 (
    echo Download failed! Trying PowerShell...
    powershell -Command "Invoke-WebRequest -Uri '%url%' -OutFile '%filename%'"
    if !errorlevel! neq 0 (
        echo ERROR: Download failed.
        echo Please call a volunteer to help you out!
        pause >nul
        popd
        exit /b 1
    )
)

echo.
echo Download completed! Installing to %install_dir%...
echo.

start /wait "" "%filename%" /InstallationType=JustMe /RegisterPython=0 /AddToPath=0 /S /D=%install_dir%

if !errorlevel! equ 0 (
    if exist "%install_dir%\Scripts\conda.exe" (
        echo.
        echo SUCCESS: Miniconda installed silently to %install_dir%
        del "%filename%" 2>nul
        echo Installer deleted.
    ) else (
        echo.
        echo WARNING: Installer finished, but conda.exe was not found at %install_dir%.
        echo Please check if Miniconda installed to %USERPROFILE%\miniconda3.
    )
) else (
    echo.
    echo ERROR: Installation failed with error code !errorlevel!
)

echo Press any key to exit...
pause >nul
popd
endlocal
