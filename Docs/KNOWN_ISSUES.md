# Known Issues

## Environment And Tooling

### Command Line Tools only environment

- The current development machine uses Command Line Tools instead of a full Xcode installation.
- SwiftPM commands need `--disable-sandbox` plus a local module cache override.
- Native XCTest / UI test workflows are not set up in this environment.

### Limited GUI observability during automation

- The current automation environment cannot reliably inspect live GUI state after launch.
- Menu bar placement, permission prompts, and actual hotkey behavior still require manual desktop validation.

## Packaging / Launch

### `open Build/MyHidBar.app` may fail in the restricted environment

- During automated testing, `open Build/MyHidBar.app` returned LaunchServices error `kLSNoExecutableErr`.
- The app bundle still contains a valid executable and passes `codesign --verify`.
- Running the bundled executable directly under the debugger did not show an immediate startup crash.
- Treat this as an environment-specific launch issue until it is reproduced outside the restricted automation environment.

### Distribution signing is not complete

- The app bundle is only ad-hoc signed in `Scripts/build_app.sh`.
- No notarization or release-grade signing pipeline exists yet.

## Product Behavior

### Overlay-based hiding is no longer the preferred direction

- The project originally used overlay windows plus screenshot blending to simulate hidden menu bar regions.
- That approach made the main flow testable but repeatedly produced visual mismatches compared with Vanilla.
- The current preferred implementation direction is native menu bar spacing inspired by Hidden Bar / Dozer.
- Overlay-related files still exist in the codebase and should be removed or isolated once the spacing model is stable.

### Global shortcut conflict handling is not implemented

- The shortcut recorder can save and register shortcuts.
- It does not currently detect conflicts with system shortcuts or other apps.

### Manual first-run setup is still required

- Users still need to manually drag menu bar items while the preferences window is open.
- There is no guided, multi-step onboarding flow yet beyond the first-launch preferences window and permission prompt.

### Native-spacing behavior still has edge cases

- The latest implementation no longer depends on overlay rendering for the primary path.
- Divider ordering and drag placement still need repeated manual verification.
- If users drag dividers into an invalid order, MyHidBar should now stay visible, but this path still needs more testing.
- The optional completely hidden section still needs more validation under the spacing-based model.

## Testing

### Validation coverage is still narrow

- `Scripts/validate.sh` currently validates overlay layout logic only.
- Settings persistence, global shortcut serialization, and GUI interactions are not covered by automated tests yet.

### No repeatable GUI regression suite yet

- There is no UI automation, snapshot test suite, or end-to-end desktop regression harness.
- Manual QA remains the source of truth for release confidence.

## Recommended Follow-ups

1. Verify launch behavior from `/Applications` on a normal desktop session.
2. Add `ScreenCaptureKit` support for newer macOS targets.
3. Expand automated validation around settings and shortcut persistence.
4. Add shortcut conflict messaging.
5. Create a more explicit onboarding flow for notched or crowded menu bar setups.
