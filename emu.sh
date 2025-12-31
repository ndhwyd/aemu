#!/usr/bin/env zsh
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

export ANDROID_HOME="$SCRIPT_DIR/sdk"
export ANDROID_USER_HOME="$SCRIPT_DIR/android"
export ANDROID_EMULATOR_HOME="$ANDROID_USER_HOME"
export ANDROID_AVD_HOME="$ANDROID_USER_HOME/avd"

EMU="$ANDROID_HOME/emulator/emulator"

AVD_NAME="pixel9-arm64-api36"
DEVICE_ID="pixel_9"
SYSIMG="system-images;android-36;google_apis;arm64-v8a"

usage() {
  print -u2 "Usage: $0 {install|update|start|reset}"
  exit 1
}

(( $# < 1 )) && usage

case "$1" in
  install)
    mkdir -p "$ANDROID_HOME" "$ANDROID_USER_HOME" "$ANDROID_AVD_HOME"

    yes | sdkmanager --sdk_root="$ANDROID_HOME" emulator platform-tools "$SYSIMG" || true

    avdmanager delete avd -n "$AVD_NAME" >/dev/null 2>&1 || true

    avdmanager create avd \
      -n "$AVD_NAME" \
      -k "$SYSIMG" \
      -d "$DEVICE_ID"

    CONFIG="$ANDROID_AVD_HOME/${AVD_NAME}.avd/config.ini"
    if grep -q '^hw.keyboard=' "$CONFIG"; then
      sed -i '' 's/^hw.keyboard=.*/hw.keyboard=yes/' "$CONFIG"
    else
      echo 'hw.keyboard=yes' >> "$CONFIG"
    fi
    ;;

  update)
    yes | sdkmanager --sdk_root="$ANDROID_HOME" --update || true
    ;;

  start)
    "$EMU" \
      -avd "$AVD_NAME" \
      -gpu host \
      -accel on \
      -no-boot-anim \
      -no-metrics \
      -netfast \
      -shell \
      -writable-system \
      -selinux permissive

    adb kill-server >/dev/null 2>&1 || true
    ;;

  reset)
    AVD_DIR="$ANDROID_AVD_HOME/${AVD_NAME}.avd"
    rm -f \
      "$AVD_DIR/userdata-qemu.img.qcow2" \
      "$AVD_DIR/cache.img.qcow2" \
      "$AVD_DIR/encryptionkey.img.qcow2" || true
    ;;

  *)
    usage
    ;;
esac