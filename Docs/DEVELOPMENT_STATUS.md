# Development Status

## Snapshot

- Project: `MyHidBar`
- Goal: build a native macOS utility comparable to Vanilla for hiding menu bar icons
- Current branch baseline: `main`
- Latest commit at the time of this snapshot: `6f6b58a` `Implement MyHidBar with hotkeys and notch guidance`
- Latest verified outcome after that baseline:
  - the primary hidden-section flow has been manually verified as working on the current system
  - verified path: drag a menu bar icon into the hidden section, close preferences, click the arrow, and confirm the icon is actually covered

## What Is Implemented

### Core product behavior

- Collapsible hidden menu bar section controlled by the right-side arrow item.
- Optional fully hidden section that is only revealed while the preferences window remains open.
- Auto-hide delay after the hidden section is expanded.
- Screen-capture-based menu bar background blending, with a fallback material-backed overlay when permission is missing.
- Launch-at-login integration through `SMAppService`.
- Global shortcut recording and Carbon hotkey registration for toggling the hidden section.
- Notch-aware and overflow-aware setup guidance in the preferences window.

### App structure

- `Sources/HidBarCore`
  Stable core layer for settings, overlay geometry, permissions, launch-at-login, and shortcut modeling.
- `Sources/HidBarUI`
  UI/application layer for status items, overlay windows, diagnostics, hotkey registration, preferences, and app coordination.
- `Sources/MyHidBar`
  Thin executable entry point.
- `Scripts`
  Local build and validation scripts adapted to the current command-line-tools environment.

## Key Files

### App coordination

- `Sources/HidBarUI/AppCoordinator.swift`
  Central orchestration for startup, preferences, auto-hide, permission refresh, launch-at-login sync, diagnostics updates, and global shortcut hookup.

### Menu bar behavior

- `Sources/HidBarUI/MenuBarController.swift`
  Creates and updates the menu bar controls, computes status-item frames, and drives the overlay rendering.
- `Sources/HidBarCore/OverlayLayout.swift`
  Computes hidden and removed overlay regions from status item frames.
- `Sources/HidBarUI/OverlayWindowController.swift`
  Owns the borderless overlay windows that visually cover hidden sections.

### Settings and persistence

- `Sources/HidBarCore/SettingsStore.swift`
  Persisted settings for login, removed section, auto-hide, screen-capture blending, and the toggle shortcut.

### Global shortcut

- `Sources/HidBarCore/GlobalShortcut.swift`
  Shortcut model, modifier translation, and display formatting.
- `Sources/HidBarUI/GlobalHotKeyManager.swift`
  Carbon hotkey registration and dispatch to the app coordinator.
- `Sources/HidBarUI/ShortcutRecorderField.swift`
  Native shortcut recorder control embedded into SwiftUI preferences.

### Notch and diagnostics

- `Sources/HidBarUI/ScreenDetection.swift`
  Detects notch-style displays by checking `auxiliaryTopLeftArea` / `auxiliaryTopRightArea`.
- `Sources/HidBarUI/MenuBarDiagnostics.swift`
  Carries menu bar visibility diagnostics into the preferences UI.
- `Sources/HidBarUI/PreferencesView.swift`
  Shows setup guidance when menu bar controls are truncated or when a notched display is detected.

### Packaging and validation

- `Scripts/build_app.sh`
  Builds release output with SwiftPM, assembles `Build/MyHidBar.app`, and ad-hoc signs the bundle.
- `Scripts/validate.sh`
  Compiles and runs a lightweight validation binary for core overlay layout logic.
- `Scripts/ValidationMain.swift`
  Validation entrypoint used by `validate.sh`.

## Current Validation Status

### Verified

- `swift build --disable-sandbox --scratch-path .build-local` passes in the current environment.
- `zsh Scripts/build_app.sh` passes and produces `Build/MyHidBar.app`.
- `zsh Scripts/validate.sh` passes.
- `codesign --verify --deep --strict Build/MyHidBar.app` passes.
- Direct executable startup under the debugger reaches the run loop instead of immediately crashing.
- Manual GUI verification confirmed the primary hide/show path now works:
  - arrow state toggles correctly
  - the hidden-section overlay appears between the dot and the arrow
  - icons placed in that section are actually covered by the overlay

### Recently fixed

- Menu bar control order was incorrect and placed the arrow on the wrong side.
- The fallback overlay was too subtle when screen recording permission was unavailable.
- The overlay window level was too low to reliably cover menu bar icons.
- Preferences behavior and instructions were clarified so users understand hiding is paused while configuration is open.

### Validation scope today

- Overlay geometry logic is explicitly validated.
- Full app compilation validates integration of AppKit, SwiftUI, Carbon hotkeys, launch-at-login, and packaging.
- GUI behavior still needs manual desktop-level smoke testing for:
  - first-launch flow
  - screen recording permission prompt
  - removed section behavior
  - real global shortcut behavior
  - notch/overflow guidance on a notched MacBook

## Known Constraints And Risks

### Environment constraints

- This machine currently has Command Line Tools, not a full Xcode installation.
- SwiftPM commands must be run with `--disable-sandbox` and a local module cache.
- Sandboxed automation cannot reliably inspect the live GUI process state after launch.

### Packaging / launch caveat

- In the restricted environment used during development, `open Build/MyHidBar.app` returned a LaunchServices `kLSNoExecutableErr`.
- The bundle does contain a valid Mach-O executable and passes `codesign --verify`.
- Running the bundled binary directly under the debugger did not show an immediate crash.
- Most likely interpretation: this is an environment-specific LaunchServices limitation during sandboxed automation, not a missing binary in the app bundle.
- Recommended real-world launch path: move `Build/MyHidBar.app` into `/Applications` and launch it from Finder.

### Product gaps versus Vanilla / future work

- No dedicated update mechanism.
- No license / Pro feature model.
- No persistent “completely removed but only visible in preferences” refinement beyond the current hidden/removed section model.
- No global shortcut conflict detection.
- No onboarding wizard beyond inline guidance in preferences.
- No notarization or distribution signing.
- No automated GUI tests.

## Recommended Next Iterations

### Highest value

1. Perform a real manual smoke test from `/Applications` and record exact behavior for:
   - screen recording permission flow
   - status item placement
   - hide/show behavior
   - removed section behavior
   - auto-hide timing
   - global shortcut
2. If LaunchServices still rejects the app outside the sandbox, inspect bundle metadata, app translocation behavior, and whether a full Xcode-built app bundle differs from the shell-assembled bundle.
3. Add a focused QA checklist document for repeated manual regression testing.

### Product improvements

1. Add clearer visual distinction between “collapsed hidden” and “completely removed” behaviors.
2. Add keyboard shortcut conflict messaging and validation.
3. Add first-run onboarding steps instead of only inline guidance.
4. Add menu bar context menu actions for refresh, permissions, and opening preferences.
5. Replace deprecated screenshot APIs with a ScreenCaptureKit-backed implementation when targeting newer macOS versions more aggressively.

### Engineering improvements

1. Add more validation coverage around settings persistence and shortcut serialization.
2. Add a small abstraction seam around hotkey registration for easier testing.
3. Split build/package concerns further if distribution, notarization, or CI are added.
4. If full Xcode becomes available, add proper unit/UI test targets and verify the packaged app with native app bundle tooling.

## How To Resume Work

1. Start from commit `6f6b58a`.
2. Read `README.md` for build/install usage.
3. Read `Docs/IMPLEMENTATION_PLAN.md` for the original execution plan.
4. Use this document to understand current status, risks, and recommended next steps.
5. Rebuild locally with:

```bash
zsh Scripts/build_app.sh
```

6. Re-run validation with:

```bash
zsh Scripts/validate.sh
```

7. For the next iteration, prefer keeping changes modular:
   - `HidBarCore` for stable logic and persistence
   - `HidBarUI` for macOS framework integration and UI behavior

## Suggested Future Docs

- `Docs/MANUAL_QA_CHECKLIST.md`
- `Docs/KNOWN_ISSUES.md`
- `Docs/RELEASE_PROCESS.md`
