#!/bin/bash
set -euo pipefail
src=$(cd -- "$(dirname -- "$0")/.." && pwd)
workspace=$(dirname "$src")
win="$workspace/.build-deps/windows"
build="$win/client-build"
qt="$win/Qt/6.10.1/msvc2022_64"
nsis="$win/deb-tools/root/usr"
for artifact in "$win/deps/lib/ssh.lib" "$win/deps/bin/tunnel.dll" "$nsis/bin/makensis"; do
    if [[ ! -f "$artifact" ]]; then
        printf 'Missing Windows build dependency: %s\n' "$artifact" >&2
        exit 1
    fi
done

cmake -S "$src" -B "$build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$win/clang-msvc.cmake" \
    -DCMAKE_PREFIX_PATH="$qt" -DCMAKE_FIND_PACKAGE_PREFER_CONFIG=ON \
    -DQT_HOST_PATH="$workspace/.build-deps/Qt/6.10.1/gcc_64" -DQT_FORCE_FIND_TOOLS=ON \
    -DVEXEL_WINDOWS_DEPS_DIR="$win/deps/cmake" -DOpenSSL_DIR="$win/deps/cmake" \
    -DCLIENT_APPLICATION_NAME=Vexel -DCLIENT_SERVICE_NAME=Vexel-service \
    -DCLIENT_ORGANIZATION_NAME=Vexel -DCLIENT_APP_INSTANCE_NAME=VexelInstance \
    -DCLIENT_KEYCHAIN_NAME=Vexel -DCLIENT_ENABLE_APP_UPDATES=0 -DAMNEZIAVPN_VERSION=0.2.1.0
cmake --build "$build" --parallel "${VEXEL_BUILD_JOBS:-5}" --target AmneziaVPN AmneziaVPN-service

stage=$(mktemp -d "$win/installer-stage.XXXXXX")
dist="$workspace/dist"
mkdir -p "$dist"
package=$(mktemp -d "$dist/.windows.XXXXXX")
trap 'rm -rf "$stage" "$package"' EXIT
cp "$win/upstream/"{agw.dll,amnezia_xray.dll,libcrypto-3-x64.dll,libssl-3-x64.dll,openvpn.exe,tun2socks.exe,wintun.dll,geoip.dat,geosite.dat,qt.conf} "$stage/"
cp "$win/upstream/"{mullvad-split-tunnel.cat,mullvad-split-tunnel.inf,mullvad-split-tunnel.sys,msvcp140*.dll,vcruntime140*.dll,concrt140.dll,d3dcompiler_47.dll,opengl32sw.dll} "$stage/"
cp -a "$win/upstream/tap" "$stage/"
cp "$build/client/AmneziaVPN.exe" "$stage/Vexel.exe"
cp "$build/service/server/AmneziaVPN-service.exe" "$stage/Vexel-service.exe"
cp "$win/deps/bin/tunnel.dll" "$stage/tunnel.dll"
cp "$workspace/.build-deps/vexelwg/bin/vexelwg-linux-amd64" "$stage/"
cp "$src/packaging/README.html" "$src/packaging/NOTICE" "$src/LICENSE" "$src/THIRD_PARTY_LICENSES.md" "$stage/"
cp "$workspace/.build-deps/vexelwg/bin/LICENSE" "$stage/VexelWG-LICENSE"
python3 "$src/packaging/deploy-windows-qt.py" "$qt" "$stage"
name=VexelVPN_0.2.1_windows_x64.exe
export NSISDIR="$nsis/share/nsis"
"$nsis/bin/makensis" -V3 "-DStage=$stage" "-DOutput=$package/$name" "$src/packaging/windows.nsi"
7z t -bb0 "$package/$name"
mv "$package/$name" "$dist/$name"
file "$dist/$name"
