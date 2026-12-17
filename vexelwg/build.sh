#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
output=$(realpath -m "${1:?output directory required}")
mkdir -p "$output"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
version=3.1.20260814
curl -fLsS --retry 2 "https://github.com/amnezia-vpn/amneziawg-go/archive/refs/tags/v$version.zip" -o "$work/upstream.zip"
(cd "$work" && printf '%s\n' 'a95853baa25d438a3e92ea5207bd315e3a45143b5209488ebf7f0b44e2e2bcc3  upstream.zip' | sha256sum -c -)
unzip -q "$work/upstream.zip" -d "$work"
cd "$work/amneziawg-go-$version"
git apply "$here/handshake.patch"
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 "${VEXEL_GO:-go}" build -trimpath -buildvcs=false -ldflags='-s -w' -o "$output/vexelwg-linux-amd64" .
cp LICENSE "$output/LICENSE"
