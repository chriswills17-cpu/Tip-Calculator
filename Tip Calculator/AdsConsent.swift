import Foundation
import GoogleMobileAds
import UserMessagingPlatform

/// Gathers ad consent (Google's consent form, shown only where the law requires it,
/// e.g. the EEA and UK) before the Mobile Ads SDK is started or any ad is requested.
@Observable
final class AdsConsent {
    static let shared = AdsConsent()

    /// True once consent allows ads; the banner is only shown after this.
    private(set) var canRequestAds = false
    /// True when the user must be able to change their choice later (shown in the menu).
    private(set) var isPrivacyOptionsRequired = false

    private var didStartAds = false

    private init() {}

    /// Call once when the UI is on screen: the consent form needs a window to present in.
    func gatherConsent() async {
        // Consent given in an earlier session allows ads to start right away.
        refresh()
        do {
            try await ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters())
            try await ConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
            // Offline or form unavailable: keep whatever consent was stored before.
        }
        refresh()
    }

    /// Lets the user review or change their consent choice.
    func presentPrivacyOptions() async {
        try? await ConsentForm.presentPrivacyOptionsForm(from: nil)
        refresh()
    }

    private func refresh() {
        let info = ConsentInformation.shared
        isPrivacyOptionsRequired = info.privacyOptionsRequirementStatus == .required
        guard info.canRequestAds else { return }
        if !didStartAds {
            didStartAds = true
            MobileAds.shared.start(completionHandler: nil)
        }
        canRequestAds = true
    }
}
