# WholesalePriceFinder

WholesalePriceFinder is a production-ready Flutter 3.x application that allows users to search for products and instantly compare nearby wholesaler prices. It supports distance calculations, Google Maps visualization, real-time sorting and filtering, offline caching, and administrative CRUD operations (adding/editing/deleting wholesalers and their product prices) behind Firebase Authentication.

The app supports complete localization in **English** and **Gujarati (ગુજરાતી)**.

## Project Structure

- `lib/models/`: Declares `Wholesaler`, `Product`, and `Price` schemas.
- `lib/services/`: Services for Firestore actions and geocoding.
- `lib/providers/`: Provider states for authentication, searching, filtering, and CRUD.
- `lib/screens/`: App screens for Home, Map view, Admin Login, and Add/Edit forms.
- `lib/widgets/`: Reusable components (e.g. WholesalerCard, PriceSortFilterBar).
- `lib/l10n/`: Localization files (`.arb` bundles).
- `test/`: Unit and widget tests.

## Prerequisites

1. **Flutter SDK**: Ensure Flutter 3.x (Dart 3) is installed.
2. **IDE**: Android Studio, IntelliJ IDEA, or Visual Studio Code with Flutter plugins.
3. **Firebase Project**: Setup a Firebase project with Cloud Firestore and Email/Password Authentication enabled.

## Setup Steps

### 1. Generate Platform Files (If Missing)
Since this project was scaffolded with code files first, run the following command in the project root to generate the native Android & iOS configuration runners:
```bash
flutter create --org com.example --project-name wholesale_price_finder .
```
This generates standard Android & iOS folders while preserving all files created during scaffolding.

### 2. Configure Firebase Configurations
- Register your Android app (package name: `com.example.wholesale_price_finder`) and iOS app (bundle ID: `com.example.wholesalePriceFinder` or matching configuration).
- Download `google-services.json` and place it in `android/app/`.
- Download `GoogleService-Info.plist` and place it in `ios/Runner/`.
- Run the FlutterFire CLI command to update your firebase configuration:
  ```bash
  flutterfire configure
  ```
  *(Or replace the placeholders inside `lib/firebase_options.dart` with your actual project keys.)*

### 3. Add Google Maps API Keys
You need Google Maps keys for map styling and renders:
- **Android**: Replace `YOUR_ANDROID_GOOGLE_MAPS_API_KEY` in `android/app/src/main/AndroidManifest.xml`.
- **iOS**: Replace `YOUR_IOS_GOOGLE_MAPS_API_KEY` in `ios/Runner/Info.plist`.

### 4. Setup Firestore Schema & Admins
- Create collections: `/wholesalers`, `/products`, `/prices`, and `/admins`.
- Create a user account in the Firebase Authentication console (Email/Password).
- Create a document in the `/admins` collection using the user's `uid` as the document ID:
  ```
  /admins/{user_uid}
  ```
  *(This grants editing/deletion authorization to this user inside the app.)*

### 5. Fetch Dependencies
Install package dependencies:
```bash
flutter pub get
```

## Running the App

Run on your connected Android/iOS device or emulator:
```bash
flutter run
```

## Running Tests

Verify code correct and pass unit/widget test suites:
```bash
flutter test
```

## License
MIT License.
