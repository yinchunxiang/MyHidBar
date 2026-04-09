# MyHidBar

MyHidBar is a native macOS menu bar utility inspired by Vanilla. It gives you a Vanilla-style collapsible hidden section by default, plus one optional completely hidden section in the system menu bar, with a native SwiftUI preferences window and AppKit-based overlay rendering.

## Features

- Collapsible hidden menu bar section controlled by a dedicated toggle item.
- Optional completely hidden section that is only revealed while preferences are open.
- Auto-hide timer after revealing hidden icons.
- Configurable global shortcut recorder for toggling the hidden section.
- Optional launch-at-login support through `SMAppService`.
- Menu bar background blending using screen capture, with a material fallback if permission is unavailable.
- Notch-aware setup guidance when menu bar controls are truncated or overflow hidden.
- Native macOS accessory app with no Dock icon.

## Tech Stack

- Swift 6
- SwiftUI for preferences UI
- AppKit for menu bar items, windows, and app lifecycle
- Swift Package Manager for project structure and builds
- Quartz/CoreGraphics for menu bar frame calculations and background capture

## Module Layout

- `Sources/HidBarCore`
  Core configuration, persisted settings, overlay geometry, permissions, and startup helpers.
- `Sources/HidBarUI`
  Menu bar controller, overlay windows, preferences window, and app coordinator.
- `Sources/MyHidBar`
  Minimal app entry point.
- `Scripts`
  Build and validation scripts that work in the current command-line-tools environment.
- `Docs`
  Implementation plan and execution notes.

## Project Docs

- `Docs/IMPLEMENTATION_PLAN.md`
  Original implementation plan and validation approach.
- `Docs/DEVELOPMENT_STATUS.md`
  Current development/test progress, known constraints, and recommended next iterations.
- `Docs/CURRENT_BASELINE.md`
  Latest practical baseline after the April 2026 Vanilla-alignment iterations, including the shift from overlay hiding to native menu bar spacing.
- `Docs/MANUAL_QA_CHECKLIST.md`
  Manual regression checklist for validating local builds.
- `Docs/KNOWN_ISSUES.md`
  Current environment limitations, product gaps, and follow-up items.

## Build

Run:

```bash
zsh Scripts/build_app.sh
```

The packaged app bundle will be created at:

```bash
Build/MyHidBar.app
```

## Validation

Run:

```bash
zsh Scripts/validate.sh
```

Current validation covers the overlay layout algorithm that drives hidden-region placement. The full app also compiles successfully through `swift build` in the local command-line-tools environment, including the Carbon-based global shortcut integration. The primary hide/show path has also been manually verified on this machine: drag an icon into the hidden section, close preferences, and confirm the icon is actually covered when collapsed.

## Install

1. Build the app bundle with `zsh Scripts/build_app.sh`.
2. Move `Build/MyHidBar.app` into `/Applications`.
3. Launch `MyHidBar.app`.
4. If you want seamless menu bar blending, grant Screen Recording permission when prompted on first launch.
5. Keep the preferences window open the first time you configure it.
6. Hold `Command` and drag menu bar icons between the control dots:
   - by default:
     - between the single dot and the arrow: collapsible hidden section
   - with the completely hidden section enabled:
     - between the two dots: completely hidden section
     - between the right-most dot and the arrow: collapsible hidden section
7. Close preferences to re-enable hiding.
8. Optionally record a global shortcut in the preferences window to toggle the hidden section without using the menu bar arrow.
9. If you are on a notched MacBook and MyHidBar's controls are not visible, temporarily quit a few menu bar apps and drag the control dots to the far right edge of the available space before restoring the other apps.

## Development Notes

- Because this machine currently only has Command Line Tools and not full Xcode, all package commands are run with `--disable-sandbox` and a local module cache.
- The app bundle is ad-hoc signed in-place during packaging. For distribution outside local use, add proper signing and notarization.
