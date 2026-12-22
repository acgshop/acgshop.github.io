#!/bin/sh
# ACG Payer (Payout Desk) installer for macOS.
#
#   curl -fsSL https://acgshop.github.io/payer/install.sh | sh
#
# Options (pass after `sh -s --`):
#   --dir PATH     install into PATH instead of /Applications (or ~/Applications)
#   --no-launch    do not open the app after installing
#   --uninstall    remove the app (the encrypted wallet and settings are kept)
#
# Environment:
#   ACGPAY_DOWNLOAD_BASE   alternative base URL for the release files (mirrors); the SHA-256 below is still enforced
#
# Files fetched with curl carry no quarantine flag, so macOS opens the app without asking; integrity comes from the
# SHA-256 pinned in this script, which is served from the same GitHub Pages site as the instructions.

set -eu

VERSION="1.1.3"
TAG="payer-v1.1.3"
REPO="acgshop/acgshop.github.io"
ASSET="ACG-Payer-1.1.3-macOS.zip"
SHA256="9344774af44b12c39e88727b5782d270a9e8ec868522a5cb099d985e01b6fc84"
APP_NAME="ACG Payer"
BUNDLE_ID="net.acgshop.payer"
DATA_DIR="$HOME/Library/Application Support/net.acgshop.payer"
MIN_MACOS_MAJOR=11

main() {
    setup_text
    dest=""
    launch=1
    action="install"
    while [ $# -gt 0 ]; do
        case "$1" in
            --dir) [ $# -ge 2 ] || fail "$T_BAD_ARGS"; dest="$2"; shift 2 ;;
            --no-launch) launch=0; shift ;;
            --uninstall) action="uninstall"; shift ;;
            -h|--help) sed -n '2,15p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'; exit 0 ;;
            *) fail "$T_BAD_ARGS: $1" ;;
        esac
    done
    [ "$(uname -s)" = "Darwin" ] || fail "$T_UNSUPPORTED"
    # "/Applications/" and "/Applications" are the same folder
    while [ "${dest%/}" != "$dest" ] && [ "$dest" != "/" ]; do dest="${dest%/}"; done

    if [ "$action" = "uninstall" ]; then
        uninstall "$dest"
        return
    fi

    major="$(sw_vers -productVersion | cut -d. -f1)"
    case "$major" in ''|*[!0-9]*) ;; *) [ "$major" -ge "$MIN_MACOS_MAJOR" ] || fail "$T_OLD_MACOS" ;; esac
    [ -n "$dest" ] || dest="$(default_dest)"

    base="${ACGPAY_DOWNLOAD_BASE:-https://github.com/$REPO/releases/download/$TAG}"
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/acg-payer.XXXXXX")"
    trap 'rm -rf "$tmp"' EXIT INT TERM

    title
    step "$T_DOWNLOADING $VERSION"
    attempt=1
    while :; do
        download "$base/$ASSET" "$tmp/$ASSET"
        [ "$attempt" -eq 1 ] && step "$T_VERIFYING"
        [ "$(shasum -a 256 "$tmp/$ASSET" | awk '{ print $1 }')" = "$SHA256" ] && break
        [ "$attempt" -lt 3 ] || fail "$T_BAD_CHECKSUM"
        hint "$T_RETRYING"
        attempt=$((attempt + 1))
    done

    mkdir -p "$tmp/unpacked"
    ditto -x -k "$tmp/$ASSET" "$tmp/unpacked"
    app_src="$tmp/unpacked/$APP_NAME.app"
    [ -d "$app_src" ] || fail "$T_BAD_ARCHIVE"
    codesign --verify --deep --strict "$app_src" >/dev/null 2>&1 || fail "$T_BAD_SIGNATURE"

    step "$T_INSTALLING"
    quit_running
    mkdir -p "$dest"
    target="$dest/$APP_NAME.app"
    # a link (even a broken one) is replaced, never followed
    if [ -e "$target" ] || [ -L "$target" ]; then rm -rf "$target"; fi
    ditto "$app_src" "$target"
    xattr -dr com.apple.quarantine "$target" 2>/dev/null || true
    done_line "$T_DONE $VERSION → $target"

    if [ "$launch" -eq 1 ]; then
        open "$target"
        hint "$T_LAUNCHED"
    fi
    hint "$T_UPDATE_HINT"
}

uninstall() {
    title
    step "$T_UNINSTALLING"
    quit_running
    removed=0
    # with --dir only that folder; otherwise the two default places
    if [ -n "$1" ]; then places="$1"; else places="/Applications
$HOME/Applications"; fi
    old_ifs=$IFS
    IFS='
'
    for dir in $places; do
        if [ -d "$dir/$APP_NAME.app" ] || [ -L "$dir/$APP_NAME.app" ]; then
            rm -rf "$dir/$APP_NAME.app"
            removed=1
        fi
    done
    IFS=$old_ifs
    if [ "$removed" -eq 1 ]; then done_line "$T_UNINSTALLED"; else done_line "$T_NOT_INSTALLED"; fi
    [ -d "$DATA_DIR" ] && hint "$T_DATA_KEPT $DATA_DIR"
    return 0
}

default_dest() {
    if [ -w "/Applications" ]; then echo "/Applications"; else echo "$HOME/Applications"; fi
}

download() {
    case "$1" in
        https://*) proto="--proto =https --tlsv1.2" ;;
        *) proto="" ;;
    esac
    meter="--silent"
    [ -t 2 ] && meter="--progress-bar"
    # shellcheck disable=SC2086
    curl -fL $meter --show-error --retry 3 --retry-delay 2 --connect-timeout 15 --speed-limit 1024 --speed-time 60 \
        $proto -o "$2" "$1" || fail "$T_DOWNLOAD_FAILED: $1
    $T_MIRROR_HINT"
}

# Asks the app to quit and waits for it; never kills it, which could stop it in the middle of a payment.
quit_running() {
    if pgrep -x acgpay >/dev/null 2>&1; then
        osascript -e "tell application id \"$BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
        i=0
        while pgrep -x acgpay >/dev/null 2>&1 && [ $i -lt 120 ]; do sleep 0.25; i=$((i + 1)); done
        if pgrep -x acgpay >/dev/null 2>&1; then fail "$T_STILL_RUNNING"; fi
    fi
}

setup_text() {
    if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
        BOLD="$(printf '\033[1m')"; DIM="$(printf '\033[2m')"; GREEN="$(printf '\033[32m')"
        RED="$(printf '\033[31m')"; BLUE="$(printf '\033[34m')"; RESET="$(printf '\033[0m')"
    else
        BOLD=""; DIM=""; GREEN=""; RED=""; BLUE=""; RESET=""
    fi
    lang="${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}"
    [ -n "$lang" ] || lang="$(defaults read -g AppleLocale 2>/dev/null || echo en)"
    case "$lang" in
        zh_TW*|zh_HK*|zh_MO*|zh-Hant*|zh_Hant*)
            T_DOWNLOADING="下載打款台"; T_VERIFYING="核對檔案指紋"; T_INSTALLING="安裝"; T_DONE="安裝完成"
            T_LAUNCHED="打款台已開啟。"; T_UPDATE_HINT="有新版本時，重新執行同一行指令即可更新；錢包與設定會保留。"
            T_UNINSTALLING="移除打款台"; T_UNINSTALLED="已移除"; T_NOT_INSTALLED="沒有找到已安裝的打款台"
            T_DATA_KEPT="加密的錢包與設定仍保留在："; T_UNSUPPORTED="這個指令適用於 macOS；Windows 請使用 PowerShell 指令"
            T_OLD_MACOS="需要 macOS 11 或更新版本"; T_DOWNLOAD_FAILED="下載失敗"; T_BAD_CHECKSUM="檔案指紋不符，已中止安裝"
            T_BAD_ARCHIVE="安裝包內容不正確"; T_BAD_SIGNATURE="App 簽章驗證失敗"; T_BAD_ARGS="參數錯誤"
            T_RETRYING="下載不完整，重新下載…"; T_MIRROR_HINT="若 GitHub 在你的網路很慢，可把 ACGPAY_DOWNLOAD_BASE 設為發佈檔案的鏡像網址（檔案指紋仍會核對）。"
            T_STILL_RUNNING="打款台還在執行（可能正在打款），請先在 App 裡結束它，再重新執行這行指令。" ;;
        zh*)
            T_DOWNLOADING="下载打款台"; T_VERIFYING="核对文件指纹"; T_INSTALLING="安装"; T_DONE="安装完成"
            T_LAUNCHED="打款台已打开。"; T_UPDATE_HINT="有新版本时，重新运行同一行命令即可更新；钱包与设置会保留。"
            T_UNINSTALLING="卸载打款台"; T_UNINSTALLED="已卸载"; T_NOT_INSTALLED="没有找到已安装的打款台"
            T_DATA_KEPT="加密的钱包与设置仍保留在："; T_UNSUPPORTED="这个命令适用于 macOS；Windows 请使用 PowerShell 命令"
            T_OLD_MACOS="需要 macOS 11 或更高版本"; T_DOWNLOAD_FAILED="下载失败"; T_BAD_CHECKSUM="文件指纹不符，已中止安装"
            T_BAD_ARCHIVE="安装包内容不正确"; T_BAD_SIGNATURE="App 签名验证失败"; T_BAD_ARGS="参数错误"
            T_RETRYING="下载不完整，重新下载…"; T_MIRROR_HINT="若 GitHub 在你的网络很慢，可将 ACGPAY_DOWNLOAD_BASE 设为发布文件的镜像地址（文件指纹仍会核对）。"
            T_STILL_RUNNING="打款台还在运行（可能正在打款），请先在 App 里退出，再重新运行这行命令。" ;;
        ja*)
            T_DOWNLOADING="送金デスクをダウンロード"; T_VERIFYING="ファイルの指紋を確認"; T_INSTALLING="インストール"; T_DONE="インストール完了"
            T_LAUNCHED="送金デスクを起動しました。"; T_UPDATE_HINT="新しいバージョンが出たら同じコマンドを再実行すると更新できます。ウォレットと設定は残ります。"
            T_UNINSTALLING="送金デスクをアンインストール"; T_UNINSTALLED="削除しました"; T_NOT_INSTALLED="インストールされた送金デスクが見つかりません"
            T_DATA_KEPT="暗号化されたウォレットと設定はここに残っています："; T_UNSUPPORTED="このコマンドは macOS 用です。Windows では PowerShell のコマンドを使ってください"
            T_OLD_MACOS="macOS 11 以降が必要です"; T_DOWNLOAD_FAILED="ダウンロードに失敗しました"; T_BAD_CHECKSUM="ファイルの指紋が一致しないため中止しました"
            T_BAD_ARCHIVE="パッケージの内容が正しくありません"; T_BAD_SIGNATURE="App の署名を検証できません"; T_BAD_ARGS="引数が正しくありません"
            T_RETRYING="ダウンロードが不完全なため再試行します…"; T_MIRROR_HINT="GitHub が遅い場合は ACGPAY_DOWNLOAD_BASE にリリースファイルのミラーを設定してください（指紋は引き続き確認されます）。"
            T_STILL_RUNNING="送金デスクがまだ動いています（送金中かもしれません）。App を終了してから、もう一度このコマンドを実行してください。" ;;
        *)
            T_DOWNLOADING="Downloading Payout Desk"; T_VERIFYING="Checking the file fingerprint"; T_INSTALLING="Installing"; T_DONE="Installed"
            T_LAUNCHED="Payout Desk is open."; T_UPDATE_HINT="When a new version is out, run the same command again to update; your wallet and settings stay."
            T_UNINSTALLING="Removing Payout Desk"; T_UNINSTALLED="Removed"; T_NOT_INSTALLED="Payout Desk is not installed"
            T_DATA_KEPT="The encrypted wallet and settings are kept in:"; T_UNSUPPORTED="This command is for macOS. On Windows use the PowerShell command"
            T_OLD_MACOS="macOS 11 or later is required"; T_DOWNLOAD_FAILED="Download failed"; T_BAD_CHECKSUM="File fingerprint mismatch, installation stopped"
            T_BAD_ARCHIVE="Unexpected package contents"; T_BAD_SIGNATURE="App signature check failed"; T_BAD_ARGS="Invalid arguments"
            T_RETRYING="The download was incomplete, trying again…"; T_MIRROR_HINT="If GitHub is slow on your network, set ACGPAY_DOWNLOAD_BASE to a mirror of the release files (the fingerprint is still checked)."
            T_STILL_RUNNING="Payout Desk is still running (it may be paying). Quit it in the app, then run this command again." ;;
    esac
}

title() { printf '\n%s%s◆ ACG Payer%s\n\n' "$BOLD" "$BLUE" "$RESET"; }
step() { printf '  %s›%s %s\n' "$BLUE" "$RESET" "$1"; }
done_line() { printf '\n  %s✓%s %s%s%s\n' "$GREEN" "$RESET" "$BOLD" "$1" "$RESET"; }
hint() { printf '    %s%s%s\n' "$DIM" "$1" "$RESET"; }
fail() { printf '\n  %s✗ %s%s\n\n' "$RED" "$1" "$RESET" >&2; exit 1; }

main "$@"
