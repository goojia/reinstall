@echo off
mode con cp select=437 >nul

rem Windows Deferder 会误报，因此要添加白名单
powershell -ExecutionPolicy Bypass -Command "Add-MpPreference -ExclusionPath '%SystemDrive%\cloudflared\cloudflared.exe'"

rem 启用日志
rem wevtutil set-log Microsoft-Windows-TaskScheduler/Operational /enabled:true

rem 令牌文件只允许 SYSTEM/管理员/LOCAL SERVICE 读取
icacls "%SystemDrive%\cloudflared\token" /inheritance:r /grant:r "*S-1-5-18:F" "*S-1-5-32-544:F" "*S-1-5-19:R" >nul

rem 创建计划任务并立即运行
schtasks /Create /TN "cloudflared" /XML "%SystemDrive%\cloudflared\cloudflared.xml"
schtasks /Run /TN "cloudflared"
del "%SystemDrive%\cloudflared\cloudflared.xml"

rem win10+ 在用户首次登录后，用 LocalService 用户运行的计划任务才会生效
rem 即使手动重启，计划任务也没有运行

rem 如果 10 秒内有 cloudflared 进程，则代表计划任务已经生效，不需要首次登录
rem 如果 10 秒后也没有 cloudflared 进程，则需要临时改用 SYSTEM 用户运行计划任务
for /L %%i in (1,1,10) do (
    timeout 1
    tasklist /FI "IMAGENAME eq cloudflared.exe" | find /I "cloudflared.exe" && (
        goto :end
    )
)

rem 临时改用 SYSTEM 用户运行计划任务
schtasks /Change /TN cloudflared /RU S-1-5-18
schtasks /Run /TN cloudflared

rem 用户登录后改回用 LocalService 运行
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce" /f ^
    /v CloudflaredRunAsLocalService ^
    /t REG_SZ ^
    /d "schtasks /Change /TN cloudflared /RU S-1-5-19"

:end
rem 删除此脚本
del "%~f0"
