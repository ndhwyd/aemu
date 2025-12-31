# Android Emulator Wrapper (macOS)

Single-file wrapper to install SDK components, create an AVD, and start the emulator without Android Studio.

## About

Minimal Android emulator launcher for macOS that installs Android SDK command-line tools, downloads system images, creates AVDs, and starts the emulator from the terminal. Built for quick, repeatable emulator setup with AVD Manager and SDK Manager on Apple Silicon or Intel Macs.

## Commands

```
./emu.sh install   # install SDK + system image + create AVD
./emu.sh update    # update installed SDK components
./emu.sh start     # start the emulator (root shell, writable system)
./emu.sh reset     # wipe emulator data/cache for a clean boot
```

## Dependencies (Homebrew)

```
brew install --cask android-commandlinetools
brew install --cask android-platform-tools
```

## Configuration

Edit the first lines of `emu.sh`:

```
AVD_NAME="pixel9-arm64-api36"
DEVICE_ID="pixel_9"
SYSIMG="system-images;android-36;google_apis;arm64-v8a"
```

Notes:
- SDK location is `sdk/` next to `emu.sh`
- AVD (and emulator data) live in `android/` next to `emu.sh`
- `start` launches with a console shell, `-writable-system`, and `-selinux permissive`


List available device profiles:

```
avdmanager list device
```

Pick one value from that list.

Example (Android 14 with Google Play):

```
SYSIMG="system-images;android-34;google_apis_playstore;arm64-v8a"
```

List available images:

```
sdkmanager --list | grep system-images
```

Format: `system-images;android-XX;TAG;arm64-v8a`
