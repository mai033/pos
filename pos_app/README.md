# The Kinetic Atelier POS (Flutter)

Functional POS app built with Flutter, including interactive flows for:

- Dashboard metrics
- Table management
- Order entry and cart
- Billing + payment processing
- Staff clock-in / clock-out
- Settings toggles

## Project Structure

- `lib/main.dart` - main functional app shell and POS state
- `assets/screens/` - reference HTML screens used for design parity
- `android/` - Android project files

## Run The App

From `pos_app/`:

```bash
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"

../.tooling/flutter/bin/flutter pub get
../.tooling/flutter/bin/flutter run -d emulator-5554
```

If no emulator is running:

```bash
export ANDROID_SDK_ROOT="/opt/homebrew/share/android-commandlinetools"
"$ANDROID_SDK_ROOT/emulator/emulator" -avd posPixel
```

## Validation

```bash
../.tooling/flutter/bin/flutter analyze
../.tooling/flutter/bin/flutter test
../.tooling/flutter/bin/flutter build apk --debug
```

Debug APK output:

- `build/app/outputs/flutter-apk/app-debug.apk`
