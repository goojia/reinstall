@echo off
rem 安装 tailscale 并用 auth key 加入网络
rem 由组策略开机脚本或 SetupComplete 以 SYSTEM 身份运行

cd /d "%~dp0"

rem auth key 只允许 SYSTEM 和管理员读取
icacls authkey /inheritance:r /grant:r *S-1-5-18:F *S-1-5-32-544:F >nul 2>&1

rem 静默安装官方安装包, 服务会自动注册为开机启动
start /wait "" tailscale-setup.exe /quiet /norestart

rem 等待 tailscale.exe 出现
for /l %%i in (1,1,60) do (
    if exist "%ProgramFiles%\Tailscale\tailscale.exe" goto :installed
    ping -n 2 127.0.0.1 >nul
)
goto :cleanup

:installed
rem 等待服务就绪后登录, 失败重试
for /l %%i in (1,1,30) do (
    "%ProgramFiles%\Tailscale\tailscale.exe" up --auth-key=file:"%~dp0authkey" && goto :cleanup
    ping -n 6 127.0.0.1 >nul
)

:cleanup
del /f /q authkey tailscale-setup.exe >nul 2>&1
del /f /q "%~f0" >nul 2>&1
