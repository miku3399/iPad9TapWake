# Home Touch Wake Research

## Goal

On iPad 9 (A13 / iPad12,1, Home button with Touch ID), a light touch on the Home/Touch ID sensor while the display is off should wake the display and leave the device on the Lock Screen. It must not synthesize a mechanical Home-button press, bypass authentication, or unlock the device.

## Current baseline

The `main` branch remains the inert A0 scaffold. This research branch does not change its runtime behavior.

## Findings

### Triggr source-code inspection

The public Triggr 1.x source contains two distinct Touch ID paths in `Tweak/Tweak.x`:

- Around lines 1341–1350, it hooks `performDoubleTapUpActions`. Its own comment says this is a light double tap on the Touch ID sensor, without a click, and that iOS 16.7 was verified. The method is the system's Reachability-related double-tap action; it is not documented as a screen-off wake callback.
- Around lines 1817–1836, it hooks `SBUIBiometricResource -_notifyObserversOfEvent:`. The source comments identify event values 1/6 as finger-down/rest, 4 as a match, and 2/10 as no-match. It only processes these events when the corresponding trigger is assigned. This is a biometric observer event path, not proof that the sensor reports a finger contact while the device is asleep.
- The inspected Touch ID methods do not themselves request display wake. No screen-off Touch ID wake implementation was found in these inspected sections.
- The source has separate lock-button/backlight handling. That is a physical button wake path and must not be mistaken for a Touch ID touch-only wake path.

Source: https://github.com/Jond-ie/triggr/blob/main/Tweak/Tweak.x

### Latest upstream documentation check (2026-12-28)

- Triggr's current public documentation still describes `Finger Rest` and `Finger Match (Lock Screen)` as Touch ID events that run alongside the normal unlock flow.
- Its dark-screen wake note is specifically about a lock/side-button press that begins while the screen is dark. It does not say that a Touch ID finger-rest event wakes the display.
- The current Triggr project site says triggers are inactive unless assigned and describes the design as having no polling. This is consistent with an event-driven design, but it does not establish that a biometric rest event is delivered during device sleep.
- A targeted search of the public Triggr issue tracker for screen-off / display-off / wake discussion returned no matching issues. This is only an absence of a public issue result, not evidence that the feature is impossible.

References:
- https://github.com/Jond-ie/triggr
- https://jond-ie.github.io/repo/triggr/
- https://github.com/Jond-ie/libtriggr

### Hardware / version coverage

- Triggr's public README documents Touch ID triggers named `Finger Rest`, `Finger Match (Lock Screen)`, and `Light Double Tap`.
- The README's tested-device table includes an A13 Home/Touch ID iPhone SE (2nd generation) on iOS 17.5.1. It does **not** identify that test device as an iPad 9. This is useful nearby evidence, not direct validation of iPad12,1 / iPadOS 17.7.
- Triggr 2.x is closed source; its 1.x source is GPL-3.0. Its source is useful for understanding the event path, but we should not copy its code into this project without checking license obligations and compatibility.
- Apple's documented Touch ID flow does not promise a screen-off, touch-only wake event.

## Feasibility question

The decisive unknown is whether iPadOS 17.7 exposes a non-authenticating Touch ID contact/rest event while the display is fully off, and whether the relevant hardware / system can wake the display from that event without simulating a mechanical Home press.

If Touch ID reports the event only after the device has already awakened, or does not report non-authenticating contact while suspended, a SpringBoard tweak alone cannot reliably implement this feature. Polling from a suspended process is not a viable substitute and would risk battery drain.

## Staged research plan

1. **Static research:** inspect public source and documented behavior. Do not hook private Touch ID services speculatively.
2. **Screen-on event validation:** on a compatible test setup, establish whether Finger Rest can be distinguished from a mechanical Home press while the Lock Screen is visible.
3. **Screen-off event validation:** determine whether a real Finger Rest callback occurs after the display has been off long enough to enter its normal idle state. Distinguish a display-off state from a device that has merely dimmed.
4. **Wake-path validation:** only if a genuine screen-off event exists, investigate a supported SpringBoard display-wake request that returns to the Lock Screen. Do not synthesize a Home press or invoke unlock APIs.
5. **Safety gate:** keep any experimental feature disabled by default, provide a master kill switch, and test on a recoverable setup. Do not install an experimental build on the daily-use iPad until a crash-free test package is verified.

## Acceptance criteria

- A light touch wakes the display without a mechanical click.
- The Lock Screen remains visible.
- No passcode or Touch ID authentication is bypassed.
- No synthetic Home press is generated.
- No continuous polling or permanent wake assertion is used.
- No Safe Mode / SpringBoard crash occurs during repeated tests.

## Current conclusion

**Not yet proven feasible on iPad 9 / iPadOS 17.7.** Triggr provides a concrete, publicly inspectable Touch ID event reference, but its documented implementation does not establish screen-off wake support. The next meaningful experiment is to validate whether the Finger Rest event is delivered while the display is fully off; without that event, adding a display-wake call would be premature. This branch contains research notes only and does not claim to implement the feature.
