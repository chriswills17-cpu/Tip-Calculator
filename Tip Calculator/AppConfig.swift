import Foundation

/// Values that must be set to your own before release, kept in one place.
/// (The AdMob *app* ID is the GAD_APPLICATION_ID build setting, used by Info.plist.)
enum AppConfig {
    #if DEBUG
    /// Google's test adaptive banner unit: always use test ads while developing.
    static let bannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    #else
    /// Your real banner ad unit ID from AdMob.
    static let bannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    // Delete this line once the release values below and GAD_APPLICATION_ID[config=Release] are set.
    #warning("Release still uses Google's test AdMob IDs and a placeholder privacy policy URL. Update AppConfig.swift and the GAD_APPLICATION_ID build setting.")
    #endif

    /// Required by App Store guideline 5.1.1: linked from the app's menu.
    static let privacyPolicyURL = URL(string: "https://example.com/privacy")!
}
