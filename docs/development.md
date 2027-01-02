# Development

How to build MereScan from source and run its checks.

## Prerequisites

- Flutter 3.41.2 (stable)
- CocoaPods, Xcode 26 for macOS release builds and Xcode 27 for iOS builds
- JDK 17 and the Android SDK for Android builds

## Checks

Run the checks (format, analysis, tests):

```sh
make verify
```

## Build

Build for macOS or iOS:

```sh
flutter build macos --release
flutter build ios --release --no-codesign
```

Build the Android App Bundle without signing (compile check):

```sh
flutter build appbundle --release -Pmerescan.ciUnsigned=true
```

A release build of the Android App Bundle without signing inputs fails, unless you pass
`-Pmerescan.ciUnsigned=true`.

## Releases

Signed builds and store uploads need signing inputs that are not in the repository. The
maintainer procedure is in [.agents/specs/release.md](../.agents/specs/release.md).
