@echo off
chcp 65001 >nul
title Goggles Bridge Chinese Patch - Restore English
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0restore-en.ps1"
