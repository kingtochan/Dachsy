# Dachsy 🐾

An interactive sausage dog (dachshund) desktop pet for macOS. Feed him, play fetch, keep him clean and happy, and focus together with built-in Pomodoro sessions. Dachsy lives comfortably in a window on your desktop with an accompanying menu bar control center, and features an optional AI personality via Claude or Ollama.

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue) ![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange)

---

## ✨ Features

- **12 Expressive Animated States**: Happy, hungry, tired, sleeping, excited, dirty, sad, playing, feeding, studying, focus, and default
- **Stat System**: Hunger, Happiness, Energy, and Cleanliness naturally decay over time
- **Core Interactions**: Feed 🍖, Play 🎾, Clean 🛁, and Pet ❤️ with instant responses
- **💼 Work (Pomodoro Timer)**: Set a focus session duration (1–120 min); stats lock at 100% while you work, Dachsy studies alongside you and celebrates when finished
- **💬 Chat Box**: Type a message to Dachsy; friendly praise boosts happiness, scolding makes him remorseful, and action commands trigger feeding, playing, or napping
- **🧭 macOS Menu Bar Status Item**: Discreet paw icon (`🐾`) in your menu bar to check Dachsy, trigger actions, toggle Always on Top, or quit
- **🔊 Subtle Native Audio Feedback**: Gentle macOS system sounds on pokes, treats, toys, and focus completion (can be muted anytime in Settings)
- **🧠 Optional AI Personality**: Completely separate and optional. Works 100% offline out-of-the-box, or connects to **Claude 3.5 Haiku** or a local **Ollama** model
- **🪟 Flexible Window**: Always on Top toggle, draggable background, transparent title bar, and standard window controls

---

## 🎮 How to Interact

| Action | What Happens |
|---|---|
| **Tap / Click Dachsy** | Pets Dachsy! Wiggles excitedly with joyful sound feedback ❤️ |
| **Feed Button (🍖)** | Feeds Dachsy (+35 Hunger, +8 Happy) with eating animation |
| **Play Button (🎾)** | Plays fetch with Dachsy (+28 Happy, -22 Energy) |
| **Clean Button (🛁)** | Gives Dachsy a refreshing bath (+45 Cleanliness) |
| **Work Button (💼)** | Opens Pomodoro timer; Dachsy hits the books while you work |
| **Chat Input** | Talk to Dachsy (supports praise, scolding, questions, or feed/play/sleep commands) |
| **Menu Bar Icon (🐾)** | Quick menu to feed, play, clean, pet, show window, toggle Always on Top, or quit |

---

## 🚀 Quick Start

### 1. Launch Immediately

From the project folder, simply run:

```bash
open Dachsy.app
```

Look at your screen or menu bar (top right)—Dachsy `🐾` is already waiting for you!

> **Note**: If `Dachsy.app` has not been built yet, run `./build_app.sh --run` once to generate it. If macOS shows a security prompt on first launch, right-click `Dachsy.app` and choose **Open**.

### 2. Install to Applications (Optional)

To keep Dachsy in your Applications folder:

```bash
cp -R Dachsy.app /Applications/
```

### 3. Rebuilding from Source (Optional)

If you ever modify the code or want to compile from source, rebuild and package in one command:

```bash
./build_app.sh
```

Or build and launch immediately:

```bash
./build_app.sh --run
```

#### No Apple Developer License Required
Dachsy is compiled locally and signed with native macOS ad-hoc code signing (`codesign -s -`), allowing it to run smoothly on your Mac without any paid Apple Developer Program membership or certificates.

---

## 🧠 AI Responses (Optional)

Dachsy is fully functional offline by default, using instant, built-in smart reactions with zero network requests. If you'd like dynamic LLM responses:

1. Click the **gear icon** in the title bar to open **Settings**.
2. Toggle on **AI Personality (Optional)**.
3. Choose your provider:

### Claude API
- Select **Claude** → paste your API key from [console.anthropic.com](https://console.anthropic.com)
- Uses `claude-3-5-haiku` for fast, lightweight responses

### Ollama (Local, Free)
- Install [Ollama](https://ollama.com) and pull a model:
  ```bash
  ollama pull llama3.2:1b
  ```
- Select **Ollama** in Settings → enter the model name (e.g. `llama3.2:1b`)
- Ensure Ollama is running in the background (`localhost:11434`)

---

## 📁 Project Structure

```
├── Sources/Dachsy/
│   ├── App/
│   │   ├── DachsyApp.swift            # SwiftUI App entry point & window styling
│   │   ├── AppDelegate.swift          # AppKit delegate & lifecycle coordination
│   │   └── StatusItemManager.swift    # macOS menu bar status icon (🐾) & quick actions menu
│   ├── Models/
│   │   ├── DogScenario.swift          # Dog scenarios, animation states & scenario responses
│   │   ├── DogStats.swift             # Dog stats, decay system & mutating action formulas
│   │   └── DogViewModel.swift         # Core state observable, Pomodoro timer & interaction logic
│   ├── Views/
│   │   ├── ContentView.swift          # Main pet view container & Pomodoro layout
│   │   ├── DogAreaView.swift          # Animated dog image, petting gesture & speech bubble
│   │   ├── StatBarView.swift          # Modular animated stat bars
│   │   ├── SpeechBubbleView.swift     # Speech bubble & triangle tail
│   │   ├── ActionButton.swift         # Quick action buttons (Feed, Play, Clean, Pet, Work)
│   │   └── SettingsView.swift         # Settings sheet (Always on Top, Mute, Optional AI)
│   ├── Windowing/
│   │   └── WindowManager.swift        # Window level, transparent styling, and positioning
│   ├── Utilities/
│   │   ├── AIService.swift            # Optional AI Service (Claude & Ollama APIs, separated from core)
│   │   ├── LocalResponder.swift       # Built-in instant local chat response engine
│   │   └── SoundManager.swift         # Subtle native macOS audio feedback (Pop, Tink, Bottle, Hero)
│   └── Resources/
│       ├── AppIcon.icns
│       └── sausage_dog_scenarios/     # All 12 dog state images
├── build_app.sh                       # Automates release build, Info.plist, bundling & ad-hoc signing
├── run.sh                             # Quick build & launch script
└── Package.swift                      # Swift Package definition (macOS 14+)
```

---

## Auto-start on Login

To have Dachsy launch automatically:

**System Settings → General → Login Items → add Dachsy**

---

## License

Apache-2.0
