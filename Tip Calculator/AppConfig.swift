import Foundation

/// Values that must be set to your own before release, kept in one place.
/// (The AdMob *app* ID is the GAD_APPLICATION_ID build setting, used by Info.plist.)
enum AppConfig {
    #if DEBUG
    /// Google's test adaptive banner unit: always use test ads while developing.
    static let bannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    #else
    /// Your banner ad unit ID from AdMob.
    static let bannerAdUnitID = "ca-app-pub-4378958434083640/6459431595"
    #endif

    /// Required by App Store guideline 5.1.1: linked from the app's menu.
    /// Served from the privacy-site container (see privacy-site/README.md).
    static let privacyPolicyURL = URL(string: "https://privacy.wills-family.net/privacy/")!
}
