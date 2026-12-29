#  Abandoned(❁´◡`❁)
# iPad9TapWake

Experimental rootless jailbreak tweak project for iPad 9 (iPad12,1 / iPad12,2), iPadOS 17.7, Dopamine 3 / ElleKit.

## Selected approach: Scheme A — SmartTap-style software touch detection

The project is switching from the unproven hardware low-power interrupt path (Scheme B) to a SmartTap-style software approach.

### Intended behavior

- Detect a deliberate double tap while the display is off.
- Wake the display through the system's supported/private wake path, without attempting to unlock the device or bypass passcode.
- Provide a master enable switch and conservative power-saving controls.
- Keep the initial implementation limited to double-tap-to-wake. No swipe gestures, app launching, unlock actions, or unrelated features.

### Important power trade-off

SmartTap X's published description says it uses the digitizer while the display is off and prevents idle sleep for a configured period. This is not equivalent to a hardware low-power wake interrupt and can increase standby battery use.

Reference: https://limneos.net/smarttapx/ (published compatibility: iOS 11.0–14.8).

The iPad 9 / iPadOS 17.7 combination is outside that published compatibility range. The old tweak's implementation must not be assumed to work on this device or copied blindly.

### Power-saving design goals

1. Default to disabled after installation until the user enables it.
2. Provide an immediate master kill switch.
3. Support an inactivity timeout so touch monitoring is not kept active indefinitely.
4. Provide a charging-only mode and optional scheduled active hours if they can be implemented reliably.
5. Avoid keeping the display illuminated; do not claim zero battery impact.
6. If the required touch path cannot remain available safely on iPadOS 17.7, fail closed (feature off) rather than repeatedly crashing SpringBoard or causing a respring loop.

### Compatibility and safety constraints

- Target: iPad 9, iPadOS 17.7, Dopamine 3 Rootless, ElleKit.
- The package must use rootless paths and correct arm64/arm64e-compatible build settings as required by the target toolchain.
- Do not assume SmartTap X supports iOS 17.7; its published support ends at iOS 14.8.
- Do not write raw touch-controller registers, patch firmware, or change undocumented power properties.
- Do not attempt to unlock the device. A detected gesture may only request display wake; normal passcode / authentication remains in force.
- Any SpringBoard hook must be guarded, minimal, and removable. Test with a kill switch before enabling background monitoring.

## Implementation milestones

### A0 — Project skeleton
Create a minimal Theos rootless project, package metadata, preference pane, and a default-off switch. No touch monitoring in this milestone.

### A1 — Runtime and compatibility investigation
Identify safe, supported-in-context iPadOS 17.7 touch event and display wake interfaces. Verify which process remains available during screen-off / idle states. Do not infer sleep behavior from an awake IORegistry snapshot.

### A2 — Foreground gesture prototype
Validate double-tap recognition while the device is awake and screen is active. This is only gesture logic validation, not tap-to-wake.

### A3 — Screen-off monitoring experiment
Only after A1 identifies a viable path, test screen-off digitizer monitoring with a short timeout and a kill switch. Measure standby behavior and confirm no SpringBoard crash/respring loop.

### A4 — Rootless package and staged test
Build a rootless package, install only after a recovery path is ready, and test with the feature disabled by default. Do not distribute as working until screen-off wake is verified on the target iPad.

## Current status

- Scheme A selected.
- A0 rootless Theos scaffold and GitHub Actions build workflow have been added.
- Linux CI uses the official Theos installer and its Linux iOS toolchain; it no longer uses the third-party `beerpiss/theos-action`.
- The A0 runtime is intentionally inert: it has no touch monitoring, SpringBoard hooks, power assertions, private API calls, or wake actions.
- The scaffold is intended only to validate packaging and CI. It is not a working Tap to Wake tweak.
- CI execution and a successful `.deb` build have not yet been verified.
- No claim is made that software touch detection is currently possible on this iPadOS build.
- Earlier broad `ioreg` commands were terminated by the device; this does not establish whether the touch controller supports the required behavior.

## Why this is staged

A SpringBoard tweak cannot receive touch events if the digitizer and relevant event path are fully powered down. A user-space polling loop is not a reliable solution during deep idle because the process may be suspended. The implementation must first establish a real event path and a safe wake request before enabling screen-off monitoring.
