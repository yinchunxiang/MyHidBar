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

### Screen capture implementation uses legacy API

- The blending implementation currently uses `CGWindowListCreateImage`.
- This API is deprecated on newer macOS releases.
- A future iteration should migrate blending capture to `ScreenCaptureKit`.

### Global shortcut conflict handling is not implemented

- The shortcut recorder can save and register shortcuts.
- It does not currently detect conflicts with system shortcuts or other apps.

### Manual first-run setup is still required

- Users still need to manually drag menu bar items while the preferences window is open.
- There is no guided, multi-step onboarding flow yet beyond inline setup instructions.

### Removed-section semantics may still need refinement

- The current model supports a collapsible hidden section and an optional fully hidden section.
- Further UX refinement may be needed to fully match or intentionally diverge from Vanilla’s “completely removed” behavior.
- Users can still confuse the two sections during setup unless the dot/arrow layout is explained clearly.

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
