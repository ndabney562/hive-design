#if canImport(UIKit)
import SwiftUI
import UIKit

// Look 2b "Tiles" for SwiftUI (Noah, 2026-12-13). Tokens: TilesTokens.swift. Every size grows with Dynamic Type and
// every tappable part is 44 pt or more.

public extension Color {
    /// A Tiles token's colour, light or dark with the phone's appearance.
    nonisolated static func tl(_ t: TilesToken) -> Color {
        Color(UIColor { traits in
            let hex = (traits.userInterfaceStyle == .dark ? TilesTokens.dark : TilesTokens.light)[t] ?? 0
            return UIColor(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Scales a Tiles type role with the reader's text size, read from the SwiftUI environment,
/// so `.dynamicTypeSize(...)` caps and scoped sizes apply (Codex review, hive-design#36).
private struct TileFontModifier: ViewModifier {
    let role: TileType
    @ScaledMetric private var size: CGFloat

    init(role: TileType) {
        self.role = role
        _size = ScaledMetric(wrappedValue: role.size, relativeTo: role.textStyle)
    }

    func body(content: Content) -> some View {
        // Look A: Avenir Next. `fixedSize` because @ScaledMetric already applies the reader's text size.
        let font = Font.custom(role.postScriptName, fixedSize: size)
        content.font(role.monospacedDigits ? font.monospacedDigit() : font)
    }
}

public extension TileType {
    /// The text style a role scales with.
    var textStyle: Font.TextStyle {
        switch self {
        case .title, .big: .largeTitle
        case .mid: .title
        case .small: .title3
        case .label: .footnote
        case .row, .rowTitle: .body
        case .meta: .subheadline
        case .chip: .footnote
        }
    }

    /// The weight from the render.
    var weight: Font.Weight {
        switch self {
        case .title, .mid, .small: .bold
        case .big, .label, .rowTitle, .chip: .semibold
        case .row, .meta: .medium
        }
    }

    /// Numbers that count up keep their width.
    var monospacedDigits: Bool { self == .big || self == .mid || self == .meta }
}

public extension View {
    /// A Tiles type role at the render's size, scaled with the reader's text size.
    func tileFont(_ role: TileType) -> some View { modifier(TileFontModifier(role: role)) }
}

private struct TileStyleKey: EnvironmentKey {
    static let defaultValue: TileStyle? = nil
}

public extension EnvironmentValues {
    /// The tile a view sits on, so pill buttons pick their colours (nil: the page background).
    var tileStyle: TileStyle? {
        get { self[TileStyleKey.self] }
        set { self[TileStyleKey.self] = newValue }
    }
}

/// One tile: a rounded gradient block (28 pt corners, 16 pt inside) with an optional faint watermark symbol.
/// Text inside takes the tile's colour; `TilePillButtonStyle` buttons inside pick theirs from it.
public struct HMTile<Content: View>: View {
    let style: TileStyle
    let watermark: String?
    let padding: CGFloat
    let content: Content

    public init(_ style: TileStyle, watermark: String? = nil, padding: CGFloat = CGFloat(TilesMetrics.tilePadding),
                @ViewBuilder content: () -> Content) {
        self.style = style
        self.watermark = watermark
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: TilesMetrics.tileRadius, style: .continuous)
        VStack(alignment: .leading, spacing: 8) { content }
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.tl(style.text))
            .background {
                ZStack(alignment: .bottomTrailing) {
                    shape.fill(LinearGradient(colors: style.gradient.map(Color.tl), startPoint: .topLeading,
                                              endPoint: .bottomTrailing))
                    if let watermark {
                        Image(systemName: watermark).resizable().scaledToFit()
                            .frame(width: 84, height: 84).offset(x: 14, y: 16)
                            .foregroundStyle(Color.tl(style.text).opacity(0.10))
                            .accessibilityHidden(true)
                    }
                }
                .clipShape(shape)
                .shadow(color: Color.tl(.inkTileB).opacity(style == .white ? 0.10 : 0.22), radius: 14, y: 10)
            }
            .environment(\.tileStyle, style)
    }
}

/// A tile's small label ("Income", "Now, 5:16 pm"): 13 pt bold in the tile's soft colour.
public struct TileLabel: View {
    let text: String
    @Environment(\.tileStyle) private var tile
    public init(_ text: String) { self.text = text }

    public var body: some View {
        Text(text).tileFont(.label).foregroundStyle(Color.tl((tile ?? .white).softText))
    }
}

/// The tiles' pill buttons, 46 pt tall: `primary` is white on a dark tile and ink on a light one; `secondary` is a
/// soft see-through fill. Labels wrap at large text sizes instead of being cut.
public struct TilePillButtonStyle: ButtonStyle {
    public enum Kind: Sendable { case primary, secondary }
    let kind: Kind
    let fullWidth: Bool
    @Environment(\.tileStyle) private var tile
    @Environment(\.isEnabled) private var isEnabled

    public init(_ kind: Kind = .primary, fullWidth: Bool = false) {
        self.kind = kind
        self.fullWidth = fullWidth
    }

    public func makeBody(configuration: Configuration) -> some View {
        let dark = tile?.isDark ?? false
        let (fill, text): (Color, Color) = switch (kind, dark) {
        case (.primary, true): (Color.white, Color(red: 0x17 / 255, green: 0x12 / 255, blue: 0x2E / 255))
        case (.primary, false): (Color.tl(.ink), Color.tl(.onInk))
        case (.secondary, true): (Color.white.opacity(0.2), Color.tl(.onVioletSoft))
        case (.secondary, false): (Color.tl(.ink).opacity(0.1), Color.tl(.ink))
        }
        configuration.label
            .font(.custom(kind == .primary ? "AvenirNext-Bold" : "AvenirNext-DemiBold", size: 17, relativeTo: .body))
            .foregroundStyle(text)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18).padding(.vertical, 10)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: TilesMetrics.pillHeight)
            .frame(minWidth: 44)
            .background(fill, in: Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.5)
            .contentShape(Capsule())
    }
}

/// The header's round "You" button: a 44 pt ink circle with a person glyph.
public struct TilesAvatarButton: View {
    let action: () -> Void
    let accessibilityID: String
    @ScaledMetric(relativeTo: .body) private var size = TilesMetrics.avatar

    public init(accessibilityID: String = "profile-button", action: @escaping () -> Void) {
        self.action = action
        self.accessibilityID = accessibilityID
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: "person.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.tl(.onInk))
                .frame(width: max(44, size), height: max(44, size))
                .background(Color.tl(.ink), in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("You: settings and more")
        .accessibilityIdentifier(accessibilityID)
    }
}

/// Pill segments ("Chat · Improve", "Home · Posts · Insights · Plan"): the picked one ink, the rest white.
/// They wrap onto more lines when they don't fit (large text) instead of scrolling sideways.
public struct TilesSegment<ID: Hashable>: View {
    public struct Option: Identifiable {
        public let id: ID
        public let title: String
        public let accessibilityID: String?
        public init(_ id: ID, _ title: String, accessibilityID: String? = nil) {
            self.id = id
            self.title = title
            self.accessibilityID = accessibilityID
        }
    }

    let options: [Option]
    @Binding var selection: ID

    public init(_ options: [Option], selection: Binding<ID>) {
        self.options = options
        _selection = selection
    }

    public var body: some View {
        TilesFlow(spacing: 6) {
            ForEach(options) { option in
                let on = option.id == selection
                Button { selection = option.id } label: {
                    Text(option.title)
                        .font(.custom("AvenirNext-DemiBold", size: 15, relativeTo: .subheadline))
                        .foregroundStyle(on ? Color.tl(.onInk) : Color.tl(.chipText))
                        .padding(.horizontal, 16)
                        .frame(minHeight: TilesMetrics.segmentHeight)
                        .background(on ? Color.tl(.ink) : Color.tl(.chip), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
                .accessibilityIdentifier(option.accessibilityID ?? option.title)
            }
        }
    }
}

/// Lays children out in rows, wrapping to the next row when one is full.
public struct TilesFlow: Layout {
    var spacing: CGFloat
    public init(spacing: CGFloat = 6) { self.spacing = spacing }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for s in subviews {
            let size = s.sizeThatFits(.init(width: width, height: nil))
            if x > 0, x + size.width > width { y += row + spacing; x = 0; row = 0 }
            x += size.width + spacing
            row = max(row, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + row)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, row: CGFloat = 0
        for s in subviews {
            let size = s.sizeThatFits(.init(width: bounds.width, height: nil))
            if x > bounds.minX, x + size.width > bounds.maxX { y += row + spacing; x = bounds.minX; row = 0 }
            s.place(at: CGPoint(x: x, y: y), proposal: .init(width: min(size.width, bounds.width), height: size.height))
            x += size.width + spacing
            row = max(row, size.height)
        }
    }
}

/// One item of the dark tab bar.
public struct TilesTabItem<ID: Hashable>: Identifiable {
    public let id: ID
    public let title: String
    public let systemImage: String
    public let accessibilityID: String
    public init(_ id: ID, title: String, systemImage: String, accessibilityID: String) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.accessibilityID = accessibilityID
    }
}

/// The floating dark pill tab bar: icons only, the picked one on a violet pill. Each item is a 56 x 50 pt button
/// named for VoiceOver, and a long press at large text sizes shows its name (Large Content Viewer).
public struct TilesTabBar<ID: Hashable>: View {
    let items: [TilesTabItem<ID>]
    @Binding var selection: ID

    public init(_ items: [TilesTabItem<ID>], selection: Binding<ID>) {
        self.items = items
        _selection = selection
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let on = item.id == selection
                Button { selection = item.id } label: {
                    Image(systemName: item.systemImage)
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(on ? Color.white : Color.tl(.barIcon))
                        .frame(width: TilesMetrics.tabItem.width, height: TilesMetrics.tabItem.height)
                        .background {
                            if on {
                                Capsule().fill(LinearGradient(colors: [.tl(.barOnA), .tl(.barOnB)],
                                                              startPoint: .topLeading, endPoint: .bottomTrailing))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
                .accessibilityIdentifier(item.accessibilityID)
                .accessibilityShowsLargeContentViewer { Image(systemName: item.systemImage); Text(item.title) }
            }
        }
        .padding(.horizontal, 8)
        .frame(height: TilesMetrics.barHeight)
        .background(Color.tl(.bar), in: Capsule())
        .shadow(color: Color.tl(.inkTileB).opacity(0.45), radius: 16, y: 10)
        .padding(.horizontal, TilesMetrics.side)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tiles-tab-bar")
    }
}

/// A thin progress bar for tiles (done count, income goal).
public struct TileProgress: View {
    let value: Double
    @Environment(\.tileStyle) private var tile
    public init(_ value: Double) { self.value = min(1, max(0, value)) }

    /// Fill width: nothing at zero, at least a visible 8 pt dot once started, never past the track.
    nonisolated public static func fillWidth(_ value: Double, track: CGFloat) -> CGFloat {
        let v = min(1, max(0, value))
        guard v > 0, track > 0 else { return 0 }
        return min(track, max(8, track * v))
    }

    public var body: some View {
        let dark = tile?.isDark ?? false
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(dark ? Color.white.opacity(0.15) : Color.tl(.ink).opacity(0.1))
                Capsule().fill(dark ? Color.tl(.glow) : Color.tl(.violetA)).frame(width: Self.fillWidth(value, track: g.size.width))
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}
#endif
