# The iPhone app

A browser in the manner of Safari with the Autopsy search server inside. It can be built on Linux or a Mac, without Xcode.

| Folder | What it is |
|---|---|
| `app/` | The app, in Objective-C, and `build.sh`, which makes `dist/Autopsy.ipa` |
| `shield/` | The ad blocker's lists, the code for the speed of videos, and the scripts that make both |
| `files/firefox-ios/AutopsyServer/` | `libautopsy.a`: the search server and the ad blocker's site rules, built from `../src/phone.blood` |
| everything else | Another browser, made from Firefox for iOS. [More about it below](#the-browser-made-from-firefox) |

## Build it

On Ubuntu:

    sudo apt install clang lld librsvg2-bin unzip zip
    LLD=$(ls /usr/lib/llvm-*/bin/ld64.lld | tail -1) sh ios/app/build.sh

On a Mac: `brew install lld librsvg`, then `sh ios/app/build.sh`. On GitHub: open the Actions tab, choose "iPhone app" and press
"Run workflow".

The app is not signed. AltStore, SideStore or Sideloadly do that when they install it.

After changes in `src/`, build the library again. That needs a Mac: `sh ios/build_library.sh ios/files`. The workflow on GitHub
does it by itself.

## How it works

| File | What it does |
|---|---|
| `server.m` | Runs the server on a thread of its own, at `http://127.0.0.1:8866`, where only the phone itself can reach it. When you leave the app, it gets 20 seconds to finish a summary and is then stopped, because iOS suspends the app anyway |
| `browser.m` | The window: which tab is shown, and how the bar, the pages and the cards move |
| `bar.m`, `overview.m` | The bar at the bottom, and all tabs as cards |
| `tab.m` | One tab. Before a page loads, it puts the filters and scripts for that site in place. It uses one switch of WebKit that Apple does not document, so that nothing on a page hides under the bar; the App Store would not accept that, sideloading does |
| `shield.m` | Hands the filter lists to WebKit, once per version, and asks `libautopsy.a` for the scripts of a site |
| `list.m`, `sheets.m` | Settings, bookmarks, history, and what is offered while you type |
| `store.m` | What is remembered. Nothing of a private tab is written anywhere |
| `apple.h`, `tbd/` | The parts of Apple's frameworks that the app uses. `make_header.py` takes the exact names and types from WebKit's own headers and from the objc2 crates, so a wrong name does not compile |

**The ad blocker.** Apple lets no app run browser extensions such as uBlock Origin in its web views. What works is the way
AdGuard for Safari does it: its lists are translated into rules that WebKit follows by itself, before anything is loaded. What
these rules cannot do, for example removing the ads from the data of a YouTube video, small scripts from the same lists do in
the page. `shield/update.sh` gets the newest lists and translates them again.

**The speed of videos.** `shield/build_speed.sh` packs Video Speed Controller, and `shield/speed.head.js` gives it the speed
from the settings. When you choose another speed in a site's own player, that choice stays for that video.

## The browser made from Firefox

It was the plan for version 1.1: [Firefox for iOS](https://github.com/mozilla-mobile/firefox-ios) at commit `d80c537`
(version 163.0) with the Autopsy server inside. It is kept for whoever wants to go on with it. Nobody has built it with
Xcode yet.

| File | What it is |
|---|---|
| `autopsy.patch` | The changes to Firefox's own files |
| `files/` | New files and pictures. The Swift code is in `files/firefox-ios/Client/Autopsy/` |
| `prepare.sh` | Gets Firefox and applies both. The result is the whole source of the browser |
| `build_ipa.sh` | Builds the `.ipa` with Xcode 27.1 or newer, Node.js and Python 3. It takes one to two hours |
| `save.sh` | Writes your changes to the browser back into `autopsy.patch` and `files/` |

On GitHub, the workflow "iPhone browser from Firefox" builds it when you start it by hand.

## Licence

The app is under the AGPL 3.0 or later, like the rest of Autopsy. AdGuard's lists are under the LGPL 3.0 and its code under the
GPL 3.0, Video Speed Controller is under the MIT licence. Firefox's files and the changes to them are under the
[MPL 2.0](https://www.mozilla.org/MPL/2.0/). Safari, AdGuard, Firefox and Mozilla are names of others who take no part in this.
