# Firebase setup (Vaultify)

**Step-by-step manual guide (your LoginSignup project):** see [`docs/MANUAL_FIREBASE_SETUP.md`](docs/MANUAL_FIREBASE_SETUP.md).

---

## Authentication

1. Open [Firebase Console](https://console.firebase.google.com/) → your project (`loginsignup-b1e5a`).
2. Go to **Build → Authentication → Sign-in method**.
3. Enable **Email/Password** (and optionally **Email link** if you need it later).

## Android

`android/app/google-services.json` is already linked. `lib/firebase_options.dart` uses the same project for Android.

## Other platforms

Run FlutterFire CLI to generate full options for iOS, Web, Windows, etc.:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This overwrites `lib/firebase_options.dart` with valid app IDs per platform.

## Email/password rules in the app

Login and sign up use the **same** rules:

- **Email:** valid format.
- **Password:** 8–64 characters, at least one uppercase letter, one lowercase letter, one digit, and one symbol (`!@#$%^&*()_+-=[]{};:"|\,.<>/?`).

## Phone (sign up)

10–15 digits (optional `+` and country code). Spaces/dashes are ignored.

## Troubleshooting

- **`operation-not-enabled`:** Enable Email/Password in Firebase Authentication.
- **iOS build errors:** Run `flutterfire configure` after adding an iOS app in the Firebase project.
- **Web:** Add a Web app in Firebase and run `flutterfire configure`.
