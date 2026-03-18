## Environment Details

This project requires the following environment to compile effectively:
- **Flutter SDK**: `3.29.3`
- **Dart SDK**: `^3.7.2`

## Setup Instructions

### 1. Retrieve Packages
Pull down all dependencies by executing:
```bash
flutter pub get
```

### 2. Configure Firebase (Mandatory)
This application necessitates Firebase to fulfill the dashboard's `user_activity_logs` Firestore requests. 

**For Android Configurations:**
1. Drop your valid `google-services.json` securely into the `android/app/` directory.
2. Remember to visit your [Firebase Console](https://console.firebase.google.com/) and natively **Create a Firestore Database** (Start in Test mode for immediate local testing privileges).

### 3. Run the App
Launch your preferred Android/iOS emulator or secure a physical device:
```bash
flutter clean
flutter run
```

## Running Unit Tests
Mocktail sits securely alongside flutter_test ensuring that API services and third-party dependencies are efficiently mocked out during behavior evaluations.

```bash
flutter test
```
