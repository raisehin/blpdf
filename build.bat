@echo off
if exist "%~dp0build_cache.ps1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_cache.ps1"
    exit /b %errorlevel%
)
buildc bpdf.bld -O 3 -o bpdf.exe
if errorlevel 1 exit /b 1
echo Built bpdf.exe
