#!/usr/bin/env bash
set -euo pipefail

source_dir=$(cd -- "$(dirname -- "$0")/.." && pwd)
workspace=$(dirname -- "$source_dir")
android="$workspace/.build-deps/android"
build="$android/client-build"
qt="$android/Qt/6.10.3"
server_engine="$workspace/.build-deps/vexelwg/bin/vexelwg-linux-amd64"
tunnel_library="$android/tunnel/libwg-go.so"
version=0.2.1

export ANDROID_HOME="${ANDROID_HOME:-$android/sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_NDK_ROOT="$ANDROID_HOME/ndk/27.2.12479018"
export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}"
export GRADLE_USER_HOME="${GRADLE_USER_HOME:-$android/gradle-cache}"

keystore="$android/signing/vexel.p12"
password_file="$android/signing/store-pass"
if [[ ! -r "$keystore" || ! -r "$password_file" ]]; then
    printf 'Missing Vexel Android signing key or password file.\n' >&2
    exit 1
fi
export QT_ANDROID_KEYSTORE_PATH="$keystore"
export QT_ANDROID_KEYSTORE_ALIAS=vexel
export QT_ANDROID_KEYSTORE_STORE_PASS="$(< "$password_file")"

if [[ ! -f "$tunnel_library" ]]; then
    "$source_dir/vexelwg/build-android-tunnel.sh" "$ANDROID_NDK_ROOT" "$android/tunnel"
fi
if [[ ! -f "$server_engine" ]]; then
    "$source_dir/vexelwg/build.sh" "$(dirname -- "$server_engine")"
fi

cmake -S "$source_dir" -B "$build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DAMNEZIAVPN_VERSION="$version" \
    -DANDROID_ABI=arm64-v8a -DAPP_ANDROID_MIN_SDK=30 -DANDROID_PLATFORM=android-30 \
    -DANDROID_SDK_ROOT="$ANDROID_SDK_ROOT" -DANDROID_NDK_ROOT="$ANDROID_NDK_ROOT" \
    -DQT_HOST_PATH="$qt/gcc_64" \
    -DCMAKE_TOOLCHAIN_FILE="$qt/android_arm64_v8a/lib/cmake/Qt6/qt.toolchain.cmake" \
    -DCLIENT_APPLICATION_NAME=Vexel -DCLIENT_ORGANIZATION_NAME=Vexel \
    -DCLIENT_KEYCHAIN_NAME=Vexel -DCLIENT_ENABLE_APP_UPDATES=0 \
    -DVEXEL_ANDROID_TUNNEL_LIBRARY="$tunnel_library" \
    -DVEXEL_ANDROID_SERVER_ENGINE="$server_engine"

cmake --build "$build" --target AmneziaVPN_make_apk --parallel "${VEXEL_BUILD_JOBS:-5}"

tools="$ANDROID_HOME/build-tools/36.0.0"
unsigned="$build/client/android-build/AmneziaVPN.apk"
dist="$workspace/dist"
mkdir -p "$dist"
stage=$(mktemp -d "$dist/.android.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
apk="$stage/VexelVPN_${version}_android_arm64.apk"
if [[ ! -s "$unsigned" ]]; then
    printf 'Android deployment did not produce %s\n' "$unsigned" >&2
    exit 1
fi
cp -- "$unsigned" "$apk"
"$tools/apksigner" verify --print-certs "$apk"
"$tools/aapt2" dump badging "$apk" | sed -n '/^package:/p; /^application-label:/p; /^sdkVersion:/p; /^native-code:/p'
mv -- "$apk" "$dist/"
