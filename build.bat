@echo off
if exist "%~dp0build_cache.ps1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_cache.ps1"
    exit /b %errorlevel%
)
buildc blpdf.bld -O 3 -o blpdf.exe
if errorlevel 1 exit /b 1
echo Built blpdf.exe
