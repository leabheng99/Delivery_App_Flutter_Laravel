@echo off
title "Start Food Delivery Backend & Update IP"
echo ===================================================
echo Starting Automation Script...
echo ===================================================
PowerShell -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0start_server.ps1'"
pause
