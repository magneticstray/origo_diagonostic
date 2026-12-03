@echo off
setlocal enabledelayedexpansion
pushd "%~dp0"

echo Searching for Miniconda installation...
echo.

set "found=0"
for %%p in ("%USERPROFILE%\Miniconda3" "%USERPROFILE%\miniconda3" "%LOCALAPPDATA%\miniconda3" "%LOCALAPPDATA%\Miniconda3" "C:\Miniconda3" "C:\ProgramData\Miniconda3") do (
    if exist "%%~p\Scripts\conda.exe" (
        set "install_dir=%%~p"
        set "found=1"
        echo Found Miniconda at: %%~p
        goto :create_env
    )
)

if !found! equ 0 (
    echo ERROR: Miniconda not found in common locations.
    echo Please run mini39.bat first or check your installation path.
    echo Press any key to exit...
    pause >nul
    popd
    exit /b 1
)

:create_env
if not exist "environment.yml" (
    echo ERROR: environment.yml not found in "%~dp0"
    echo Press any key to exit...
    pause >nul
    popd
    exit /b 1
)

for /f "tokens=2" %%i in ('findstr /b "name:" environment.yml') do set "venv_name=%%i"
if not defined venv_name set "venv_name=origo_env"

echo.
echo Accepting conda channel Terms of Service ^(if applicable^)...
"!install_dir!\Scripts\conda.exe" tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main >nul 2>&1
"!install_dir!\Scripts\conda.exe" tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r >nul 2>&1
"!install_dir!\Scripts\conda.exe" tos accept --override-channels --channel https://repo.anaconda.com/pkgs/msys2 >nul 2>&1

echo.
if exist "!install_dir!\envs\!venv_name!\python.exe" (
    echo Environment '!venv_name!' already exists. Updating from environment.yml...
    "!install_dir!\Scripts\conda.exe" env update -n "!venv_name!" -f environment.yml --prune
) else (
    echo Creating conda environment '!venv_name!' from environment.yml...
    "!install_dir!\Scripts\conda.exe" env create -f environment.yml
)

if !errorlevel! equ 0 (
    echo.
    echo SUCCESS: Conda environment '!venv_name!' configured!
    echo Verifying OpenCV and MediaPipe...
    "!install_dir!\envs\!venv_name!\python.exe" -c "import cv2, mediapipe as mp; _ = mp.solutions.hands; _ = mp.solutions.face_mesh; print('Verified cv2 ' + cv2.__version__ + ' and mediapipe ' + mp.__version__ + ' (solutions API ready)')"
    if !errorlevel! equ 0 (
        echo.
        echo Activating environment...
        call "!install_dir!\Scripts\activate.bat" !venv_name!
        echo Environment '!venv_name!' is ready!
    ) else (
        echo WARNING: Environment created, but package verification failed.
    )
) else (
    echo ERROR: Failed to set up environment from environment.yml
)

echo Press any key to exit...
pause >nul
popd
endlocal
