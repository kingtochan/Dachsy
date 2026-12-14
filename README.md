# Dachsy 🐾

Dachsy is a macOS desktop pet: a friendly dachshund to feed, play with, clean, and focus alongside. This repository includes both the Swift source and a ready-to-launch, ad-hoc-signed `Dachsy.app` bundle.

## Run Dachsy

macOS 14 or later is required. From the repository folder, launch the included app:

```bash
open Dachsy.app
```

You can also run `./run.sh`; it opens the included app and only rebuilds when the bundle is absent. On first launch, macOS may require you to Control-click `Dachsy.app`, choose **Open**, then confirm.

## Install

Copy the app to Applications if you would like to keep it outside the repository:

```bash
cp -R Dachsy.app /Applications/
```

To start Dachsy at login, add the installed app in **System Settings → General → Login Items**.

## Rebuild from source

Rebuilding requires Xcode and the macOS 14 SDK. The build script creates a fresh release app, copies the source assets, validates its ad-hoc signature, and replaces `Dachsy.app` at the repository root.

```bash
./build_app.sh
```

Build and open it in one step:

```bash
./build_app.sh --run
```

## What Dachsy can do

- Track food, joy, energy, and cleanliness. Stats are saved between launches, and Dachsy rests gently while you're away.
- React to feeding, playing, baths, and petting with pixel-art animations, speech bubbles, and optional sound effects.
- Take naps: Dachsy dozes off when exhausted and wakes up fully rested, or you can tuck them in and wake them yourself.
- Run a 1–120 minute focus session (presets for 15, 25, 45, and 60 minutes). The countdown shows in the menu bar, and stats pause while you work.
- Chat with fast, offline replies. Words like *feed*, *walk*, *bath*, or *nap* trigger actions.
- Live in the menu bar: closing the window hides Dachsy instead of quitting, and the paw menu shows stats and quick actions.
- Stay above other windows (**Always on Top**) or follow you across Spaces.

| Interaction | Result |
|---|---|
| Click Dachsy | Pet Dachsy |
| ⌘1 – ⌘5 | Feed, Play, Bath, Pet, Nap/Wake |
| ⌘F | Open the focus-session panel |
| ⌘, or the gear | Settings: pet name, always on top, Spaces, sounds, reset |
| ⌘W / close button | Hide to the menu bar (click the Dock icon or paw menu to bring back) |
| Menu-bar paw | Stats, quick actions, focus start/stop, show window, quit |

## Project layout

```text
├── Dachsy.app/                 # Ready-to-launch macOS application bundle
├── AppInfo.plist               # Bundle metadata
├── Sources/Dachsy/
│   ├── App/                    # SwiftUI entry point and menu-bar integration
│   ├── Models/                 # Dog state, stats, and interaction logic
│   ├── Views/                  # Desktop-pet interface
│   ├── Utilities/              # Sound effects and offline chat
│   ├── Windowing/              # AppKit window behaviour
│   └── Resources/              # Icon and dog-state artwork
├── build_app.sh                # Release build, packaging, and signing
├── run.sh                      # Launch the included app or rebuild if absent
└── Package.swift               # Swift package definition
```
