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

- Track hunger, happiness, energy, and cleanliness over time.
- Respond to feeding, playing, cleaning, and petting with animated dog states and optional sound effects.
- Run a 1–120 minute focus session while Dachsy studies alongside you.
- Chat using fast built-in offline responses.
- Offer quick actions and window controls from the menu-bar paw icon.
- Stay above other windows when **Always on Top** is enabled.

| Interaction | Result |
|---|---|
| Click Dachsy | Pet Dachsy |
| Feed, Play, Clean, Pet | Change Dachsy’s stats and animation |
| Work | Choose and start a focus session |
| Chat field | Talk to Dachsy or use feed/play/sleep words |
| Menu-bar paw | Use quick actions, show the window, or quit |

## Optional AI personality

Dachsy works fully offline by default. To use dynamic responses, open the gear icon in the app and enable **AI Personality**.

- **Claude:** add an Anthropic API key. Dachsy uses `claude-3-5-haiku-latest`.
- **Ollama:** install [Ollama](https://ollama.com), start it locally, and enter a model name such as `llama3.2:1b`. For example:

  ```bash
  ollama pull llama3.2:1b
  ```

If an AI request is unavailable or fails, Dachsy falls back to its local responses.

## Project layout

```text
├── Dachsy.app/                 # Ready-to-launch macOS application bundle
├── AppInfo.plist               # Bundle metadata
├── Sources/Dachsy/
│   ├── App/                    # SwiftUI entry point and menu-bar integration
│   ├── Models/                 # Dog state, stats, and interaction logic
│   ├── Views/                  # Desktop-pet interface
│   ├── Utilities/              # Sound and optional AI services
│   ├── Windowing/              # AppKit window behaviour
│   └── Resources/              # Icon and dog-state artwork
├── build_app.sh                # Release build, packaging, and signing
├── run.sh                      # Launch the included app or rebuild if absent
└── Package.swift               # Swift package definition
```
