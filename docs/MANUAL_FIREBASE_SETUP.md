# Manual Firebase setup — LoginSignup (`loginsignup-b1e5a`)

Your Flutter app is **already linked** to the Firebase project shown in your console (**LoginSignup**, ID `loginsignup-b1e5a`) and the Android app **Vaultify**. Use this checklist to finish configuration in the console and keep files in sync if you change anything.

---

## 1. Confirm the project in Firebase

1. Open [Firebase Console](https://console.firebase.google.com/) and select **LoginSignup** (project ID: `loginsignup-b1e5a`).
2. In the top left, click the **gear → Project settings**.
3. Under **Your apps**, you should see **Vaultify** (Android). The **Android package name** must match your app:
   - **`com.example.vaultify`** (same as `applicationId` in `android/app/build.gradle.kts`).

If the package name in Firebase does not match, either:
- Add a new Android app with the correct package name, **or**
- Change your Flutter `applicationId` to match Firebase (then update `namespace` too).

---

## 2. Download `google-services.json` (Android)

1. Firebase Console → **Project settings** → **Your apps** → select the **Android** app (Vaultify).
2. Click **Download google-services.json**.
3. Replace the file in your project:
   - **`android/app/google-services.json`**
4. If Firebase changed values (new app ID, API key), update **`lib/firebase_options.dart`** so the **Android** block matches the new file (see section 5).

---

## 3. Enable Authentication (required for login / sign up)

1. In the left sidebar: **Build → Authentication**.
2. Open the **Sign-in method** tab.
3. Enable **Email/Password** (first provider, “Email/Password”).
4. Save.

Without this, sign-in and sign-up will fail with errors like `operation-not-allowed`.

---

## 4. Flutter code (already done in this repo)

- **`lib/main.dart`** calls `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
- **`lib/firebase_options.dart`** holds the Dart config (must match your Firebase apps).
- **`android/app/build.gradle.kts`** applies the Google Services plugin (`com.google.gms.google-services`).
- Root **`android/build.gradle.kts`** includes the Google Services classpath.

After changing Firebase apps or keys, run:

```bash
flutter clean
flutter pub get
flutter run
```

---

## 5. Updating `firebase_options.dart` manually

If you replace `google-services.json`, copy these fields into the **`android`** `FirebaseOptions` in `lib/firebase_options.dart`:

| Field in Dart        | Source in `google-services.json`                          |
|----------------------|------------------------------------------------------------|
| `apiKey`             | `client[0].api_key[0].current_key`                         |
| `appId`              | `client[0].client_info.mobilesdk_app_id`                  |
| `messagingSenderId`  | `project_info.project_number`                             |
| `projectId`          | `project_info.project_id`                                 |
| `storageBucket`      | `project_info.storage_bucket`                             |

**Optional — easier than hand-editing:** install [FlutterFire CLI](https://firebase.flutter.dev/) and run from your project folder:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Select project **LoginSignup** and your platforms; this regenerates `lib/firebase_options.dart` for Android, iOS, Web, etc.

---

## 6. Add more platforms (optional)

On **Project overview**, use **+ Add app**:

| Platform | What to add in the Flutter project |
|----------|--------------------------------------|
| **iOS**  | Add iOS app in Firebase → download `GoogleService-Info.plist` → `ios/Runner/`. Then run `flutterfire configure` or copy iOS values into `firebase_options.dart`. |
| **Web**  | Add Web app → copy config into `firebase_options.dart` `web` section (needs `authDomain`). |
| **Windows** | Register a Windows app in Firebase or use `flutterfire configure`. |

---

## 7. Spark (free) plan

Your **Spark** plan is enough for **Authentication** and moderate **Firestore** usage. If you later enable features that require billing, Firebase will prompt you in the console.

---

## Quick verification

- [ ] Project **LoginSignup** (`loginsignup-b1e5a`) selected  
- [ ] Android app package = `com.example.vaultify`  
- [ ] `google-services.json` in `android/app/`  
- [ ] **Email/Password** enabled under Authentication  
- [ ] App runs with `flutter run` and login/sign up works  

If something fails, check the **Debug console** in Android Studio / `flutter run` logs for `FirebaseAuthException` codes and see `FIREBASE_SETUP.md` in the project root.

---

## 8. Error: `CONFIGURATION_NOT_FOUND` on sign up / login

This almost always means the **Identity Toolkit API** is not enabled for the Google Cloud project. **Fix:** open **[Identity Toolkit API](https://console.cloud.google.com/apis/library/identitytoolkit.googleapis.com?project=loginsignup-b1e5a)** → **Enable**.

Also add your Android **debug SHA-1** under Project settings → Vaultify → **SHA certificate fingerprints** (see **`docs/TROUBLESHOOTING_AUTH.md`**).
