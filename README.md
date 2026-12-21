# Chatbox

Chatbox is a responsive Flutter chat application that runs on Android, iOS, web, and macOS. It includes a conversation inbox, search, unread states, online presence, responsive layouts, message sending, file attachment styling, and profile details.

## Requirements

- Flutter SDK 3.32 or newer
- Dart 3.8 or newer
- Android Studio and Android SDK for Android development
- Xcode and CocoaPods for iOS development on macOS
- Google Chrome for web development

Check the local setup with:

```bash
flutter doctor
```

## Run the application

Install dependencies:

```bash
flutter pub get
```

Run on a selected device:

```bash
flutter devices
flutter run -d <device-id>
```

Examples:

```bash
flutter run -d chrome
flutter run -d emulator-5554
```

In VS Code, open **Run and Debug** and choose one of the configurations in `.vscode/launch.json`:

- **Chatbox · Web** launches Chrome.
- **Chatbox · Android** uses the Android device currently selected in VS Code.
- **Chatbox · iOS** launches the available iOS simulator or device.

## Architecture

The project follows MVVM with a clean layer separation:

```text
lib/
├── app/                    # MaterialApp setup and app composition
├── core/                   # Shared theme and design tokens
├── data/
│   ├── models/             # Conversation and message models
│   └── repositories/       # Data access boundary and local data source
├── presentation/
│   └── viewmodels/         # UI state and user actions
├── ui/
│   ├── screens/            # Screen-level layout and composition
│   └── widgets/            # Reusable visual components
└── main.dart               # Application entry point
```

The current `LocalChatRepository` provides sample conversations. It can later be replaced with a REST, Firebase, WebSocket, or other remote repository without moving chat state into the UI.

## Testing and checks

Run static analysis and all tests:

```bash
flutter analyze
flutter test
```

Build the web application:

```bash
flutter build web
```

Build an Android APK:

```bash
flutter build apk
```

## Platform setup

For Android, enable USB debugging on a physical device or start an Android emulator. If Flutter reports unaccepted licenses, run:

```bash
flutter doctor --android-licenses
```

For iOS, install the full Xcode application, select the active developer directory, and install CocoaPods before running on an iOS simulator or device.
