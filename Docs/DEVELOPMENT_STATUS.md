# Development Status

## Snapshot

- Project: `MyHidBar`
- Goal: build a native macOS utility comparable to Vanilla for hiding menu bar icons
- Current branch baseline: `main`
- Latest committed baseline in git history: `8b523fe` `Stabilize primary menu bar hide flow`
- Current working tree status:
  - includes a substantial uncommitted refactor from overlay-based hiding toward native menu bar spacing
  - includes iterative preferences-window fixes, diagnostics additions, and menu bar ordering safeguards
- Latest verified outcome after that baseline:
  - the primary hidden-section flow has been manually verified as working on the current system
  - the current preferred implementation direction is now native menu bar spacing rather than screenshot overlay hiding
  - verified path: drag a menu bar icon into the hidden section, close preferences, click the arrow, and confirm the icon is hidden/revealed

## What Is Implemented

### Core product behavior

- Collapsible hidden menu bar section controlled by the right-side arrow item.
- Vanilla-style collapsible hidden section enabled by default.
- Optional completely hidden section that is only revealed while the preferences window remains open.
- Auto-hide delay after the hidden section is expanded.
- Screen Recording permission request flow and diagnostics for background-source status.
- Launch-at-login integration through `SMAppService`.
- Global shortcut recording and Carbon hotkey registration for toggling the hidden section.
- Notch-aware and overflow-aware setup guidance in the preferences window.
- Scrollable preferences window that exposes the full settings surface.
- Native menu bar spacing refactor inspired by Hidden Bar / Dozer for the main hide/show path.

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
  Creates and updates the menu bar controls, validates ordering, and currently drives the native-spacing hide/show behavior.
- `Sources/HidBarUI/StatusItemFrameReader.swift`
  Reads live screen frames for the menu bar controls so ordering and visibility can be validated at runtime.
- `Sources/HidBarUI/OverlayWindowController.swift`
  Legacy overlay-based hiding support from the earlier implementation path; no longer the preferred core strategy.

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
  Carries menu bar visibility and background-source diagnostics into the preferences UI.
- `Sources/HidBarUI/PreferencesView.swift`
  Shows setup guidance when menu bar controls are truncated or when a notched display is detected, and now includes the full scrollable preferences content.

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
- `/Applications/MyHidBar.app` is the real-world test target used during current manual QA.
- Screen Recording permission can be requested successfully and appears in the settings UI flow.
- Manual GUI verification confirmed:
  - arrow state toggles correctly
  - the preferences window is scrollable and exposes the `Appearance` section
  - native menu bar spacing is now the preferred implementation path for hiding rather than overlay covering

### Recently fixed

- Menu bar control order was incorrect and placed the arrow on the wrong side.
- Preferences behavior and instructions were clarified so users understand hiding is paused while configuration is open.
- The default configuration now follows Vanilla's simpler one-dot setup path unless the completely hidden section is explicitly enabled.
- The preferences window was too short and clipped the lower settings sections.
- The app now exposes a direct path to macOS Screen Recording settings.
- The implementation direction was shifted after comparing behavior against open-source references such as Hidden Bar and Dozer.
- Ordering guards were added so invalid divider placement should not make MyHidBar disappear completely.

### Validation scope today

- Overlay geometry logic is still explicitly validated, even though the preferred hide/show direction is now native spacing.
- Full app compilation validates integration of AppKit, SwiftUI, Carbon hotkeys, launch-at-login, and packaging.
- GUI behavior still needs manual desktop-level smoke testing for:
  - divider ordering after drag-and-drop
  - removed section behavior under the spacing model
  - real global shortcut behavior
  - notch/overflow guidance on a notched MacBook
  - collapse direction and section semantics after repeated rearrangement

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
- No dedicated desktop-icon toggle like Vanilla advertises.
- No global shortcut conflict detection.
- No full onboarding wizard beyond the first-launch preferences window and permission prompt.
- No notarization or distribution signing.
- No automated GUI tests.
- Native-spacing behavior still needs more refinement to fully match Vanilla in edge cases.

## Recommended Next Iterations

### Highest value

1. Continue manual smoke testing only against `/Applications/MyHidBar.app`.
2. Validate all drag-order edge cases for the native-spacing model:
   - dot left of arrow
   - dot right of arrow
   - optional completely hidden section enabled
   - relaunch after a bad drag order
3. Keep extending the manual QA checklist with screenshot-pair evidence for before/after arrow-click behavior.

### Product improvements

1. Refine the native-spacing behavior until it matches Vanilla's collapse direction and boundary semantics more closely.
2. Add keyboard shortcut conflict messaging and validation.
3. Add a more guided first-run flow for permissions, placement, and removed-section setup.
4. Add menu bar context menu actions for refresh, permissions, and opening preferences.
5. Remove or isolate the no-longer-primary overlay-based path once the spacing model is stable.

### Engineering improvements

1. Add more validation coverage around settings persistence and shortcut serialization.
2. Add a small abstraction seam around hotkey registration for easier testing.
3. Split build/package concerns further if distribution, notarization, or CI are added.
4. If full Xcode becomes available, add proper unit/UI test targets and verify the packaged app with native app bundle tooling.

## How To Resume Work

1. Start from commit `8b523fe`.
2. Read `README.md` for build/install usage.
3. Read `Docs/IMPLEMENTATION_PLAN.md` for the original execution plan.
4. Use this document to understand current status, risks, and recommended next steps.
5. Read `Docs/CURRENT_BASELINE.md` for the latest architectural direction and open-source reference notes.
6. Rebuild locally with:

```bash
zsh Scripts/build_app.sh
```

7. Re-run validation with:

```bash
zsh Scripts/validate.sh
```

8. For the next iteration, prefer keeping changes modular:
   - `HidBarCore` for stable logic and persistence
   - `HidBarUI` for macOS framework integration and UI behavior

## Suggested Future Docs

- `Docs/RELEASE_PROCESS.md`
