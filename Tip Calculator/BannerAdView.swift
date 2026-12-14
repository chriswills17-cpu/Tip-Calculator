import SwiftUI
import GoogleMobileAds

/// A single anchored adaptive banner. It collapses to zero height until an ad
/// actually loads, so the layout never shows an empty box or jumps around.
struct BannerAdView: View {
    /// Google's test adaptive banner unit. Replace with your own before release.
    static let adUnitID = "ca-app-pub-3940256099942544/2435281174"

    @State private var isLoaded = false
    /// Width available to the banner, measured from the layout (not the screen).
    @State private var availableWidth: CGFloat = 0

    var body: some View {
        // Size the ad from the measured width, and use that same size for the frame,
        // so the reserved space always matches the banner exactly.
        let adSize = currentOrientationAnchoredAdaptiveBanner(width: availableWidth)
        ZStack {
            if availableWidth > 0 {
                BannerViewContainer(adSize: adSize, isLoaded: $isLoaded)
                    .frame(width: adSize.size.width, height: adSize.size.height)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: isLoaded ? adSize.size.height : 0)
        .clipped()
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { newWidth in
            availableWidth = newWidth
        }
        .accessibilityLabel("Advertisement")
    }
}

private struct BannerViewContainer: UIViewRepresentable {
    let adSize: AdSize
    @Binding var isLoaded: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isLoaded: $isLoaded)
    }

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = BannerAdView.adUnitID
        banner.delegate = context.coordinator
        context.coordinator.banner = banner
        return banner
    }

    func updateUIView(_ banner: BannerView, context: Context) {
        // Only reload when the width changes (e.g. rotation), not on every SwiftUI update.
        guard context.coordinator.loadedWidth != adSize.size.width, adSize.size.width > 0 else { return }
        context.coordinator.loadedWidth = adSize.size.width
        // The banner was created with this size; only reassign on a real change (e.g. rotation).
        if !CGSizeEqualToSize(banner.adSize.size, adSize.size) {
            banner.adSize = adSize
        }
        // The root view controller is only available once the view is in a window,
        // so defer the load to the next run loop pass.
        DispatchQueue.main.async {
            banner.rootViewController = banner.window?.rootViewController
            banner.load(Request())
        }
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        @Binding var isLoaded: Bool
        weak var banner: BannerView?
        var loadedWidth: CGFloat = 0

        init(isLoaded: Binding<Bool>) {
            _isLoaded = isLoaded
        }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            isLoaded = true
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            isLoaded = false
        }
    }
}
