# Star Map widget

<img src="docs/icon.png" width="96" alt="Star Map app icon">

A macOS widget that shows the night sky above you, with the Moon and the bright planets.
It redraws every 30 minutes. During the day it shows tonight at 9 pm.

![Sky map for New York, December 15 2026, 9 pm](docs/sky-map.png)

| Large widget | Medium and small widgets |
| --- | --- |
| ![Large widget](docs/widget-large.png) | ![Medium widget](docs/widget-medium.png) <br> ![Small widget](docs/widget-small.png) |

![Extra large widget](docs/widget-extra-large.png)

Screenshots are drawn for New York on December 15, 2026 at 9 pm.

Under the map is a list: sunset, when the sky gets fully dark, sunrise, the Moon's phase and
when it rises or sets during the night, which planets are up, the next full and new moon,
and sunset plus moon phase for the next five nights.

Each map is labeled with the moment it shows, such as "Tonight · 9:00 PM" or "Live · 11:42 PM".
Sun times sit on one line with symbols, planets that are up now are highlighted, and planets
still to rise show an up arrow with their rising time.

Sizes: small (map and time), medium (map and a short list), large (big map with sun times beside
it, Moon and planets below), extra large (map and the full list with the coming nights).

## Build and install

You need Xcode (from the App Store) and XcodeGen.

```
brew install xcodegen
git clone https://github.com/Tydos/star-map-widget.git
cd star-map-widget
xcodegen
xcodebuild -project StarMap.xcodeproj -scheme StarMap -configuration Debug -derivedDataPath build \
  CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM="" build
mkdir -p ~/Applications
cp -R build/Build/Products/Debug/StarMap.app ~/Applications/
open ~/Applications/StarMap.app
```

The build line above signs the app for this Mac only.

For a stable install, open StarMap.xcodeproj in Xcode, sign in under Xcode > Settings > Accounts,
and pick your Apple ID as the Team for both targets. Without a Team the app is signed for this Mac
only, and macOS forgets the location permission after every rebuild.

## Add it to the desktop

Right-click the desktop, choose Edit Widgets, search for "Star Map", and drag it out.

## Keep it in color when you're using other apps

System Settings > Desktop & Dock > Widgets > Widget style: choose Full-color.
On Automatic, macOS fades desktop widgets whenever another app is in front.

## Where things are

- `Packages/SkyCore`: star, Sun, Moon, and planet math, the nightly list, and drawing. Run `swift test` there.
- `App`: the small app that carries the widget, plus its icon.
- `Widget`: the widget itself.
- `Tools/make-icon.swift`: draws the app icon. Run `swift Tools/make-icon.swift out.png`.

## Sources

- Stars and constellation lines: d3-celestial by Olaf Frohn (BSD license, see THIRD_PARTY_NOTICES.md).
- Planets and Sun: JPL "Approximate Positions of the Planets".
- Moon: Paul Schlyter, "How to compute planetary positions".
- Tests check results against JPL Horizons and the US Naval Observatory.
