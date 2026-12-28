#import <Foundation/Foundation.h>

// Phase A0: inert runtime scaffold.
// Deliberately contains no SpringBoard hooks, touch monitoring, power assertions,
// private API calls, or wake actions. This allows CI/package validation without
// risking a SpringBoard crash or a respring loop on the target iPad.

%ctor {
    @autoreleasepool {
        NSLog(@"[iPad9TapWake] A0 scaffold loaded; gesture monitoring is not enabled.");
    }
}
