# Changes

## 1.2.0

- iPhone: a new app in the manner of Safari. The address and the buttons are at the bottom, tabs are cards, there are
  private tabs, bookmarks and history, and everything moves with your finger. It installs over "Autopsy mini" and keeps its
  settings.
- iPhone: an ad blocker with AdGuard's filter lists. It can be switched off, for one site or for all.
- iPhone: a default speed for all videos, on every site.
- The home page fits the screen of a phone exactly, and the strip behind the clock has the colour of the page.
- The browser made from Firefox is still in the `ios` folder, but is no longer part of a release.

## 1.1.0

- New: an AI summary above the results, written by your own models with llama.cpp or by Google Gemini. It links every fact to
  its source, takes follow-up questions, and works in Arabic and other languages that run from right to left. It uses the
  context size your llama-server was started with. Choose the model on the Settings page.
- New, experimental: a browser for the iPhone, made from Firefox for iOS, with Autopsy running inside the app.
- Fixed: starting Autopsy on Windows a second time showed "cannot listen on 127.0.0.1:8866". It opens your browser again.
- Arabic, Hebrew, Persian and Urdu results are set from right to left.

## 1.0.0

- The program is now called Autopsy. It was called Sanguine before.
- New logo and window.
- JSON says why there are no results when you ask for one engine by name and that engine is resting.
- The results page fits narrow phones.

Autopsy keeps its settings in its own folder. To take over the settings of Sanguine, copy `sanguine.conf` from the
`Sanguine` folder (on Windows in `%APPDATA%`) to the `Autopsy` folder next to it and call it `autopsy.conf`.
