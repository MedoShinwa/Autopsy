# Autopsy browser

This is the source of Firefox for iOS (commit d80c53762079, version 163.0) with the Autopsy search server built in. The other
documents in this folder are Mozilla's and describe Firefox.

New files:

- `firefox-ios/Client/Autopsy/`: starts and stops the server, adds it as the first search engine, and adds its row to the settings
- `firefox-ios/AutopsyServer/`: the server itself, a finished library written in Blood, and its header

Changed files have a comment that starts with "Autopsy:" where the reason is not obvious.

To build it on a Mac with Xcode 27.1 or newer:

1. `./bootstrap.sh firefox --force`
2. Open `firefox-ios/Client.xcodeproj`.
3. Choose the scheme "Firefox" and your iPhone. Under "Signing & Capabilities", turn on automatic signing and choose your team, for
   the target "Client" and for every other target that Xcode complains about.
4. Run.

For an `.ipa` to sideload, use `ios/build_ipa.sh` from the Autopsy repository and give it this folder:
`sh ios/build_ipa.sh /path/to/this/folder`.

Firefox's files and the changes to them are under the MPL 2.0, the server is under the AGPL 3.0 or later, and the app as a whole
is under the AGPL 3.0 or later. Firefox and Mozilla are trademarks of the Mozilla Foundation, which has nothing to do with this
app.
