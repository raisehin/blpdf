@echo off
buildc bpdf.bld -O 3 -o bpdf.exe
if errorlevel 1 exit /b 1
echo Built bpdf.exe
