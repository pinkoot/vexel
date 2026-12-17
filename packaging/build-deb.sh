#!/bin/sh
set -eu
umask 022
src=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
stage=$(mktemp -d)
chmod 755 "$stage"
mkdir -p "$src/../dist"
output=$(mktemp -d "$src/../dist/.vexel-package.XXXXXX")
trap 'rm -rf "$stage" "$output"' EXIT HUP INT TERM
engine_dir="${VEXEL_WG_BIN_DIR:-$src/../.build-deps/vexelwg/bin}"
[ -x "$engine_dir/vexelwg-linux-amd64" ] && [ -f "$engine_dir/LICENSE" ] || "$src/vexelwg/build.sh" "$engine_dir"
DESTDIR="$stage" cmake --install "$src/build-vexel" --prefix /opt/vexel --component AmneziaVPN
mkdir -p "$stage/DEBIAN" "$stage/usr/share/applications" "$stage/usr/share/pixmaps" "$stage/usr/lib/systemd/system" "$stage/usr/share/doc/vexel-vpn" "$stage/usr/bin"
rm -f "$stage/opt/vexel/AmneziaVPN.service" "$stage/opt/vexel/AmneziaVPN.png" "$stage/opt/vexel/post_install.sh" "$stage/opt/vexel/post_uninstall.sh" "$stage/opt/vexel/AmneziaVPN.desktop"
install -m 755 "$engine_dir/vexelwg-linux-amd64" "$stage/opt/vexel/bin/"
cp "$engine_dir/LICENSE" "$stage/usr/share/doc/vexel-vpn/vexelwg-LICENSE"
mv "$stage/opt/vexel/bin/AmneziaVPN" "$stage/opt/vexel/bin/Vexel"
mv "$stage/opt/vexel/bin/AmneziaVPN-service" "$stage/opt/vexel/bin/Vexel-service"
ln -s /opt/vexel/bin/Vexel "$stage/usr/bin/vexel"
cp "$src/packaging/README.html" "$stage/usr/share/doc/vexel-vpn/README.html"
cp "$src/packaging/NOTICE" "$stage/usr/share/doc/vexel-vpn/NOTICE"
cmp "$src/client/images/vexel.svg" "$src/packaging/vexel.svg"
cp "$src/LICENSE" "$stage/usr/share/doc/vexel-vpn/copyright"
cp "$src/THIRD_PARTY_LICENSES.md" "$stage/usr/share/doc/vexel-vpn/THIRD_PARTY_LICENSES.md"
cp "$src/packaging/vexel.svg" "$stage/usr/share/pixmaps/vexel.svg"
cat > "$stage/usr/share/applications/Vexel.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Vexel
Comment=Personal VPN client
Exec=/usr/bin/vexel
Icon=vexel
Categories=Network;Qt;Security;
Terminal=false
StartupWMClass=Vexel
DESKTOP
cat > "$stage/usr/lib/systemd/system/vexel-vpn.service" <<'UNIT'
[Unit]
Description=Vexel VPN service
After=network.target
[Service]
Type=simple
Group=sudo
RuntimeDirectory=vexel-vpn
RuntimeDirectoryMode=0750
Restart=on-failure
RestartSec=2
ExecStart=/opt/vexel/bin/Vexel-service
[Install]
WantedBy=multi-user.target
UNIT
cat > "$stage/DEBIAN/control" <<'CONTROL'
Package: vexel-vpn
Version: 0.2.1
Architecture: amd64
Maintainer: Vexel Project <vexel@localhost>
Depends: libc6 (>= 2.41), libstdc++6, libx11-6, libx11-xcb1, libxcb1, libxcb-cursor0, libxcb-keysyms1, libxcb-icccm4, libxcb-image0, libxcb-render-util0, libxcb-xkb1, libxkbcommon0, libxkbcommon-x11-0, libdbus-1-3, libgl1, libegl1, libfontconfig1, libfreetype6, libsecret-1-0, libglib2.0-0t64, zlib1g, ca-certificates, iproute2, iptables, procps, systemd, sudo
Section: net
Priority: optional
Description: Vexel VPN client
 Personal VPN client and self-hosted server management.
CONTROL
cat > "$stage/DEBIAN/postinst" <<'SCRIPT'
#!/bin/sh
set -e
if [ "$1" = configure ] && [ -d /run/systemd/system ]; then
 systemctl daemon-reload
 systemctl enable vexel-vpn.service
 systemctl restart vexel-vpn.service
fi
SCRIPT
cat > "$stage/DEBIAN/prerm" <<'SCRIPT'
#!/bin/sh
set -e
if [ "$1" = remove ] && [ -d /run/systemd/system ]; then
 systemctl disable --now vexel-vpn.service || true
fi
SCRIPT
cat > "$stage/DEBIAN/postrm" <<'SCRIPT'
#!/bin/sh
set -e
if [ -d /run/systemd/system ]; then systemctl daemon-reload; fi
SCRIPT
chmod 755 "$stage/DEBIAN/postinst" "$stage/DEBIAN/prerm" "$stage/DEBIAN/postrm"
name=vexel-vpn_0.2.1_amd64.deb
dpkg-deb --root-owner-group --build "$stage" "$output/$name"
mv "$output/$name" "$src/../dist/$name"
