# Fix: `CONFIGURATION_NOT_FOUND` (sign up / sign in)

This error means Firebase Authentication’s backend API is **not enabled** for your Google Cloud project, even if Email/Password looks turned on in Firebase.

## Fix (do this first)

1. Open **Google Cloud Console** for the **same** project as Firebase (**LoginSignup** / `loginsignup-b1e5a`):

   **[Enable Identity Toolkit API](https://console.cloud.google.com/apis/library/identitytoolkit.googleapis.com?project=loginsignup-b1e5a)**

2. Click **Enable** and wait until it finishes.

3. Optionally also enable (usually auto-enabled with Firebase, but safe to check):

   - [Firebase Management API](https://console.cloud.google.com/apis/library/firebase.googleapis.com?project=loginsignup-b1e5a)

4. In **Firebase Console** → **Authentication** → **Sign-in method**, confirm **Email/Password** is **Enabled**.

5. Stop the app fully, then run again:

   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

## Add SHA certificate (recommended for Android)

Your Firebase app **Vaultify** had **no SHA fingerprints** in the console. Add at least the **debug** SHA-1 so Google Play services can tie the app to your Firebase project reliably.

1. In a terminal (project folder):

   ```bash
   cd android
   ./gradlew signingReport
   ```

   On Windows PowerShell:

   ```powershell
   cd android; .\gradlew signingReport
   ```

2. Under **Variant: debug**, copy the **SHA1** (and optionally **SHA-256**).

3. Firebase Console → **Project settings** → **Your apps** → **Vaultify** → **Add fingerprint** → paste **SHA-1** → Save.

4. Rebuild the app.

## Still failing?

- Confirm you’re on the correct Firebase project (**LoginSignup**, ID `loginsignup-b1e5a`).
- Confirm `android/app/google-services.json` matches the downloaded file from that same app (**Vaultify** / `com.example.vaultify`).
- Try from another network (some school/work networks block Google APIs).
