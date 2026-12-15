import Foundation

/// Look 2b "Tiles" (Noah, 2026-12-13: "yes, build it"): bold colour tiles, big rounded numbers, a dark pill tab bar,
/// in violet, ink, lavender and white only (no yellow or green). Its own set, apart from the dashboard's
/// `ThemeToken`s, so the other Hive apps keep their look; HiveMind AI (HiveTempo) uses it first.
/// Source: the approved renders, side-session notes look-samples-r3/L2b-*.html.
public enum TilesToken: String, CaseIterable, Sendable {
    /// Page background, page text, quiet text (row times, freshness), segment-pill text, row divider, checkbox ring.
    case bg, ink, faint, chipText, line, ring
    /// White cards (lists), the segment pill's fill, the text on an ink fill (segment on, dark pill button).
    case card, chip, onInk
    /// Violet tile (the hero): three-stop gradient. Mid tile: two-stop, a little lighter.
    case violetA, violetB, violetC, midA, midB
    /// Ink tile and lavender tile gradients, and the lavender tile's text.
    case inkTileA, inkTileB, lavenderA, lavenderB, onLavender
    /// Soft label text on violet / ink tiles and on lavender.
    case onVioletSoft, onLavenderSoft
    /// Bright violet for progress fills and the ring on dark tiles.
    case glow
    /// The tab bar: its fill, an unpicked icon, the picked pill's gradient.
    case bar, barIcon, barOnA, barOnB
}

/// 0xRRGGBB per token, light and dark. Light is the render; dark keeps the violet and ink tiles and darkens the rest.
public enum TilesTokens {
    public static let light: [TilesToken: UInt32] = [
        .bg: 0xF1EEF8, .ink: 0x17122E, .faint: 0x6B6588, .chipText: 0x5E5880, .line: 0xECE8F5, .ring: 0xC9C1E0,
        .card: 0xFFFFFF, .chip: 0xFFFFFF, .onInk: 0xFFFFFF,
        .violetA: 0x7C3AED, .violetB: 0x5B21B6, .violetC: 0x3B1580, .midA: 0x7840EC, .midB: 0x6D28D9,
        .inkTileA: 0x2B2347, .inkTileB: 0x120E22, .lavenderA: 0xEDE7FF, .lavenderB: 0xCFC0FF, .onLavender: 0x2A1A5E,
        .onVioletSoft: 0xF1EBFF, .onLavenderSoft: 0x4A3A80,
        .glow: 0xA78BFA,
        .bar: 0x17122E, .barIcon: 0x8F89A8, .barOnA: 0xA78BFA, .barOnB: 0x7C3AED,
    ]
    public static let dark: [TilesToken: UInt32] = [
        .bg: 0x0E0B19, .ink: 0xEEEAF8, .faint: 0xBAB4D4, .chipText: 0xC9C3E0, .line: 0x2A2440, .ring: 0x5A5278,
        .card: 0x1C1730, .chip: 0x221C3A, .onInk: 0x17122E,
        .violetA: 0x7C3AED, .violetB: 0x5B21B6, .violetC: 0x3B1580, .midA: 0x7840EC, .midB: 0x6D28D9,
        .inkTileA: 0x2E2650, .inkTileB: 0x1A1430, .lavenderA: 0x3A2E6A, .lavenderB: 0x2A2152, .onLavender: 0xF0EAFF,
        .onVioletSoft: 0xF1EBFF, .onLavenderSoft: 0xD6CCF5,
        .glow: 0xA78BFA,
        .bar: 0x221C3A, .barIcon: 0xA39DBD, .barOnA: 0xA78BFA, .barOnB: 0x7C3AED,
    ]
}

/// The tile kinds in the render: violet (the one hero per screen), mid violet, ink (dark), lavender (light), white (lists).
public enum TileStyle: String, CaseIterable, Sendable {
    case violet, mid, ink, lavender, white

    /// The gradient's lightest (top-left) and darkest ends.
    public func fill(in scheme: [TilesToken: UInt32]) -> (UInt32, UInt32) {
        switch self {
        case .violet: (scheme[.violetA]!, scheme[.violetC]!)
        case .mid: (scheme[.midA]!, scheme[.midB]!)
        case .ink: (scheme[.inkTileA]!, scheme[.inkTileB]!)
        case .lavender: (scheme[.lavenderA]!, scheme[.lavenderB]!)
        case .white: (scheme[.card]!, scheme[.card]!)
        }
    }

    public var gradient: [TilesToken] {
        switch self {
        case .violet: [.violetA, .violetB, .violetC]
        case .mid: [.midA, .midB]
        case .ink: [.inkTileA, .inkTileB]
        case .lavender: [.lavenderA, .lavenderB]
        case .white: [.card, .card]
        }
    }

    /// Main text on the tile.
    public var text: TilesToken {
        switch self {
        case .violet, .mid, .ink: .onVioletSoft
        case .lavender: .onLavender
        case .white: .ink
        }
    }

    /// Small labels on the tile ("Income", "Now, 5:16 pm").
    public var softText: TilesToken {
        switch self {
        case .violet, .mid, .ink: .onVioletSoft
        case .lavender: .onLavenderSoft
        case .white: .faint
        }
    }

    /// True when the tile is dark, so its main pill button is white with ink text.
    public var isDark: Bool { self == .violet || self == .mid || self == .ink }
}

/// The render's type sizes; every one grows with Dynamic Type.
/// Look A (Noah, 2026-12-14: "look A"): Avenir Next throughout, titles Bold, text Medium, numbers DemiBold with
/// tabular digits. Source: side-session notes type-samples/gen.py (LOOKS["A"]) and the approved rest*.py renders.
public enum TileType: String, CaseIterable, Sendable {
    /// Tab title (34 bold), big number (50 demibold), mid number or tile title (30 bold), small tile title (21 bold),
    /// label (13 demibold), list row (17 medium), row title (17 demibold), meta line (15 medium, quiet colour),
    /// chip text (14 demibold).
    case title, big, mid, small, label, row, rowTitle, meta, chip

    public var size: Double {
        switch self {
        case .title: 34
        case .big: 50
        case .mid: 30
        case .small: 21
        case .label: 13
        case .row, .rowTitle: 17
        case .meta: 15
        case .chip: 14
        }
    }

    /// Look A uses no rounded system face; kept for callers that read it.
    public var rounded: Bool { false }

    /// The Avenir Next face for the role (built into iOS; no font files shipped).
    public var postScriptName: String {
        switch self {
        case .title, .mid, .small: "AvenirNext-Bold"
        case .big, .label, .rowTitle, .chip: "AvenirNext-DemiBold"
        case .row, .meta: "AvenirNext-Medium"
        }
    }
}

/// Sizes from the render; tap targets are 44 pt or more.
public enum TilesMetrics {
    public static let tileRadius: Double = 28
    public static let tilePadding: Double = 16
    public static let gap: Double = 10
    public static let side: Double = 14
    public static let pillHeight: Double = 46
    public static let segmentHeight: Double = 44
    public static let avatar: Double = 44
    public static let rowHeight: Double = 50
    public static let tabItem = (width: 56.0, height: 50.0)
    public static let barHeight: Double = 66
}
