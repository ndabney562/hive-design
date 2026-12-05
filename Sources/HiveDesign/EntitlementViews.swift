#if canImport(UIKit)
import HiveEntitlements
import StoreKit
import SwiftUI

// Paid add-ons on screen (Hive build plan 2026-12-05, build 2). The data and the StoreKit store live in hive-kit's
// HiveEntitlements; these are the views. Never hide a paid feature silently: show the locked card, which opens the
// paywall sheet (audit 4, module map rule 4).

/// One line of the "what it adds" list on the paywall.
public struct HivePaywallFeature: Identifiable, Sendable {
    public let id: String
    public let systemImage: String
    public let title: String

    public init(id: String, systemImage: String, title: String) {
        self.id = id
        self.systemImage = systemImage
        self.title = title
    }
}

/// What the add-on adds, shown above Apple's plan list: a title, one line of promise and a short benefit list.
/// Public so an app can render it alone (design review captures, where StoreKit products do not load).
public struct HivePaywallHeader: View {
    let title: String
    let subtitle: String
    let features: [HivePaywallFeature]
    @ScaledMetric(relativeTo: .body) private var scaledBox: CGFloat = 36
    @Environment(\.dynamicTypeSize) private var typeSize
    private var iconBox: CGFloat { min(scaledBox, 56) }

    public init(title: String, subtitle: String, features: [HivePaywallFeature]) {
        self.title = title
        self.subtitle = subtitle
        self.features = features
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).hmText(.page).accessibilityAddTraits(.isHeader)
                Text(subtitle).hmText(.body, color: .muted)
            }
            VStack(alignment: .leading, spacing: 14) {
                ForEach(features) { f in
                    // At accessibility text sizes the icon goes above the text, so the text keeps the full width.
                    let row = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                        : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
                    row {
                        Image(systemName: f.systemImage)
                            .font(.system(size: iconBox * 0.5, weight: .semibold))
                            .foregroundStyle(Color.hm(.accent))
                            .frame(width: iconBox, height: iconBox)
                            .background(Color.hm(.accentSoft), in: RoundedRectangle(cornerRadius: iconBox * 0.28))
                            .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + 6 }
                            .accessibilityHidden(true)
                        Text(f.title).hmText(.emphasis)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.top, 24)
        .accessibilityIdentifier("paywallHeader")
    }
}

/// The paywall sheet for one add-on: its own plans plus the bundles that hold it. Built on Apple's
/// `SubscriptionStoreView`, so prices, trial wording, the auto-renew disclosure and the buy buttons are StoreKit's own.
/// Restore Purchases, Terms and Privacy are always visible (Guideline 3.1.2). Needs `.hiveEntitlements(store)` above.
public struct HivePaywallSheet: View {
    let entitlement: Entitlement
    let subtitle: String
    let features: [HivePaywallFeature]
    @Environment(SubscriptionStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    public init(_ entitlement: Entitlement, subtitle: String, features: [HivePaywallFeature]) {
        self.entitlement = entitlement
        self.subtitle = subtitle
        self.features = features
    }

    public var body: some View {
        SubscriptionStoreView(productIDs: store.config.productIDs(unlocking: entitlement)) {
            HivePaywallHeader(title: entitlement.name, subtitle: subtitle, features: features)
        }
        .subscriptionStoreControlStyle(.prominentPicker)
        .subscriptionStoreButtonLabel(.multiline)
        .storeButton(.visible, for: .restorePurchases)
        .storeButton(.visible, for: .cancellation)
        .subscriptionStorePolicyDestination(url: store.config.termsURL, for: .termsOfService)
        .subscriptionStorePolicyDestination(url: store.config.privacyURL, for: .privacyPolicy)
        .tint(Color.hm(.accent))
        .onInAppPurchaseCompletion { _, result in
            if case .success(.success(.verified(let t))) = result { await t.finish() }
            await store.refreshEntitlements()
            if store.has(entitlement) { dismiss() }
        }
        .task { await store.refreshEntitlements() }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("paywall")
    }
}

/// The card a locked add-on shows in place of its screen: lock, name, one line of what it does, "See plans".
public struct HiveLockedCard: View {
    let entitlement: Entitlement
    let pitch: String
    let action: () -> Void

    public init(_ entitlement: Entitlement, pitch: String, action: @escaping () -> Void) {
        self.entitlement = entitlement
        self.pitch = pitch
        self.action = action
    }

    public var body: some View {
        HMCard {
            Label {
                Text(HiveLockedCard.title(entitlement)).hmText(.heading)
            } icon: {
                Image(systemName: "lock.fill").foregroundStyle(Color.hm(.accent))
            }
            .accessibilityAddTraits(.isHeader)
            Text(pitch).hmText(.body, color: .muted)
                .fixedSize(horizontal: false, vertical: true)
            Button("See plans", action: action)
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 4)
                .accessibilityIdentifier("seePlans-\(entitlement.rawValue)")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("locked-\(entitlement.rawValue)")
    }

    static func title(_ entitlement: Entitlement) -> String {
        entitlement.isBundle ? "\(entitlement.name) is a bundle" : "\(entitlement.name) is an add-on"
    }
}

/// Shows `content` when the user holds `entitlement`, otherwise the locked card; its button opens the paywall sheet.
/// `HiveGate(.studio, pitch: "...", features: [...]) { StudioView() }`
public struct HiveGate<Content: View>: View {
    let entitlement: Entitlement
    let pitch: String
    let features: [HivePaywallFeature]
    let content: Content
    @Environment(\.entitlements) private var entitlements
    @State private var showsPaywall = false

    public init(_ entitlement: Entitlement, pitch: String, features: [HivePaywallFeature] = [],
                @ViewBuilder content: () -> Content) {
        self.entitlement = entitlement
        self.pitch = pitch
        self.features = features
        self.content = content()
    }

    public var body: some View {
        if entitlements.has(entitlement) {
            content
        } else {
            HiveLockedCard(entitlement, pitch: pitch) { showsPaywall = true }
                .sheet(isPresented: $showsPaywall) {
                    HivePaywallSheet(entitlement, subtitle: pitch, features: features)
                }
        }
    }
}
#endif
