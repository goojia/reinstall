#!/bin/sh
# 开机后确保 tailscale 已登录
# 节点身份(state)已从安装环境带入时直接恢复, 否则用 auth key 登录

socket=/run/tailscale/tailscaled.sock

for _ in $(seq 1 30); do
    [ -S "$socket" ] && break
    sleep 1
done

if /usr/local/bin/tailscale --socket="$socket" status --json 2>/dev/null |
    grep -q '"BackendState": "Running"'; then
    # 安装环境里关了 MagicDNS 保护安装网络, 新系统恢复默认
    /usr/local/bin/tailscale --socket="$socket" set --accept-dns=true || true
else
    /usr/local/bin/tailscale --socket="$socket" up \
        --auth-key=file:/usr/local/etc/tailscale/authkey --accept-dns=true
fi
