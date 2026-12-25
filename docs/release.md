# Releasing Daytwine

What only the owner can do, in the order that works. Everything else is ready in the code.

## 1. Facts about you

Open `lib/app/app_facts.dart` and fill in the empty words: support email, website, legal name, address,
country, the date you approved the legal pages, and how long reports are kept. The app and the
website read them from there. While one is missing, the website refuses to go online.

Have `docs/legal/` checked by a lawyer in your country first, and the Urdu and the prayer wording by
someone who knows both.

## 2. Your signing key

The key proves that an update comes from you. **If you lose it, nobody can update the app any more.**
Keep it and its password in two safe places. Neither ever goes into the repository.

Run this once in the folder `android`. It asks for a password and your name:

```powershell
keytool -genkeypair -v -keystore daytwine.jks -alias daytwine -keyalg RSA -keysize 4096 -validity 10000
```

Then write the file `android/key.properties`:

```
storeFile=daytwine.jks
storePassword=the password
keyAlias=daytwine
keyPassword=the password
```

Without this file a release build has the debug key. It works on a phone for trying out, but Google Play
refuses it, and phones that have it must uninstall before they can take the real one.

Print the fingerprint of the key:

```powershell
keytool -list -v -keystore daytwine.jks -alias daytwine
```

Put the line after `SHA256:` into `firebase/app_keys.json`, like `["AB:CD:..."]`. Then invite links open the
app by themselves. In Play Console choose to use your own key for app signing, otherwise family phones
must uninstall the APK to move to the Play version.

## 3. Firebase console, project `daytwine-app`

| What | Where |
| --- | --- |
| Google sign-in | Authentication, Sign-in method, Google, Enable, choose your support email. Add the SHA-1 and SHA-256 of your key under Project settings, Android app. Copy the web client ID into `googleClientId` in `app_facts.dart` |
| App Check | App Check, Apps, Android app, Play Integrity, with the SHA-256 of your key. While you share APKs outside Play, turn off "require Play-installed app". Register the web app with reCAPTCHA Enterprise too before you enforce, because the web page for deleting an account uses the same database |
| Watch, then enforce | Build with `--dart-define=APP_CHECK=true`. When nearly all requests show as verified for two weeks, press Enforce for Firestore and Authentication |
| Who may look | Only your own account, with two-step sign-in |

## 4. Website

```powershell
cd firebase; firebase deploy --only hosting --project daytwine-app
```

It puts these pages online: home, `/i/CODE` for invites, `/delete`, `/privacy`, `/terms`, `/health`.
Try `/delete` with a throw-away account afterwards.

## 5. Build

Raise `version` in `pubspec.yaml` and `appVersion` in `app_facts.dart` together.

For family phones:

```powershell
flutter build apk --release --split-per-abi --target-platform android-arm64,android-arm
```

For Google Play:

```powershell
flutter build appbundle --release --target-platform android-arm64,android-arm
```

## 6. Google Play

- Store texts: `docs/store/listing.md`. Data safety and declarations: `docs/store/play-forms.md`.
- Closed test: at least 12 people, active for 14 days in a row, before you can ask for production.
- Privacy policy: `https://daytwine-app.web.app/privacy`. Account deletion: `https://daytwine-app.web.app/delete`.

## 7. Every week after that

Android vitals in Play Console (crashes, freezes), Firestore reads, writes and storage in the Firebase
console, and new documents in `reports`. Act when a free limit reaches 60%.

## Before each release

- [ ] `dart format .`, `flutter analyze`, `flutter test`
- [ ] In `firebase/`: `npm test`, `npm run sync`, `npm run site`
- [ ] On a real phone, with the release build and not a debug one: airplane mode, Urdu, dark, 200% text, a reminder with the app closed, an update from the last release that keeps its data
- [ ] `aapt2 dump permissions` shows only the permissions in `docs/blueprint.md`
