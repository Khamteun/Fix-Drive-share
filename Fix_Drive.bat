@echo off
:: ======================================
::  Auto Run Fix-DriveShare-AutoUnlock.ps1 as Admin
:: ======================================

:: ตรวจสอบสิทธิ์แอดมิน
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo 🔒 กำลังเปิด PowerShell ด้วยสิทธิ์ Administrator...
    powershell -Command "Start-Process PowerShell -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0Fix-DriveShare-AutoUnlock.ps1\"' -Verb RunAs"
    exit /b
)

:: ถ้าเป็นแอดมินแล้ว ให้รันสคริปต์เลย
powershell -ExecutionPolicy Bypass -File "%~dp0Fix-DriveShare-AutoUnlock.ps1"
pause
