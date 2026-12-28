#import <Foundation/Foundation.h>

// Diagnostic-only experiment.
// This hooks the same biometric observer callback identified in public Triggr
// source. It records selected event IDs only; it does NOT request display wake,
// synthesize a Home press, unlock the device, poll, or change authentication.

%hook SBUIBiometricResource

- (void)_notifyObserversOfEvent:(unsigned long long)event {
    %orig;

    // Public Triggr source associates these IDs with Touch ID contact/result
    // notifications. Actual delivery while the display is off is still unknown.
    if (event == 1 || event == 6 || event == 4 || event == 2 || event == 10) {
        NSTimeInterval timestamp = [[NSDate date] timeIntervalSince1970];
        NSLog(@"[iPad9TapWake-DIAG] biometric_event=%llu unix_time=%.3f",
              event, timestamp);
    }
}

%end

%ctor {
    @autoreleasepool {
        NSLog(@"[iPad9TapWake-DIAG] event logger loaded; no wake action enabled.");
    }
}
