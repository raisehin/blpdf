@echo off
set BUILDC=C:\Users\rhais\Documents\buildlang-v2.11.2-x86_64-pc-windows-msvc\buildc.exe
"%BUILDC%" bpdf.bld -O 3 -o bpdf.exe
if errorlevel 1 exit /b 1
echo Built bpdf.exe
