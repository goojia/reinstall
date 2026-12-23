#!/bin/sh
# 输出 tailscale 官方下载地址
# 用法: get-tailscale-url.sh linux|windows [32|64]

os=$1
bit=${2:-64}

case "$os" in
windows)
    # 官方安装包, 自带 amd64/arm64, 不支持 32 位
    echo "https://pkgs.tailscale.com/stable/tailscale-setup-latest.exe"
    ;;
linux)
    case "$(uname -m)" in
    x86_64)
        if [ "$bit" = 32 ]; then
            arch=386
        else
            arch=amd64
        fi
        ;;
    aarch64) arch=arm64 ;;
    *)
        echo "Unsupported architecture: $(uname -m)" >&2
        exit 1
        ;;
    esac
    # 静态二进制压缩包, 含 tailscale 和 tailscaled
    echo "https://pkgs.tailscale.com/stable/tailscale_latest_${arch}.tgz"
    ;;
*)
    echo "Usage: $0 linux|windows [32|64]" >&2
    exit 1
    ;;
esac
