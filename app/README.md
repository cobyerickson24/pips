# Quint for iPhone

The App Store version of Quint. It is the same game as the website (`../index.html`), wrapped in a native
iPhone app with [Capacitor](https://capacitorjs.com). The app bundles the 3D, physics and online-play
libraries and the fonts, so it opens instantly and works offline (online play still needs the internet).
It also adds vibration on your throws, holds, scores and Quints.

## First time on your Mac

You need Xcode and Node.js (https://nodejs.org, the LTS version).

```sh
git clone https://github.com/cobyerickson24/quint.git
cd pips/app
npm install
npm run ios
```

`npm run ios` builds the app's copy of the game, copies it into the Xcode project and opens Xcode.
Do not create a new Xcode project; open this one (`ios/App/App.xcodeproj`).

In Xcode:
1. Click **App** at the top of the file list, then the **App** target, then **Signing & Capabilities**.
2. Tick **Automatically manage signing** and pick your team (your Apple Developer account).
   The bundle identifier is `com.cobyerickson.pips`.
3. Plug in your iPhone (or pick it from the device menu at the top) and press **Run** (the play button).
   The first time, your phone asks you to trust the developer: Settings > General > VPN & Device Management.

## After changing the game

Edit `../index.html` as usual (the website updates on push). Then, to update the app:

```sh
cd app
npm run sync      # rebuild and copy into Xcode
```

Before each App Store upload, raise the version in Xcode (General > Identity: Version, and Build).

## Uploading to the App Store

In Xcode: pick **Any iOS Device (arm64)** as the device, then **Product > Archive**. When it finishes,
the Organizer opens: **Distribute App > App Store Connect > Upload**. The build shows up in
App Store Connect (TestFlight) after a few minutes.

## What's here

- `build.mjs` makes `www/` from `../index.html`, swapping internet links for bundled copies.
- `fonts/` the game's fonts (SIL Open Font License).
- `assets/` the app icon (1024x1024) and launch screen source images.
- `ios/` the Xcode project (iPhone only, portrait).
