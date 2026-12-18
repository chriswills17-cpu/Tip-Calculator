import SwiftUI
import GoogleMobileAds

/// A single anchored adaptive banner. It collapses to zero height until an ad
/// actually loads, so the layout never shows an empty box or jumps around.
struct BannerAdView: View {
    /// Hides the banner without discarding the loaded ad.
    var isCollapsed = false

    @State private var isLoaded = false
    /// Width available to the banner, measured from the layout (not the screen).
    @State private var availableWidth: CGFloat = 0

    private var isShown: Bool { isLoaded && !isCollapsed }

    var body: some View {
        // Size the ad from the measured width, and use that same size for the frame,
        // so the reserved space always matches the banner exactly.
        let adSize = currentOrientationAnchoredAdaptiveBanner(width: availableWidth)
        ZStack {
            if availableWidth > 0 {
                BannerViewContainer(adSize: adSize, isLoaded: $isLoaded)
                    .frame(width: adSize.size.width, height: adSize.size.height)
                    // A new width (e.g. rotation) gets a brand-new banner. Assigning
                    // adSize to an existing BannerView is unreliable in this SDK: it can
                    // come back at a different size (e.g. doubled) and render too wide
                    // or fail with "Ad size will not fit on screen".
                    .id(adSize.size.width)
            }
        }
        // minWidth: 0 makes this take exactly the offered width, so the banner
        // can never widen the container it is measured from.
        .frame(minWidth: 0, maxWidth: .infinity)
        .frame(height: isShown ? adSize.size.height : 0)
        .clipped()
        // A quiet band of its own, set apart by a hairline, so the ad reads as
        // separate from the calculator. It has no padding or divider until an ad loads.
        .padding(.vertical, isShown ? 6 : 0)
        // The background also fills the safe area, so content can't show around the ad.
        .background(isShown ? AnyShapeStyle(.bar) : AnyShapeStyle(.clear))
        .overlay(alignment: .top) {
            if isShown { Divider() }
        }
        .animation(.easeOut(duration: 0.25), value: isShown)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { newWidth in
            guard newWidth != availableWidth else { return }
            // Collapse while the replacement banner loads.
            isLoaded = false
            availableWidth = newWidth
        }
    }
}

private struct BannerViewContainer: UIViewRepresentable {
    let adSize: AdSize
    @Binding var isLoaded: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isLoaded: $isLoaded)
    }

    func makeUIView(context: Context) -> BannerView {
        // The size is fixed at creation; a width change recreates this view (see .id above).
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = AppConfig.bannerAdUnitID
        banner.delegate = context.coordinator
        return banner
    }

    func updateUIView(_ banner: BannerView, context: Context) {
        // Load once per banner, not on every SwiftUI update.
        guard !context.coordinator.didRequestLoad else { return }
        context.coordinator.didRequestLoad = true
        // The root view controller is only available once the view is in a window,
        // so defer the load to the next run loop pass.
        DispatchQueue.main.async {
            banner.rootViewController = banner.window?.rootViewController
            banner.load(Request())
        }
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        @Binding var isLoaded: Bool
        var didRequestLoad = false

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
