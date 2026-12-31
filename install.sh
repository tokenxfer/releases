#!/bin/sh
set -eu
fail() { echo "$*" >&2; exit 1; }
[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] ||
    fail '目前仅支持 Apple 芯片的 Mac，请在对应设备上安装。'
version=${TX_VERSION:-latest}
case "$version" in *[!A-Za-z0-9._-]*|.|..) fail '版本号无效' ;; esac
TX_GITHUB_REPO="${TX_GITHUB_REPO:-tokenxfer/releases}"
base="https://github.com/$TX_GITHUB_REPO/releases"
if [ -n "${TX_DOWNLOAD_URL:-}" ]; then
    url=$TX_DOWNLOAD_URL
elif [ -n "${TX_DOWNLOAD_BASE:-}" ]; then
    url="${TX_DOWNLOAD_BASE%/}/$version/TokenXfer-$version-darwin-arm64.zip"
elif [ "$version" = latest ]; then
    url="$base/latest/download/TokenXfer-darwin-arm64.zip"
else
    url="$base/download/$version/TokenXfer-$version-darwin-arm64.zip"
fi
case "$url" in https://*) ;; *) fail '下载地址须使用 HTTPS' ;; esac
archive=${url%%\?*}
name=${archive##*/}
dest=${TX_INSTALL_DIR:-/Applications}
if [ -z "${TX_INSTALL_DIR:-}" ] && [ ! -w "$dest" ]; then dest="$HOME/Applications"; fi
app="$dest/TokenXfer.app"
echo "下载 ${archive}，校验 SHA256 后安装到 $app"
if [ "${TX_DRY_RUN:-0}" = 1 ]; then
    echo '仅预览，未下载或写入文件。'
    exit 0
fi
mkdir -p "$dest"
work=$(mktemp -d "$dest/.tokenxfer.XXXXXX")
cleanup() {
    rm -rf "$work"
}
trap cleanup EXIT
trap 'exit 1' INT HUP TERM
download() { curl --proto '=https' --proto-redir '=https' -fsSL --retry 2 -o "$2" "$1"; }
download "$url" "$work/app.zip"
expected=${TX_SHA256:-}
if [ -z "$expected" ]; then
    download "${archive%/*}/SHA256SUMS.txt" "$work/sums"
    expected=$(awk -v file="$name" '$2==file || $2=="*"file || $2=="./"file {print $1}' "$work/sums")
fi
actual=$(shasum -a 256 "$work/app.zip" | awk '{print $1}')
[ "${#expected}" = 64 ] && [ "$actual" = "$(printf %s "$expected" | tr A-F a-f)" ] || fail '安装包校验失败，原版本未变动。'
ditto -x -k "$work/app.zip" "$work/unpacked"
bundle="$work/unpacked/TokenXfer.app"
for file in TokenXfer tx-daemon; do
    binary="$bundle/Contents/MacOS/$file"
    [ -f "$binary" ] && [ -x "$binary" ] && [ ! -L "$binary" ] || fail "安装包缺少可执行文件 $file"
done
/usr/bin/codesign --verify --deep --strict "$bundle"
# RENAME_SWAP keeps the old bundle in the staging directory until verification.
swap_apps() {
    /usr/bin/osascript -l JavaScript -e '
        ObjC.bindFunction("renamex_np", ["int", ["string", "string", "unsigned int"]])
        function run(args) {
            if ($.renamex_np(args[0], args[1], 2) !== 0) throw Error("无法原子交换应用")
        }' "$bundle" "$app"
}
if [ -e "$app" ]; then
    swap_apps
    if ! /usr/bin/codesign --verify --deep --strict "$app"; then
        swap_apps || { trap - EXIT; fail "请从 $bundle 恢复原版本"; }
        fail '安装失败，已恢复原版本。'
    fi
else
    mv "$bundle" "$app"
fi
echo "已安装到 ${app}，可在访达中双击 TokenXfer 启动。"
if [ "${1:-}" = --open ]; then open "$app"; fi
