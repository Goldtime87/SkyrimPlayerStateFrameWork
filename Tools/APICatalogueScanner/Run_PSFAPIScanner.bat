@echo off
setlocal
where py.exe >nul 2>&1
if not errorlevel 1 (
    py -3 "%~dp0PSFAPIScanner_1.py"
) else (
    where python.exe >nul 2>&1
    if errorlevel 1 (
        echo Python 3 was not found. Install Python with Tkinter first.
        pause
        exit /b 1
    )
    python "%~dp0PSFAPIScanner_1.py"
)
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" pause
exit /b %RESULT%
