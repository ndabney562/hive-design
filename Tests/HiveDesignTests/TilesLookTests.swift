import Foundation
import Testing
@testable import HiveDesign

/// Look 2b "Tiles" (Noah, 2026-12-13: "yes, build it"): violet, ink, lavender and white only, no yellow or green.
struct TilesLookTests {
    @Test func bothSchemesAreComplete() {
        #expect(Set(TilesTokens.light.keys) == Set(TilesToken.allCases))
        #expect(Set(TilesTokens.dark.keys) == Set(TilesToken.allCases))
    }

    /// The approved render's colours (look-samples-r3/L2b-*.html), light mode.
    @Test func lightMatchesTheApprovedRender() {
        #expect(TilesTokens.light[.bg] == 0xF1EEF8)
        #expect(TilesTokens.light[.ink] == 0x17122E)
        #expect(TilesTokens.light[.card] == 0xFFFFFF)
        #expect(TilesTokens.light[.bar] == 0x17122E)
        #expect(TilesTokens.light[.lavenderA] == 0xEDE7FF)
        #expect(TilesTokens.light[.lavenderB] == 0xCFC0FF)
        #expect(TilesTokens.light[.onLavender] == 0x2A1A5E)
        #expect(TilesTokens.light[.inkTileA] == 0x2B2347)
        #expect(TilesTokens.light[.inkTileB] == 0x120E22)
        #expect(TilesTokens.light[.violetC] == 0x3B1580)
    }

    /// Only violet, ink, lavender and white: no token may be green or yellow (hue 40-170 degrees with real colour).
    @Test func noYellowOrGreen() {
        for scheme in [TilesTokens.light, TilesTokens.dark] {
            for (token, hex) in scheme {
                let (h, s) = Self.hueSat(hex)
                #expect(!(s > 0.25 && h >= 40 && h <= 170), "\(token) is yellow or green")
            }
        }
    }

    /// Text on every tile style reads at 4.5:1 or better at the tile's lightest end (where labels sit) and its middle.
    @Test func textOnEveryTileReads() {
        for scheme in [TilesTokens.light, TilesTokens.dark] {
            for style in TileStyle.allCases {
                let (a, b) = style.fill(in: scheme)
                let text = scheme[style.text]!
                #expect(Self.contrast(a, text) >= 4.5, "\(style) top")
                #expect(Self.contrast(Self.mix(a, b), text) >= 4.5, "\(style) middle")
                let soft = scheme[style.softText]!
                #expect(Self.contrast(a, soft) >= 4.5, "\(style) label")
            }
            #expect(Self.contrast(scheme[.bg]!, scheme[.ink]!) >= 7)
            #expect(Self.contrast(scheme[.bg]!, scheme[.faint]!) >= 4.5, "freshness line")
            #expect(Self.contrast(scheme[.card]!, scheme[.faint]!) >= 4.5, "row times")
            #expect(Self.contrast(scheme[.chip]!, scheme[.chipText]!) >= 4.5, "segment pill")
            #expect(Self.contrast(scheme[.ink]!, scheme[.onInk]!) >= 4.5, "segment on / dark pill button")
        }
    }

    /// Icons in the dark tab bar reach 3:1 (non-text), the picked one on its violet pill too.
    @Test func tabBarIconsRead() {
        for scheme in [TilesTokens.light, TilesTokens.dark] {
            #expect(Self.contrast(scheme[.bar]!, scheme[.barIcon]!) >= 3)
            #expect(Self.contrast(Self.mix(scheme[.barOnA]!, scheme[.barOnB]!), 0xFFFFFF) >= 3)
        }
    }

    /// Big numbers, labels and titles scale with Dynamic Type from the render's sizes.
    @Test func typeRolesFollowTheRender() {
        #expect(TileType.title.size == 34)
        #expect(TileType.big.size == 50)
        #expect(TileType.mid.size == 30)
        #expect(TileType.label.size == 13)
        #expect(TileType.meta.size == 15)
        #expect(TileType.chip.size == 14)
        // Look A (Noah, 2026-12-14): Avenir Next only, titles Bold, text Medium, numbers DemiBold.
        #expect(TileType.allCases.allSatisfy { $0.postScriptName.hasPrefix("AvenirNext-") && !$0.rounded })
        #expect(TileType.title.postScriptName == "AvenirNext-Bold")
        #expect(TileType.row.postScriptName == "AvenirNext-Medium")
        #expect(TileType.big.postScriptName == "AvenirNext-DemiBold")
    }

    /// Every tappable part is at least 44 pt.
    @Test func tapTargetsAreAtLeast44() {
        #expect(TilesMetrics.pillHeight >= 44)
        #expect(TilesMetrics.segmentHeight >= 44)
        #expect(TilesMetrics.tabItem.width >= 44 && TilesMetrics.tabItem.height >= 44)
        #expect(TilesMetrics.avatar >= 44)
        #expect(TilesMetrics.rowHeight >= 44)
    }

    // MARK: helpers

    static func lum(_ hex: UInt32) -> Double {
        func ch(_ v: UInt32) -> Double {
            let c = Double(v & 0xFF) / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * ch(hex >> 16) + 0.7152 * ch(hex >> 8) + 0.0722 * ch(hex)
    }

    static func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let (x, y) = (lum(a), lum(b))
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    static func mix(_ a: UInt32, _ b: UInt32) -> UInt32 {
        var out: UInt32 = 0
        for shift: UInt32 in [16, 8, 0] { out |= ((((a >> shift) & 0xFF) + ((b >> shift) & 0xFF)) / 2) << shift }
        return out
    }

    static func hueSat(_ hex: UInt32) -> (Double, Double) {
        let r = Double(hex >> 16 & 0xFF) / 255, g = Double(hex >> 8 & 0xFF) / 255, b = Double(hex & 0xFF) / 255
        let mx = max(r, g, b), mn = min(r, g, b), d = mx - mn
        guard d > 0 else { return (0, 0) }
        var h: Double
        if mx == r { h = ((g - b) / d).truncatingRemainder(dividingBy: 6) } else if mx == g { h = (b - r) / d + 2 } else { h = (r - g) / d + 4 }
        h *= 60
        if h < 0 { h += 360 }
        return (h, mx == 0 ? 0 : d / mx)
    }
}

#if canImport(UIKit)
import SwiftUI

@Test func progressShowsNothingAtZero() {
    #expect(TileProgress.fillWidth(0, track: 200) == 0)
    #expect(TileProgress.fillWidth(-1, track: 200) == 0)
    #expect(TileProgress.fillWidth(0.01, track: 200) == 8)
    #expect(TileProgress.fillWidth(0.5, track: 200) == 100)
    #expect(TileProgress.fillWidth(2, track: 200) == 200)
    #expect(TileProgress.fillWidth(0.5, track: 6) == 6)
}

/// Look A faces exist on iOS (built in, no font files) and the app-wide switch maps weights to them.
@Test func lookAFacesAreBuiltIn() {
    for role in TileType.allCases { #expect(UIFont(name: role.postScriptName, size: 17) != nil, "\(role)") }
    #expect(HMTypeface.avenirName(.regular) == "AvenirNext-Medium")
    #expect(HMTypeface.avenirName(.semibold) == "AvenirNext-DemiBold")
    #expect(HMTypeface.avenirName(.bold) == "AvenirNext-Bold")
    #expect(HMTypeface.avenirName(.black) == "AvenirNext-Heavy")
    for w: UIFont.Weight in [.regular, .semibold, .bold, .heavy] {
        #expect(UIFont(name: HMTypeface.avenirName(w), size: 15) != nil)
    }
    #expect(HMTypeface.current == .system, "other Hive apps keep SF Pro by default")
}

@Test func tileFontsScaleFromTheEnvironmentTextStyle() {
    #expect(TileType.title.textStyle == .largeTitle)
    #expect(TileType.label.textStyle == .footnote)
    #expect(TileType.row.textStyle == .body)
    #expect(TileType.big.monospacedDigits && TileType.mid.monospacedDigits && !TileType.row.monospacedDigits)
}
#endif
