# Current Baseline

## Purpose

This document captures the latest real development baseline after the iterative Vanilla-alignment work completed in April 2026. It is meant to be the fastest entry point for the next iteration.

## Current Product State

- App name: `MyHidBar`
- Target platform: macOS 13+
- Primary goal: match Vanilla-style menu bar hiding behavior as closely as possible with a native macOS implementation
- Current packaging output: `Build/MyHidBar.app`
- Real install path used during testing: `/Applications/MyHidBar.app`

## Most Important Conclusion

The project has gone through two distinct implementation strategies:

1. Overlay-based hiding
   - Create an overlay window over the hidden region.
   - Try to blend it with the menu bar using captured screenshots.
   - This made the core hide/show flow work, but the collapsed area still looked like a visible dark block instead of Vanilla's seamless native result.

2. Native menu bar spacing
   - Inspired by open-source apps such as Hidden Bar and Dozer.
   - Use large `NSStatusItem.length` values to push hidden menu bar items out of the visible area instead of drawing an overlay over them.
   - This is now the primary implementation direction because it is much closer to how successful open-source menu bar hiders actually behave.

Current conclusion: the native spacing approach is the correct long-term direction for matching Vanilla. The overlay/screenshot path should be treated as an experiment that helped validate the hidden-region model, but it is no longer the preferred core implementation.

## External References That Informed The Current Direction

- Hidden Bar
  - <https://github.com/dwarvesf/hidden>
  - Key file: `hidden/Features/StatusBar/StatusBarController.swift`
- Open Dozer
  - <https://github.com/micahstubbs/open-dozer>
  - Key file: `Dozer/Objects/DozerStatusItem.swift`

Key takeaway from both: they do not rely on screenshot overlays for the main hide/show effect. They primarily use very large menu bar item lengths to collapse part of the menu bar.

## Current Implementation Shape

### Main coordination

- `Sources/HidBarUI/AppCoordinator.swift`
  - App startup
  - Preferences window lifecycle
  - launch-at-login sync
  - screen recording permission request
  - global shortcut hookup

### Menu bar behavior

- `Sources/HidBarUI/MenuBarController.swift`
  - Creates the control items
  - Handles collapse/expand state
  - Applies large-width spacing for hidden sections
  - Protects against invalid divider ordering so MyHidBar does not disappear when the user drags controls into a bad order

### Preferences UI

- `Sources/HidBarUI/PreferencesView.swift`
  - Now scrollable
  - Shows setup guidance and diagnostics
  - Includes a visible `Hidden background source` status
  - Includes a button to open macOS Screen Recording settings

- `Sources/HidBarUI/PreferencesWindowController.swift`
  - Increased default window size
  - Added a minimum size

### Supporting components

- `Sources/HidBarCore/SettingsStore.swift`
  - Persists login, hidden-section, auto-hide, screenshot background, and shortcut settings
- `Sources/HidBarUI/MenuBarDiagnostics.swift`
  - Carries current diagnostics into the settings UI
- `Sources/HidBarUI/StatusItemFrameReader.swift`
  - Reads live menu bar item frames

## What Has Been Verified

- `zsh Scripts/validate.sh` passes
- `zsh Scripts/build_app.sh` passes
- `codesign --verify --deep --strict Build/MyHidBar.app` passes
- The app bundle can be copied to `/Applications/MyHidBar.app`
- The app launches as a menu bar utility without a Dock icon
- Screen Recording permission can be requested successfully
- The preferences window can now scroll and exposes the full settings UI
- The hidden flow works at a functional level: arrow click changes state and menu bar items can be hidden/revealed

## What Was Fixed During This Iteration

- Fixed incorrect control ordering that previously put the arrow on the wrong side
- Fixed the preferences window so it no longer truncates the lower sections
- Added a one-click jump to macOS Screen Recording settings
- Added diagnostics to show whether the app is using a real menu bar background path or a fallback path
- Switched the main implementation direction from overlay-based hiding to native menu bar spacing
- Added ordering guards so dragging the divider dots into an invalid order should no longer make MyHidBar disappear completely
- Corrected the arrow symbol direction to match the current collapse/expand semantics

## Current Known Product Gaps

- The native spacing implementation still needs more behavioral polish to fully match Vanilla
- The exact collapse direction and divider semantics still need repeated manual testing after drag-reordering
- The optional completely hidden section needs more careful validation under the new spacing-based model
- Some UI diagnostics still reference the old screenshot-based path and should be simplified once the spacing approach is fully stable
- There is still no automatic GUI regression test harness
- There is still no updater, licensing, notarization, or release-grade signing pipeline

## Current Known Engineering Gaps

- The repo still contains code from the older overlay-based approach
- `MenuBarController.swift` currently carries the most iteration pressure and should be refactored once the spacing model is stable
- Validation coverage is still mostly compile-time plus manual desktop QA
- Current environment still uses Command Line Tools rather than full Xcode

## Recommended Next Steps

1. Continue manual QA only on the spacing-based implementation
   - Ignore visual overlay tuning unless the spacing approach is abandoned
2. Validate these exact cases:
   - default single-dot setup
   - optional completely hidden section
   - drag dot to the wrong side of the arrow
   - expand/collapse after relaunch
   - auto-hide after reveal
3. Simplify or remove the old overlay-specific code path once the spacing model is confirmed stable
4. Refactor `MenuBarController.swift` into smaller responsibilities:
   - status item creation
   - ordering validation
   - collapse-length policy
   - diagnostics publishing
5. Only revisit `ScreenCaptureKit` if the project intentionally returns to an overlay-based visual model

## Resume Checklist

1. Read this file first
2. Read `Docs/DEVELOPMENT_STATUS.md`
3. Build with:

```bash
zsh Scripts/build_app.sh
```

4. Install by replacing:

```bash
/Applications/MyHidBar.app
```

5. Test in a real desktop session, not just by reading code
6. Use screenshot pairs to compare:
   - before clicking the arrow
   - after clicking the arrow

## Suggested Next Commit Theme

If the next iteration continues from this baseline, the cleanest commit theme is:

- `Refine native menu bar spacing behavior`
