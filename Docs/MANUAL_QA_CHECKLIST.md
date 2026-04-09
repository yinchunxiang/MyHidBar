# Manual QA Checklist

## Scope

Use this checklist when validating a local build of `MyHidBar.app`, especially after changes to menu bar behavior, permissions, shortcuts, packaging, or onboarding.

## Pre-flight

- Build the app with `zsh Scripts/build_app.sh`.
- Move `Build/MyHidBar.app` into `/Applications`.
- Quit any previously running copy of `MyHidBar`.
- If needed, clear old permissions for `MyHidBar` from:
  - System Settings > Privacy & Security > Screen Recording
  - System Settings > Privacy & Security > Accessibility

## Install / Launch

- Launch `/Applications/MyHidBar.app` from Finder.
- Confirm the app starts without a Dock icon.
- Confirm menu bar control items appear.
- Confirm the preferences window opens on first launch.
- Confirm the app can be quit from the preferences window.

## Preferences Window

- Confirm the preferences window opens from the menu bar dots.
- Confirm the preferences window updates without layout glitches.
- Confirm toggles and sliders persist after closing and reopening the window.
- Confirm the app remains running after the preferences window closes.

## Menu Bar Placement

- Keep the preferences window open.
- Hold `Command` and drag the MyHidBar control items.
- Confirm icons can be arranged:
  - by default, between the single dot and arrow for the collapsible hidden section
  - after enabling the completely hidden section, between the two dots for the completely hidden section
- Confirm closing the preferences window re-enables hiding.

## Hidden Section Behavior

- Click the arrow when the hidden section is collapsed.
- Confirm hidden icons become visible.
- Click the arrow again.
- Confirm hidden icons collapse again.
- If auto-hide is enabled, confirm the section auto-collapses after the configured delay.
- Capture screenshot pairs before and after clicking the arrow when behavior changes during development.

## Completely Hidden Section Behavior

- Enable the completely hidden section.
- Place one or more icons in that section.
- Close the preferences window.
- Confirm those icons are not visible.
- Reopen preferences.
- Confirm those icons become visible again for configuration.

## Screen Recording / Blended Background

- With blending enabled and permission not yet granted, confirm the app requests Screen Recording access.
- Grant Screen Recording permission.
- Relaunch the app if required by macOS.
- Confirm the settings UI exposes the current background/diagnostic source.
- Disable blending in preferences.
- Confirm the overlay falls back to a visible system material instead of screenshot blending.

## Native Spacing Edge Cases

- Drag the divider dot to the correct side of the arrow and confirm hiding still works.
- Drag the divider dot to the wrong side of the arrow and confirm MyHidBar remains visible instead of disappearing.
- Relaunch the app after an invalid divider order and confirm controls remain recoverable.
- Enable the completely hidden section and repeat the same ordering checks with two dots visible.

## Launch At Login

- Move the app to `/Applications` before testing this.
- Enable `Launch at login`.
- Confirm the toggle remains enabled after relaunch.
- Log out and back in, or inspect Login Items, to confirm registration succeeded.
- Disable `Launch at login`.
- Confirm registration is removed.

## Global Shortcut

- Record a shortcut in preferences.
- Confirm the shortcut label is displayed correctly.
- Press the shortcut outside the app.
- Confirm the hidden section toggles.
- Press `Delete` in the shortcut recorder.
- Confirm the shortcut is cleared.
- Click `Use Default`.
- Confirm the default shortcut is restored.
- Try a conflicting or already-used shortcut and note actual behavior.

## Notch / Overflow Guidance

- On a notched MacBook, or with many menu bar apps running, launch MyHidBar.
- Confirm setup guidance appears when controls are truncated or not visible.
- Temporarily remove enough menu bar apps to make MyHidBar's controls visible.
- Confirm the guidance text matches the actual required recovery steps.

## Relaunch / Persistence

- Quit the app.
- Relaunch it.
- Confirm all settings persist:
  - auto-hide enabled state
  - auto-hide delay
  - removed section enabled state
  - blending enabled state
  - launch at login state
  - global shortcut

## Packaging Checks

- Confirm `Build/MyHidBar.app` exists after running `zsh Scripts/build_app.sh`.
- Run `codesign --verify --deep --strict Build/MyHidBar.app`.
- Confirm the app bundle contains:
  - `Contents/Info.plist`
  - `Contents/MacOS/MyHidBar`

## Regression Notes Template

- Build identifier:
- macOS version:
- Machine type:
- Notch present:
- Screen Recording granted:
- Launch at login tested:
- Global shortcut tested:
- Result summary:
- Issues found:
