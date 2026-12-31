# bipmunk

Scan as you shop, pay on your phone and show a pass at the door.

This repository holds the phone app, made with Flutter. The [`website`](website) folder holds the
landing page and the store admin. Both use the
[SwiftScan API](https://github.com/aman0-007/swiftscan_api).

## The app

Shoppers scan barcodes, pay, show their exit pass and look back at receipts. Staff and
admins check exit passes at the door and cannot shop. Payments go through the API's test provider for now, so no real money moves.

The app runs on Android 8 or newer.

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer and the API running.

```sh
flutter pub get
flutter run
```

A debug build looks for the API at `http://10.0.2.2:5110`, which is your computer as seen from the
Android emulator. For anything else, pass these settings:

| Setting | Meaning |
| --- | --- |
| `API_URL` | Address of the API, for example `https://api.example.com`. Release builds need it, with https. |
| `TAX_RATE` | The same as `Pricing:TaxRate` in the API, for example `0.08`. Zero if left out. |

```sh
flutter run --dart-define=API_URL=http://192.168.1.20:5110
```

Check your changes with `flutter analyze` and `flutter test`.

### Passes by sound

A shopper can also send the exit pass by sound, with [noctule](https://pub.dev/packages/noctule). The
door's phone hears it, and the API decides whether the order may leave, so a pass works once whether it
is scanned or heard. It needs the microphone, and phones held within about 20 cm. The QR code always
stays available, and iPhones only show that.

Before you publish the app, try it with your own phones at the real door, and mention the microphone in
your privacy policy.

### Where things are

| Folder | What it holds |
| --- | --- |
| `lib/data` | The API, the session, the bag and paying |
| `lib/pages` | One file for each part of the app |
| `lib/ui` | Colours, type, the logo and shared pieces |

## Releasing for Android

The download button on the website offers the APK of the latest GitHub release.

1. Make a signing key once, and keep it safe. Updates only install over an app signed with the same
   key.

   ```sh
   keytool -genkeypair -v -keystore release.jks -alias bipmunk -keyalg RSA -keysize 2048 -validity 10000
   ```

2. In the repository settings, under Secrets and variables, Actions, add:
   - the variable `API_URL`, and `TAX_RATE` if you use it
   - the secrets `ANDROID_KEYSTORE` (from `base64 -w0 release.jks`) and `ANDROID_KEYSTORE_PASSWORD`
3. Raise `version` in `pubspec.yaml`, then push a matching tag, such as `v1.0.0`.

To build on your own computer, put `release.jks` in `android` and create `android/key.properties`:

```properties
storeFile=release.jks
storePassword=...
keyAlias=bipmunk
keyPassword=...
```

```sh
flutter build apk --release --dart-define=API_URL=https://api.example.com
```

## The website

You need Node.js 20 or newer.

```sh
cd website
npm install
cp .env.example .env
npm run dev
```

It opens on port 3000. The dev server is set up to sit behind a `/proxy/3000/` address. For
production, run `npm run build` and then `NODE_ENV=production npm start`.

The store admin is at `/admin`. Nothing on the page links to it: open the address, or tap the name
in the footer five times. It is protected by the admin's sign-in, not by being hard to find.

Reset emails link to `/reset-password`. They are sent by the API, so set `WEBSITE_URL` and the
`EMAIL_` values in the API's `.env`.
