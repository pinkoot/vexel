#!/bin/bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
archive=$(realpath "${1:?path to the Windows tunnel source archive required}")
output=$(realpath -m "${2:?output DLL path required}")
compiler=${CC:-x86_64-w64-mingw32-gcc}
go=${VEXEL_GO:-go}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

printf '%s  %s\n' d941861e3c0fada70b6b66b08aad4c77098d612aa11dd41b8ad70dd8afa6c61b "$archive" | sha256sum -c -
unzip -q "$archive" -d "$work"
cd "$work/amneziawg-windows-3.1.20260814"
source_dir=$("$go" mod download -json github.com/amnezia-vpn/amneziawg-go/v3 | python3 -c 'import json, sys; print(json.load(sys.stdin)["Dir"])')
mkdir "$work/awg-go"
cp -a "$source_dir/." "$work/awg-go/"
chmod -R u+w "$work/awg-go"
git -C "$work/awg-go" apply "$here/handshake.patch"
sed -i 's/Administrators\\AmneziaWG\\/Administrators\\VexelWG\\/' "$work/awg-go/ipc/uapi_windows.go" services/names.go
rg -Fq 'Administrators\VexelWG\' "$work/awg-go/ipc/uapi_windows.go"
sed -i 's/"AmneziaWGTunnel\$"/"VexelWGTunnel$"/' services/names.go
sed -i 's/filepath.Join(root, "AmneziaWG")/filepath.Join(root, "Vexel VPN")/' conf/path_windows.go
"$go" mod edit -replace "github.com/amnezia-vpn/amneziawg-go/v3=$work/awg-go"
GOOS=windows GOARCH=amd64 CGO_ENABLED=1 CC="$compiler" "$go" build -buildmode=c-shared -buildvcs=false -trimpath -ldflags='-s -w' -o "$work/tunnel.dll" .
mkdir -p "$(dirname "$output")"
install -m 644 "$work/tunnel.dll" "$output"
