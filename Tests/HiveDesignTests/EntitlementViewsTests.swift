#if canImport(UIKit)
import HiveEntitlements
import SwiftUI
import Testing
import UIKit
@testable import HiveDesign

/// The paid add-on views (Hive build plan 2026-12-05, build 2).
@MainActor
struct EntitlementViewsTests {
    static let features = [HivePaywallFeature(id: "a", systemImage: "waveform", title: "Beat-matched cuts")]

    @Test func viewsBuild() {
        let _: any View = HivePaywallHeader(title: "HiveStudio", subtitle: "Make posts", features: Self.features)
        let _: any View = HivePaywallSheet(.studio, subtitle: "Make posts", features: Self.features)
        let _: any View = HiveLockedCard(.beat, pitch: "Cuts on the beat") {}
        let _: any View = HiveGate(.rounds, pitch: "Rounds") { Text("Rounds") }
    }

    @Test func lockedCardTitleNamesAddOnOrBundle() {
        #expect(HiveLockedCard.title(.studio) == "HiveStudio is an add-on")
        #expect(HiveLockedCard.title(.beat) == "HiveBeat is an add-on")
        #expect(HiveLockedCard.title(.pro) == "Hive Pro is a bundle")
        #expect(HiveLockedCard.title(.creator) == "Hive Creator is a bundle")
    }

    /// SubscriptionStoreView shows one subscription group, so each paywall picker holds one group's plans.
    @Test func paywallSplitsPlansByGroup() {
        let config = EntitlementConfig.proposedHive(privacyURL: URL(string: "https://example.com/privacy")!)
        let p = "com.noahdabney.hive."
        #expect(HivePaywallPlans.groups(for: .studio, in: config) == [
            HivePaywallPlans(title: "HiveStudio", productIDs: [p + "studio.monthly", p + "studio.yearly"]),
            HivePaywallPlans(title: "Bundles", productIDs: [p + "creator.monthly", p + "creator.yearly",
                                                            p + "pro.monthly", p + "pro.yearly"]),
        ])
        #expect(HivePaywallPlans.groups(for: .beat, in: config).map(\.productIDs) == [
            [p + "beat.monthly", p + "beat.yearly"], [p + "pro.monthly", p + "pro.yearly"],
        ])
        #expect(HivePaywallPlans.groups(for: .pro, in: config) == [
            HivePaywallPlans(title: "Hive Pro", productIDs: [p + "pro.monthly", p + "pro.yearly"]),
        ])
    }

    /// Hosts the gate in a window and records whether its content was put on screen.
    private func contentShown(holding active: Set<Entitlement>, gate entitlement: Entitlement) -> Bool {
        let seen = Seen()
        let gate = HiveGate(entitlement, pitch: "Locked") { Marker(seen: seen) }
            .environment(\.entitlements, Entitlements(active))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIHostingController(rootView: gate)
        window.makeKeyAndVisible()
        window.rootViewController?.view.layoutIfNeeded()
        defer { window.isHidden = true }
        return seen.made
    }

    @Test func gateShowsContentWhenEntitled() {
        #expect(contentShown(holding: [.studio], gate: .studio))
        #expect(contentShown(holding: [.pro, .studio, .beat], gate: .studio))
    }

    @Test func gateHidesContentWhenNotEntitled() {
        #expect(!contentShown(holding: [], gate: .studio))
        #expect(!contentShown(holding: [.beat], gate: .studio))
    }
}

@MainActor private final class Seen { var made = false }

/// A UIKit view whose creation proves SwiftUI put the gate's content on screen.
private struct Marker: UIViewRepresentable {
    let seen: Seen
    func makeUIView(context: Context) -> UIView {
        seen.made = true
        return UIView()
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
#endif
