# Implementation Plan

## Goal

Build a native macOS utility comparable to Vanilla that can hide menu bar icons, run as a menu bar accessory app, and be installable on the current machine.

## Architecture Plan

1. Use a native Swift stack instead of Electron or cross-platform UI.
2. Split the project into:
   - `HidBarCore` for settings, geometry, permissions, and startup helpers
   - `HidBarUI` for status items, overlay windows, preferences, and app coordination
   - `MyHidBar` as the thin executable entry point
3. Package the final binary into a standalone `.app` bundle from the repository itself.
4. Add reproducible validation and build scripts so the project can be rebuilt without manual IDE setup.

## Execution Steps

1. Inspect the reference product and confirm the hiding model.
2. Verify the local macOS toolchain and repository state.
3. Scaffold a Swift Package with modular targets.
4. Implement persisted settings and overlay layout calculation.
5. Implement native menu bar controls and overlay windows.
6. Implement SwiftUI preferences and app coordination.
7. Add auto-hide, launch-at-login, and global shortcut integration.
8. Add notch-aware placement diagnostics and onboarding guidance.
9. Add packaging and validation scripts.
10. Build the app bundle locally.
11. Run validation against the core hiding logic and confirm the app compiles end to end.

## Validation Strategy

- Compile the full app with SwiftPM.
- Run `Scripts/validate.sh` to verify hidden-region geometry.
- Build and link the Carbon hotkey integration as part of the full app compilation.
- Package the release `.app` bundle with `Scripts/build_app.sh`.
- Manual smoke launch remains the final step for menu bar behavior because the host environment requires GUI approval for opening desktop apps.
