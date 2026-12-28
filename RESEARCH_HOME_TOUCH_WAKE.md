# Home Touch Wake Research

## Goal

On iPad 9 (A13 / iPad12,1, Home button with Touch ID), a light touch on the Home/Touch ID sensor while the display is off should wake the display and leave the device on the Lock Screen. It must not synthesize a Home-button press, bypass authentication, or unlock the device.

## Current baseline

The `main` branch remains the inert A0 scaffold. Do not change its runtime behavior as part of this research branch.

## Findings

- Apple's documented Touch ID flow on a Home-button iPad describes pressing the Home button with a registered finger to unlock. The documentation does not promise a screen-off, touch-only wake event.
- Triggr's public README documents Touch ID triggers named `Finger Rest`, `Finger Match (Lock Screen)`, and `Light Double Tap`. Its README says Finger Rest/Match run alongside unlocking, while Light Double Tap replaces Reachability. These are useful evidence that Touch ID-related events can be surfaced while the Lock Screen is active, but they do not establish that a touch event is delivered while the display is off / the device is suspended.
- Triggr's README lists a manually tested A13 Home/Touch ID device on iOS 17.5.1. This is close to, but not the same as, this project's iPadOS 17.7 target.
- The existence of a Touch ID match/rest event must not be confused with a raw capacitive contact event. A match event may require a registered finger and an authentication flow; it is not sufficient for the requested behavior.

## Feasibility question

The decisive unknown is whether iPadOS 17.7 exposes a non-authenticating Touch ID contact/rest event while the display is off, and whether that event can wake the application processor / display without simulating a mechanical Home press.

If the Touch ID subsystem only reports events after the device has already awakened, or if it does not report a non-authenticating contact while suspended, a SpringBoard tweak alone cannot reliably implement this feature. Polling from a suspended process is not a viable substitute and would risk battery drain.

## Staged research plan

1. **Static research only:** inspect public documentation and source where available. Do not hook private Touch ID services speculatively.
2. **Screen-on event validation:** if a known-safe, compatible test setup is available, verify whether Touch ID rest/match callbacks can be distinguished from the mechanical Home-button press while the Lock Screen is visible.
3. **Screen-off event validation:** determine whether the same event is delivered after the display has been off for a meaningful idle interval. Record whether the device was charging and whether the screen had fully slept.
4. **Wake path validation:** only if a genuine screen-off event exists, investigate a supported SpringBoard display-wake request that returns to the Lock Screen. Do not synthesize a Home press or invoke unlock APIs.
5. **Safety gate:** keep the feature disabled by default, add a master kill switch, and test on a recoverable setup. Do not install experimental builds on the daily-use device until a crash-free test package is verified.

## Acceptance criteria

- A light touch wakes the display without a mechanical click.
- The Lock Screen remains visible.
- No passcode or Touch ID authentication is bypassed.
- No synthetic Home press is generated.
- No continuous polling or permanent wake assertion is used.
- No Safe Mode / SpringBoard crash occurs during repeated tests.

## Current conclusion

**Not yet proven feasible on iPad 9 / iPadOS 17.7.** The Triggr project is a useful reference for Touch ID event handling and target-device coverage, but its documented triggers do not prove screen-off wake support. This branch intentionally contains research notes only; it does not claim to implement the feature.
