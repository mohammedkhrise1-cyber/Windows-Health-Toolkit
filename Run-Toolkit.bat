@echo off
title Windows Health & Maintenance Toolkit
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', '\"%~dp0Windows-Health-Toolkit.ps1\"'"