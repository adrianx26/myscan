# NetScan

A cross-platform network scanner application built with Flutter.

## Features
- **Network Discovery**: Scans the local subnet for connected devices using ICMP ping and ARP-like behavior.
- **Port Scanning**: Checks for common open ports on discovered devices.
- **Device Details**: Displays IP, Hostname, MAC address (where available), and Vendor.
- **Export**: Export scan results to CSV, JSON, TXT, PDF, HTML, and Excel.
- **History**: Save and load previous scan results.
- **Cross-Platform**: Runs on Windows, Linux, macOS, and Android.

## Prerequisites
- **Flutter SDK**: [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Platform Requirements**:
    - **Windows**: Visual Studio 2022 (with C++ desktop development workload)
    - **Linux**: Clang, CMake, Ninja, GTK development headers (`libgtk-3-dev`)
    - **macOS**: Xcode
    - **Android**: Android Studio / Android SDK

## How to Run

### Windows
1.  Enable Developer Mode in Windows Settings.
2.  Run the following command in your terminal:
    ```bash
    flutter run -d windows
    ```

### Linux
1.  Ensure you have the necessary build tools:
    ```bash
    sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev
    ```
2.  Run the app:
    ```bash
    flutter run -d linux
    ```

### macOS
1.  Ensure you have Xcode installed.
2.  Run the app:
    ```bash
    flutter run -d macos
    ```
    *Note: Network scanning requires `com.apple.security.network.client` entitlement, which has been configured.*

### Android
1.  Connect your Android device or start an emulator.
2.  Run the app:
    ```bash
    flutter run -d android
    ```
    *Note: The app will request Location permissions to access Wi-Fi SSID/BSSID and discovery.*

## Building for Release

To build a standalone executable/APK:

- **Windows**: `flutter build windows`
- **Linux**: `flutter build linux`
- **macOS**: `flutter build macos`
- **Android**: `flutter build apk`
