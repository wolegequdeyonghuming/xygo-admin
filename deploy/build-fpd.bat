@echo off
rem ============================================================
rem 构建 daily 二进制（linux/amd64 静态），产物：deploy\daily
rem 每次改后端代码后运行本脚本，并提交 deploy\daily
rem ============================================================
cd /d "%~dp0..\server"
set CGO_ENABLED=0
set GOOS=linux
set GOARCH=amd64
go build -o "..\deploy\fpd" .
echo.
echo OK: ..\deploy\fpd
