#!/bin/ash
# shellcheck shell=dash
# trans.sh/debian.cfg 共用此脚本

# debian 9 不支持 set -E
set -e

get_cloudflared_url() {
    # 传入 linux 或者 windows
    local os_type=$1
    local os_bit=${2:-64}

    arch=$(
        case "$(uname -m)" in
        x86_64)
            case "$os_bit" in
            32) echo 386 ;;
            64) echo amd64 ;;
            esac
            ;;
        aarch64) echo arm64 ;;
        esac
    )

    if [ -z "$arch" ]; then
        echo "unsupported arch: $(uname -m)" >&2
        return 1
    fi

    # 官方 latest 链接会自动跳到最新版本
    # 注意：南京大学镜像没有镜像 cloudflare/cloudflared，国内也只能直连 github
    case "$os_type" in
    linux)
        echo "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-$arch"
        ;;
    windows)
        echo "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-$arch.exe"
        ;;
    *)
        echo "unsupported os: $os_type" >&2
        return 1
        ;;
    esac
}

get_cloudflared_url "$@"
