# pushy-sdk-ios

The official [Pushy SDK](https://pushy.me/docs/ios/get-sdk) for native iOS and macOS apps.

## macOS Support

This fork adds macOS support to the Pushy SDK. The SDK now works on both iOS and macOS platforms with the following features:

### Supported Platforms
- **iOS 8.0+** - Full support including APNs and MQTT local push connectivity (iOS 14+)
- **macOS 10.14+** - APNs support with native UserNotifications framework

### macOS Installation (Swift Package Manager)

Add the following dependency to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/meir-toptal/pushy-sdk-ios.git", branch: "feature/macos-support")
]
```

### macOS Integration

macOS integration is similar to iOS, but uses `NSApplication` and `NSApplicationDelegate`:

```swift
import Pushy

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Initialize Pushy
        let pushy = Pushy(NSApplication.shared)

        // Register for notifications
        pushy.register { error, deviceToken in
            if let error = error {
                print("Registration failed: \(error)")
                return
            }
            print("Registered with token: \(deviceToken)")
        }

        // Set notification handler
        pushy.setNotificationHandler { payload, completionHandler in
            print("Received notification: \(payload)")
            completionHandler(0) // macOS uses Int instead of UIBackgroundFetchResult
        }
    }
}
```

### Platform Differences

- **MQTT Local Push Connectivity**: iOS-only feature (requires `NEAppPushProvider`)
- **Background Fetch**: macOS doesn't have `UIBackgroundFetchResult`, uses `Int` instead
- **Notification Permissions**: Requested via System Preferences on macOS
- **Badge Updates**: Uses Dock tile badge on macOS instead of app icon badge

### Original iOS Documentation

This project contains the source code of the native SDK. For the original iOS documentation:

https://pushy.me/docs/ios/get-sdk

For the iOS demo project:

https://github.com/pushy/pushy-demo-ios

## More Information

* [Pushy](https://pushy.me/)
* [Pricing](https://pushy.me/pricing)
* [Documentation](https://pushy.me/docs)

## License

[Apache 2.0](LICENSE)
