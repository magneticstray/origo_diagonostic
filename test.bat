@echo off
setlocal enabledelayedexpansion
set found=0
set env_ok=0

echo Checking Dasai Mochi Bot Python environment...
echo.

for %%p in ("%USERPROFILE%\Miniconda3" "%USERPROFILE%\miniconda3" "%LOCALAPPDATA%\miniconda3" "%LOCALAPPDATA%\Miniconda3" "C:\Miniconda3" "C:\ProgramData\Miniconda3") do (
    if exist "%%~p\envs\origo_env\python.exe" (
        echo [FOUND] origo_env Python: %%~p\envs\origo_env\python.exe
        "%%~p\envs\origo_env\python.exe" --version
        "%%~p\envs\origo_env\python.exe" -c "import cv2, mediapipe as mp; _ = mp.solutions.hands; _ = mp.solutions.face_mesh; print('[OK] cv2 ' + cv2.__version__ + ' + mediapipe ' + mp.__version__ + ' (hands & face_mesh ready)')" 2>nul && (
            set env_ok=1
        ) || (
            echo [WARN] origo_env found, but cv2 / mediapipe.solutions check failed. Re-run env.bat.
        )
        set found=1
    )
)

echo.
echo Searching PATH for Python 3.9, 3.10, 3.11...
for /f "tokens=*" %%i in ('where python 2^>nul') do (
    "%%i" --version 2>nul > "%TEMP%\origo_ver.txt" && (
        set /p ver=<"%TEMP%\origo_ver.txt"
        for %%v in (3.9 3.10 3.11) do (
            echo !ver!|findstr /c:"Python %%v." >nul && (
                echo [FOUND] Python %%v: %%i
                set found=1
            )
        )
    )
)
del "%TEMP%\origo_ver.txt" 2>nul

echo.
if !env_ok! equ 1 (
    echo SUCCESS: origo_env is ready for expression.py / gesture_control.py!
    echo Press any key to exit...
    pause >nul
    exit /b 0
) else if !found! equ 1 (
    echo Target Python found, but origo_env packages are not verified yet. Run env.bat.
    echo Press any key to exit...
    pause >nul
    exit /b 1
) else (
    echo No origo_env or target Python 3.9-3.11 versions found. Run mini39.bat then env.bat.
    echo Press any key to exit...
    pause >nul
    exit /b 1
)
