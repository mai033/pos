# Repo Overview

This repository contains a Flutter-based Android POS app for **The Kinetic Atelier**.

## Main App

- App source: `pos_app/lib/main.dart`
- Android project: `pos_app/android/`
- Design reference screens: `screens/` and `pos_app/assets/screens/`

## What Works

- Dashboard summary metrics
- Table status management
- Interactive order/cart flow
- Billing totals (subtotal, tax, total)
- Payment processing action
- Staff clock in/out toggles
- Settings toggles

## How To Run

From `pos_app/`:

```bash
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
../.tooling/flutter/bin/flutter pub get
../.tooling/flutter/bin/flutter run -d emulator-5554
```

## Build APK

```bash
../.tooling/flutter/bin/flutter build apk --debug
```

Output:

- `pos_app/build/app/outputs/flutter-apk/app-debug.apk`
