<p align="center">
  <img src="docs/brand/social-preview.png" alt="bipmunk. Scan, pay, walk out. Bip the chipmunk with full cheeks, next to groceries and a phone that scans a carton of oat milk." width="100%">
</p>

<p align="center">
  <strong>Shop without the till.</strong><br>
  Scan as you shop, pay on your phone and show a pass at the door. Or let your phone sing it.
</p>

<p align="center">
  <a href="https://github.com/aman0-007/bipmunk/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/aman0-007/bipmunk/ci.yml?branch=main&style=flat-square&label=tests" alt="Test status"></a>
  <a href="https://github.com/aman0-007/bipmunk/actions/workflows/website.yml"><img src="https://img.shields.io/github/actions/workflow/status/aman0-007/bipmunk/website.yml?branch=main&style=flat-square&label=website" alt="Website status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-c6e04f?style=flat-square" alt="MIT licence"></a>
  <a href="https://github.com/aman0-007/bipmunk/stargazers"><img src="https://img.shields.io/github/stars/aman0-007/bipmunk?style=flat-square&color=d96a33" alt="GitHub stars"></a>
  <a href="https://github.com/aman0-007/bipmunk/issues"><img src="https://img.shields.io/github/issues/aman0-007/bipmunk?style=flat-square&color=8a5636" alt="Open issues"></a>
  <a href="https://github.com/aman0-007/bipmunk/commits/main"><img src="https://img.shields.io/github/last-commit/aman0-007/bipmunk?style=flat-square&color=231a15" alt="Last commit"></a>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.50-02569b?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.50"></a>
  <img src="https://img.shields.io/badge/Android-8%2B-3ddc84?style=flat-square&logo=android&logoColor=white" alt="Android 8 or newer">
  <a href="https://pub.dev/packages/noctule"><img src="https://img.shields.io/badge/noctule-0.3-1e2147?style=flat-square&logo=dart&logoColor=white" alt="noctule 0.3"></a>
  <a href="https://react.dev"><img src="https://img.shields.io/badge/React-19-231a15?style=flat-square&logo=react&logoColor=61dafb" alt="React 19"></a>
  <a href="https://www.typescriptlang.org"><img src="https://img.shields.io/badge/TypeScript-5.8-3178c6?style=flat-square&logo=typescript&logoColor=white" alt="TypeScript 5.8"></a>
  <a href="https://tailwindcss.com"><img src="https://img.shields.io/badge/Tailwind_CSS-4-06b6d4?style=flat-square&logo=tailwindcss&logoColor=white" alt="Tailwind CSS 4"></a>
  <a href="https://github.com/aman0-007/bipmunk_api"><img src="https://img.shields.io/badge/API-.NET_10-512bd4?style=flat-square&logo=dotnet&logoColor=white" alt="API: .NET 10"></a>
</p>

<p align="center">
  <a href="https://aman0-007.github.io/bipmunk/"><strong>🐿️ See it live</strong></a>
  &nbsp;·&nbsp;
  <a href="https://aman0-007.github.io/bipmunk/#download"><strong>📱 Get the app</strong></a>
  &nbsp;·&nbsp;
  <a href="#get-started"><strong>🛠️ Get started</strong></a>
  &nbsp;·&nbsp;
  <a href="https://aman0-007.github.io/bipmunk_api/"><strong>📖 API reference</strong></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/aman0-007/bipmunk/issues/new"><strong>🐞 Report a bug</strong></a>
</p>

Bip is the chipmunk in the pictures. Chipmunks carry their shopping in their cheeks, and nobody has ever
seen one stand in line.

## Leave with a song

<p align="center">
  <img src="docs/images/door.gif" alt="On the website, Bip moves to the door and sings. The door hears the pass, shows a tick and the receipt prints. The second time the same pass is refused." width="100%">
</p>
<p align="center"><sub>The website lets you try it. The same pass works once, and never again.</sub></p>

## On your phone

<table>
  <tr>
    <td width="25%"><img src="docs/images/scan.png" alt="Scanning a barcode adds whole milk to the bag"></td>
    <td width="25%"><img src="docs/images/pass.png" alt="The exit pass as a QR code"></td>
    <td width="25%"><img src="docs/images/sound.png" alt="Bip sings the exit pass"></td>
    <td width="25%"><img src="docs/images/receipt.png" alt="A receipt that looks like paper"></td>
  </tr>
  <tr>
    <td align="center"><strong>Scan</strong></td>
    <td align="center"><strong>Show the pass</strong></td>
    <td align="center"><strong>Or sing it</strong></td>
    <td align="center"><strong>Keep the receipt</strong></td>
  </tr>
</table>

<details>
<summary><strong>See more screens</strong></summary>
<br>
<table>
  <tr>
    <td width="25%"><img src="docs/images/bag-dark.png" alt="The bag, in the dark theme"></td>
    <td width="25%"><img src="docs/images/done-dark.png" alt="You can go, in the dark theme"></td>
    <td width="25%"><img src="docs/images/door-dark.png" alt="The door listens for a pass, in the dark theme"></td>
    <td width="25%"><img src="docs/images/door-ok-dark.png" alt="The door says let them go, in the dark theme"></td>
  </tr>
</table>
<p align="center">
  <img src="docs/images/website.png" alt="The website: feed Bip and watch the total add up" width="49%">
  <img src="docs/images/website-dark.png" alt="The website in the dark theme" width="49%">
</p>
</details>

## Contents

[Features](#features) · [How it works](#how-it-works) · [Get started](#get-started) · [Settings](#settings) · [Passes by sound](#passes-by-sound) · [Releasing](#releasing) · [Project layout](#project-layout) · [Good to know](#good-to-know) · [Contributing](#contributing) · [Licence](#licence)

## Features

**For shoppers**

- **Scan** a barcode with the camera, or type the number
- **A bag that adds up** and stays put when you lose signal or close the app
- **Never paid twice:** if the connection drops while you pay, the app picks up the same order
- **Exit pass** as a QR code, or sent by sound
- **Receipts** that look like paper, kept in one place
- Light and dark, large text, and screen readers

**For the store**

- **Door check:** staff scan passes, or listen for one after another. Each pass works once
- **Products:** staff look up any product, with its picture (drawn by the API), price, stock and a barcode to scan
- **Admin:** a dashboard with the sales of the week and what runs low, products to add, change and
  remove, orders with refunds, people and activity, in the app and on the website
- **Password reset** by email

## How it works

```mermaid
flowchart LR
  App["Shopper's phone"] -- "order, pay, get a pass" --> API["bipmunk API"]
  App -. "QR code or sound" .-> Door["Door phone"]
  Door -- "may this one leave?" --> API
  Site["Website and admin"] --> API
  API --> DB[("PostgreSQL")]
```

The door phone never decides by itself. The API checks that the order is paid and that the pass was not
used before.

## Get started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer, Node.js 20 or newer and
Docker.

**1. Start the API**

```sh
git clone https://github.com/aman0-007/bipmunk_api.git
cd bipmunk_api
cp .env.example .env        # fill in the secrets
docker compose up -d --build
docker compose --profile seed run --rm seeder
```

**2. Run the app**

```sh
git clone https://github.com/aman0-007/bipmunk.git
cd bipmunk
cp .env.example .env
flutter pub get
flutter run --dart-define-from-file=.env
```

The example is set for the Android emulator. The file says what to change for a real phone.

**3. Run the website**

```sh
cd website
npm install
cp .env.example .env
npm run dev
```

It opens on port 3000, under `/proxy/3000/`. For production, run `npm run build` and then
`NODE_ENV=production npm start`.

The store admin is at `/admin`. Nothing on the page links to it: open the address, or tap the name in the
footer five times. It is protected by the admin's sign-in, not by being hard to find.

## Settings

**The app**, in `.env` or passed with `--dart-define`:

| Setting | Meaning |
| --- | --- |
| `API_URL` | Address of the API. Release builds need it, with https. |
| `TAX_RATE` | The same as `Pricing:TaxRate` in the API, for example `0.08`. Zero if left out. |

**The website**, in `website/.env`:

| Setting | Meaning |
| --- | --- |
| `API_URL` | Address of the API. |
| `SITE_URL` | Address of the website, for link previews and search engines. Without it, the address people ask for is used. |
| `VITE_API_BASE_URL` | Only to call the API straight from the browser. |
| `VITE_APP_REPO` | The GitHub repository whose newest release holds the app. |

Reset emails are sent by the API and link to the website's `/reset-password`. Set `WEBSITE_URL` and the
`EMAIL_` values in the API's `.env`.

## Passes by sound

Sound comes from the [noctule](https://pub.dev/packages/noctule) package.

- Both phones need Android 8 or newer, and the shopper and the door each allow the microphone.
- Hold the phones within about 20 cm. A noisy shop or a thick case can get in the way.
- iPhones show only the QR code, because noctule has no iPhone version yet.

Before you publish the app, try it with your own phones at the real door, and mention the microphone in
your privacy policy.

## Releasing

GitHub does it all when something reaches `main`:

| What changed | What happens |
| --- | --- |
| The app | A new APK is built, signed and published as a release. Then the website shows the new version |
| The website | Only the website is published again |
| Docs or tests | Only the tests run |

**Set it up once.** You need `openssl`, and the [GitHub command line tool](https://cli.github.com) saves you
some typing:

```sh
gh auth login
./scripts/setup-release.sh https://api.example.com   # the address of your API
```

This makes one signing key in `~/bipmunk-key`, stores it in the repository's secrets and starts the first
release. **Keep a copy of that folder.** Phones only accept an update signed with the same key.

| Kind | Name | Value |
| --- | --- | --- |
| Secret | `ANDROID_KEYSTORE` | The key, as base64 |
| Secret | `ANDROID_KEYSTORE_PASSWORD` | Its password |
| Variable | `API_URL` | Address of your API, with https. `https://api.bipmunk.sai9.tech` if left out |
| Variable | `TAX_RATE` | Only if you use it |

Without `gh`, the script says where to paste them. Until they are set, no release is made and the website
says that the app is coming soon. The first two numbers of a version come from `pubspec.yaml`, and GitHub
counts the last one up.

The website is on GitHub Pages, which only holds files. To sign in to its admin pages, the API must be
online, and its `FRONTEND_ORIGIN` must be the address of the website without a path, such as
`https://aman0-007.github.io`.

<details>
<summary><strong>Build it on your own computer</strong></summary>
<br>

Copy `release.jks` from `~/bipmunk-key` to `android` and create `android/key.properties`:

```properties
storeFile=release.jks
storePassword=...
keyAlias=bipmunk
keyPassword=...
```

```sh
flutter build apk --release --dart-define=API_URL=https://api.example.com
```

</details>

## Project layout

| Folder | What it holds |
| --- | --- |
| `lib/data` | The API, the session, the bag, paying and sound |
| `lib/pages` | One file for each part of the app |
| `lib/ui` | Colours, type, the logo and shared pieces |
| `test` | App tests, with a stand-in for the store, the camera and the sound |
| `scripts` | Sets up releases |
| `website` | Landing page, password reset and the store admin |
| [`docs`](docs/README.md) | Logos, chipmunks, screens and store pictures |

The API has [its own repository](https://github.com/aman0-007/bipmunk_api).

## Good to know

- **No real money moves yet.** Payments go through the API's test provider.
- **Staff and admins cannot shop.** Staff get the door check and the products in the
  same app, and admins get everything for running the store.
- **Sound is new.** Keep the QR code ready.

## Contributing

Bug reports, ideas and fixes are welcome. [How to help](CONTRIBUTING.md).

## Licence

The code is under the [MIT licence](LICENSE). **The name, the logo and the chipmunks are not part of it**,
so please use your own in your own app. [What you may do with them](NOTICE.md).
