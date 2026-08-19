# 🎲 Randomizer — Menu Bar + WidgetKit for macOS

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue)](https://www.apple.com/macos/sonoma/)
[![Xcode 15+](https://img.shields.io/badge/Xcode-15%2B-orange)](https://developer.apple.com/xcode/)
[![Swift 5.9](https://img.shields.io/badge/Swift-5.9%2B-orange)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/tests-48%20passing-brightgreen)](#testing)

A native macOS randomizer that lives where you need it: **in the menu bar and on the Desktop as a WidgetKit widget**. No network, no accounts, no tracking — just fast, local, fair picks. The spinning wheel is the hero.

> **Bundle ID:** `com.elliotreich.randomizer` · **Requires:** macOS 14 Sonoma, Xcode 15+ · **License:** MIT

---

## ✨ What it does

| Mode | Icon | What it randomizes | Controls |
|------|------|-------------------|----------|
| **Wheel** | `chart.pie.fill` · **pink** | **Spin the wheel — the hero randomizer** | 260pt wheel, 8–12 slices, curated palette, pointer at top, 2.65s spin + 1.1s settle, tap wheel or **Randomize** (`⌘R`). Uses the same lists as Lists mode. |
| **Lists** | `list.bullet` · orange | Pick one item from any list | Create/duplicate/delete lists, add inline, import from clipboard (comma or newline), flow-layout chips with × remove. Presets: Lunch Spots, Team Standup, Weekend Ideas, Yes/No/Maybe. |
| **Numbers** | `number` · blue | Integers in a range | Min/Max, Count 1–20, Allow duplicates, Sorted, presets 1–10/1–100/0–1/1–6. |
| **Dice** | `dice.fill` · purple | Tabletop dice | D4 D6 D8 D10 D12 D20 D100, Count 1–10, Modifier −20…+20, `3d6+2` notation, live preview. |
| **Coin** | `centsign.circle.fill` · teal | Heads / Tails | Fair 50/50, tap to flip, streak. |

Every pick:
- animates through scratch values (6 for lists/numbers/dice/coin, 32 for wheel),
- writes `LastResult` + `HistoryEntry` to `UserDefaults` (`com.elliotreich.randomizer` + `group.com.elliotreich.randomizer` fallback),
- calls `WidgetCenter.shared.reloadAllTimelines()` — widgets update instantly,
- keeps the last 50 picks.

**Result card** — 30pt rounded headline, subline, relative time, **Copy**, rolling blur. Big blue **Randomize** (`⌘R`). Footer: `⌘R to randomize` + “Add to Desktop with Widgets”.

---

## 🎡 The wheel

The wheel is the centerpiece — 8 slices for **Lunch Spots** (Sushi, Tacos, Pizza, Salad, Burgers, Thai, Ramen, Deli), pointer at top, labels stay upright (even Thai at the bottom). Extra 4–5 full rotations + jitter before the settle, so it never lands on the same adjustment. Tap the wheel itself or the blue button. The wheel is `Canvas`-based `WheelSlice` shapes with a curated 12-color palette (orange, blue, purple, pink-red, teal, green, amber…) and stays in sync with the result card via `winningIndex`.

---

## 🖥 Screenshots

### Wheel — the hero
![Wheel](docs/screenshot-wheel.png)
*260pt wheel, Tacos at the pointer, 8 slices, 2.65s spin. The same view powers the menu bar popover and the fallback `NSWindow`.*

### Lists · Numbers · Dice · Coin
| Lists | Numbers | Dice | Coin |
|-------|---------|------|------|
| ![Lists](docs/screenshot-lists.png) | ![Numbers](docs/screenshot-numbers.png) | ![Dice](docs/screenshot-dice.png) | ![Coin](docs/screenshot-coin.png) |

### Widgets — Small + Medium
![Widgets](docs/widget-preview.png)
*Small shows last pick + Randomize; Medium adds pick count and Roll Dice. Both are `StaticConfiguration` with `RandomizeIntent`.*

### Window fallback (when the menu bar is crowded)
![Window](docs/screenshot-window.png)
*The same `PopoverView` in a regular `NSWindow` (400×672) — `AppDelegate` opens it on launch if the extra is hidden.*

---

## 📦 Installation

### Option 1: Download Release (recommended)

1. Go to **Releases** → download `Randomizer-1.0.zip`
2. Unzip → drag `Randomizer.app` to `/Applications`
3. First launch: Right-click → Open (to bypass Gatekeeper for ad-hoc signature), then allow.
4. The die icon appears in the menu bar. If you don’t see it (notch Macs hide extras), the window still opens — `open /Applications/Randomizer.app`.
5. Right-click Desktop → **Edit Widgets** → search “Randomizer” → add Small or Medium.

### Option 2: Build from source

```bash
# 1. Clone
git clone https://github.com/elliotreich/randomizer.git
cd randomizer

# 2. Prereqs
brew install xcodegen

# 3. Generate project
xcodegen generate
open Randomizer.xcodeproj # Select scheme Randomizer → My Mac → ⌘R

# 4. Or command line
xcodebuild -project Randomizer.xcodeproj -scheme Randomizer -configuration Release
open ~/Library/Developer/Xcode/DerivedData/Randomizer-*/Build/Products/Release/Randomizer.app

# 5. Install to /Applications
cp -R ~/Library/Developer/Xcode/DerivedData/Randomizer-*/Build/Products/Release/Randomizer.app /Applications/Randomizer.app
```

**Build artifact:** The Release build is also checked in as `Randomizer.app` at the repo root for convenience (ad-hoc signed, runtime hardened). It’s the same artifact you get from `xcodebuild Release`.

---

## 🎛 Using the app

**Menu bar popover** — 386×580, ultraThin header, pill `ModePicker` (Wheel · Lists · Numbers · Dice · Coin), scrollable controls.

- Click the die in the menu bar to toggle. `⌘R` randomizes, `⌘O` opens the window, `⌘Q` quits.
- Gear → **Settings** (`⌘,`) — *General* (launch at login, sound, auto-copy, default mode, clear history), *Lists* (reorder, delete, reset), *About*.
- **Wheel/Lists:** Menu to switch lists, pencil to manage, Add field + clipboard import (the clipboard button imports comma or newline separated values).
- Data lives in `~/Library/Preferences/com.elliotreich.randomizer.plist` (and `group.com.elliotreich.randomizer` when the App Group is added). No iCloud.

**WidgetKit:** The widget and the app share `Shared/` models via `SharedConstants.sharedDefaults`. The widget’s `RandomizeIntent` is a pure function — `RandomizerStore.performIntentRandomize(modeOverride:)` — no UI needed.

> **App Group note:** Entitlements ship without `group.com.elliotreich.randomizer` so the project builds ad-hoc without a Team ID. For TestFlight/App Store, add **Signing & Capabilities → App Groups** in Xcode and the write-through in `SharedConstants` will keep both stores in sync.

---

## 🧪 Testing

48 tests, ~0.3s, no UI, no network.

```bash
# Run all tests
xcodebuild test -project Randomizer.xcodeproj -scheme Randomizer -destination 'platform=macOS'
# or in Xcode: Product → Test (⌘U)

# Verbose
xcodebuild test -project Randomizer.xcodeproj -scheme Randomizer -destination 'platform=macOS' -verbose
```

Coverage:

- **ListPreset / presets** — isEmpty, trimming, presets count
- **NumberConfig / DiceConfig** — normalized bounds, clamping, availableSides, notation
- **RandomizerStore.computeResult** — lists (pick ∈ items, empty list), numbers (unique/sorted/count, swapped min/max), dice (notation, modifier, single vs multi), coin (50/50), wheel ≡ lists
- **History** — capped at 50, newest first
- **Wheel math** — segmentAngle, uprightAngle (never upside-down), settle delta, rotation accumulation
- **Persistence** — encode/decode round-trip for LastResult, History, ListPreset
- **SharedConstants** — suite fallback, write-through

See `RandomizerTests/` for the full suite. Tests live in `RandomizerTests/` and are compiled into the `RandomizerTests` target (host is `Randomizer`).

---

## 🏗 Architecture

```
Randomizer/
  project.yml                         # xcodegen — 3 targets: Randomizer, Widget, Tests
  Randomizer/
    RandomizerApp.swift               # MenuBarExtra(.window) + fallback NSWindow + AppDelegate
    Resources/Assets.xcassets         # AppIcon + AccentColor
    Info.plist                        # LSUIElement = YES
    Randomizer.entitlements           # app-sandbox false (add App Group for store)
    Views/                            # PopoverView, ResultCard, *ModeControls, SettingsView
    Components/                       # ModePicker, WheelView (Canvas + slices + pointer)
  RandomizerWidget/
    RandomizerWidget.swift            # TimelineProvider + Small/Medium + StaticConfiguration
    RandomizeIntent.swift             # AppIntent → performIntentRandomize
    RandomizerWidgetBundle.swift
  Shared/                             # ← compiled into app + widget + tests, no SwiftUI
    SharedConstants.swift
    RandomizerMode.swift              # Wheel, Lists, Numbers, Dice, Coin
    ListPreset.swift                  # + NumberConfig, DiceConfig
    HistoryEntry.swift                # + LastResult
    RandomizerStore.swift             # @MainActor ObservableObject + persistence + randomize()
  RandomizerTests/
    RandomizerTests.swift             # 48 tests
    Fixtures.swift
  docs/                               # screenshots (live captures)
```

**Design system:** Operate mode — restrained neutral + one saturated accent per mode (pink/orange/blue/purple/teal), SF Rounded headlines, fixed 11–13pt scale, 150–250ms springs, skeletons over spinners, empty states that teach. First viewport is the mechanism: result card (148pt) → controls → primary action → history — one scan path.

---

## 🚀 CI

GitHub Actions — `.github/workflows/ci.yml` — runs on every push/PR:

- `xcodegen generate`
- `xcodebuild build -configuration Debug`
- `xcodebuild test -destination 'platform=macOS'`

Badge: `![CI](https://github.com/elliotreich/randomizer/actions/workflows/ci.yml/badge.svg)`

---

## 🛠 Development

```bash
# Regenerate after editing project.yml
xcodegen generate

# Lint the wheel label math quickly
swift test # or Xcode Test navigator
```

To change the default mode, edit `RandomizerStore.loadMode() fallback` (currently `.wheel`) and the `SupportedFamilies` in the widget.

---

## 📄 License

MIT — see [LICENSE](LICENSE). Copyright © 2026 Elliot Reich.

## 🙏 Credits

Built with SwiftUI, WidgetKit, AppIntents. Wheel palette inspired by classiclottery wheels. No dependencies beyond Apple SDKs and `xcodegen`.

---

**You’re all set.** Star the repo if the wheel has ever saved a lunch debate. 🎯
