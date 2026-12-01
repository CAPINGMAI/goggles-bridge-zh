@echo off
chcp 65001 >nul
title Goggles Bridge Chinese Patch - Install
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-zh.ps1"
