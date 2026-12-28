# iPad9TapWake

Experimental project for iPad 9 (iPad12,1 / iPad12,2), iPadOS 17.7, Dopamine 3 Rootless.

## Phase 1: hardware low-power touch-wake feasibility (方案 B)

**Status: not yet proven. No tweak or package is claimed to enable Tap to Wake.**

### What must be true for方案 B

A genuine low-power touch-wake path requires all of the following:

1. The touch controller supports a low-power gesture / proximity / double-tap mode.
2. The controller can keep a wake-capable interrupt asserted while the application processor is asleep.
3. The iPad 9 board wiring and power-management configuration route that interrupt as a system wake source.
4. Apple's iPadOS 17.7 touch driver and power-management stack expose or internally configure that mode.
5. A third-party tweak can request the supported mode without fighting the system's power policy.

A normal SpringBoard tweak cannot create a hardware wake interrupt or change controller firmware capabilities. Polling from a user process is not a substitute: the process is suspended during deep sleep.

### Current public-evidence assessment

Apple's public iPad 9 specifications identify the A13 Bionic chip and Multi-Touch display, but do not identify the touch-controller part number, low-power gesture modes, or a touch wake interrupt. Apple's Tap to Wake documentation describes the feature on supported iPad models, but does not document iPad 9 as supporting it.

Therefore the key unknown is whether this model's touch controller, board and iPadOS driver expose a wake-capable low-power mode. Public specifications do not settle that question.

### On-device, read-only evidence collection

Run these over SSH / NewTerm while the device is awake, then repeat after the screen has been locked and gone dark. Connect again after waking with the top or Home button. Save both outputs and compare:

    uname -a
    sw_vers 2>/dev/null || true
    ioreg -p IOService -l -w0 > /var/mobile/awake-ioreg.txt
    grep -Ei 'touch|digitizer|multitouch|hid|i2c|spi|gpio|wake|interrupt' /var/mobile/awake-ioreg.txt | head -n 250

After the dark-screen interval, wake the iPad with a physical button and run:

    ioreg -p IOService -l -w0 > /var/mobile/after-sleep-ioreg.txt
    grep -Ei 'touch|digitizer|multitouch|hid|i2c|spi|gpio|wake|interrupt' /var/mobile/after-sleep-ioreg.txt | head -n 250
    diff -u /var/mobile/awake-ioreg.txt /var/mobile/after-sleep-ioreg.txt | head -n 300

These snapshots are clues only. IORegistry may omit private controller details, and a device disappearing or changing state does not by itself prove whether its interrupt is wake-capable. Do not change power properties or write to controller registers during this investigation.

### Decision gate

- **Evidence of a controller low-power gesture mode plus wake routing:** investigate whether the existing driver has a supported control path; do not write raw registers.
- **Controller is powered down and no wake source exists:** scheme B is not achievable by a normal tweak. Reconsider a higher-power SmartTap-style software path, with explicit battery trade-offs.
- **Evidence inconclusive:** do not claim support; gather a device sysdiagnose / relevant kernel logs and identify the exact touch-controller driver before implementation.

### Important distinction

SmartTap-style software detection and hardware low-power interrupt wake are different designs. Keeping the touch stack active can detect taps but may prevent the deepest idle state. Hardware interrupt wake could be more efficient, but only if the controller, board and driver already support it.

## Build status

No Theos tweak is included yet. The first milestone is evidence collection and driver capability identification. Building a settings UI or installable package before that would risk shipping a control that cannot wake the display.
