#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
    printf 'Usage: %s <android-ndk> <output-dir>\n' "$0" >&2
    exit 2
fi

ndk=$(realpath "$1")
output=$(realpath -m "$2")
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

version=3.1.20260814
module=github.com/amnezia-vpn/amneziawg-go/v3
git clone --quiet --depth 1 --branch "v$version" \
    https://github.com/amnezia-vpn/amneziawg-android.git "$work/android"

cd "$work/android/tunnel/tools/libwg-go"
module_cache=$(go env GOMODCACHE)
go mod download "$module@v$version"
cp -R "$module_cache/$module@v$version" "$work/engine"
chmod -R u+w "$work/engine"
patch --batch -d "$work/engine" -p1 < "$script_dir/android-handshake.patch"
patch --batch -p1 < "$script_dir/android-jni.patch"
go mod edit -replace "$module=$work/engine"

mkdir -p "$output"
export GOOS=android GOARCH=arm64 CGO_ENABLED=1
export CC="$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android30-clang"
export CGO_LDFLAGS='-Wl,-soname=libwg-go.so -Wl,-z,max-page-size=16384'
go build -tags linux -buildmode=c-shared -trimpath -buildvcs=false \
    -ldflags='-s -w -buildid=' -o "$output/libwg-go.so" .
