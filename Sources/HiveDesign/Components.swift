#if canImport(UIKit)
import SwiftUI
import UIKit

// Text roles and the components added by the design review (2026-11-07; Noah: "I like it all").

extension HMTextRole.Style {
    var font: Font.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title1: .title
        case .title3: .title3
        case .headline: .headline
        case .body: .body
        case .subheadline: .subheadline
        case .footnote: .footnote
        }
    }
}

extension HMTextRole.Weight {
    var font: Font.Weight {
        switch self { case .regular: .regular; case .medium: .medium; case .semibold: .semibold; case .bold: .bold }
    }
    var uiFont: UIFont.Weight {
        switch self { case .regular: .regular; case .medium: .medium; case .semibold: .semibold; case .bold: .bold }
    }
}

/// A role's font at a given (already scaled) size.
public enum HMType {
    public static func font(_ role: HMTextRole, size: CGFloat) -> Font {
        let s = role.spec
        let f = HMTypeface.current == .avenirNext
            ? Font.custom(HMTypeface.avenirName(s.weight.uiFont), fixedSize: size)
            : Font.system(size: size, weight: s.weight.font, design: s.rounded ? .rounded : .default)
        return role == .metric ? f.monospacedDigit() : f
    }
}

/// Font, colour and line spacing for one text role, scaled with the reader's text size. Never shrinks text to fit.
struct HMTextModifier: ViewModifier {
    let role: HMTextRole
    let color: Color
    @ScaledMetric private var size: CGFloat
    @ScaledMetric private var interval: CGFloat

    init(role: HMTextRole, color: Color) {
        self.role = role
        self.color = color
        _size = ScaledMetric(wrappedValue: role.spec.size, relativeTo: role.spec.style.font)
        _interval = ScaledMetric(wrappedValue: role.spec.lineHeight, relativeTo: role.spec.style.font)
    }

    func body(content: Content) -> some View {
        var natural = UIFont.systemFont(ofSize: size, weight: role.spec.weight.uiFont)
        if role.spec.rounded, let d = natural.fontDescriptor.withDesign(.rounded) { natural = UIFont(descriptor: d, size: size) }
        return content
            .font(HMType.font(role, size: size))
            .foregroundStyle(color)
            .lineSpacing(max(0, interval - natural.lineHeight))
    }
}

public extension View {
    /// Style text as one of the nine roles; `color` overrides the role's colour token.
    /// Give the colour here, not in a `.foregroundStyle` after it: the role's colour sits closer to the text and wins.
    func hmText(_ role: HMTextRole, color: ThemeToken? = nil) -> some View {
        modifier(HMTextModifier(role: role, color: Color.hm(color ?? role.spec.color)))
    }

    /// The same, with any colour (one worked out at run time, such as pass or fail).
    func hmText(_ role: HMTextRole, tint: Color) -> some View {
        modifier(HMTextModifier(role: role, color: tint))
    }
}

/// A small flat chip for state or data (not a button): raised fill, 8 pt corners, `label` text.
public struct HMChip: View {
    let text: String
    var systemImage: String?
    var tint: ThemeToken?
    var compact: Bool

    /// `compact` uses the caption role (durations where space is tight); `tint` colours the text and symbol.
    public init(_ text: String, systemImage: String? = nil, tint: ThemeToken? = nil, compact: Bool = false) {
        self.text = text
        self.systemImage = systemImage
        self.tint = tint
        self.compact = compact
    }

    public var body: some View {
        HStack(spacing: 6) {
            if let systemImage { Image(systemName: systemImage).accessibilityHidden(true) }
            Text(text)
        }
        .hmText(compact ? .caption : .label, color: tint ?? (compact ? .muted : .ink))
        .padding(.horizontal, 10).padding(.vertical, 4)
        .frame(minHeight: 28)
        .background(Color.hm(.raise), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// A state, not a button: "Saved" with a check, "Saving…" with a spinner, a failure with a cross.
public struct HMStatus: View {
    public enum Kind: Sendable { case done, working, failed, info }
    let kind: Kind
    let text: String
    var emphasized: Bool

    public init(_ kind: Kind, _ text: String, emphasized: Bool = false) {
        self.kind = kind
        self.text = text
        self.emphasized = emphasized
    }

    public var body: some View {
        HStack(spacing: 8) {
            switch kind {
            case .done: symbol("checkmark.circle.fill", .good)
            case .failed: symbol("xmark.octagon.fill", .bad)
            case .info: symbol("info.circle", .muted)
            case .working: ProgressView().controlSize(.small)
            }
            Text(text).hmText(emphasized ? .emphasis : .support, color: emphasized ? .ink : .muted)
        }
        .accessibilityElement(children: .combine)
    }

    private func symbol(_ name: String, _ tint: ThemeToken) -> some View {
        Image(systemName: name).font(.system(size: 18)).foregroundStyle(Color.hm(tint)).accessibilityHidden(true)
    }
}

/// Slide to confirm (Noah, 2026-11-07: HiveScore's Optimize "should be a slider on mobile"): drag the thumb across
/// the track to run `action`, so a stray tap can't start it. With VoiceOver, Switch Control or the largest text sizes
/// it is a plain primary button instead, which is easier to use there.
/// Which look `HMSlideToConfirm` draws in: `.classic` (the dashboard tokens, every Hive app's default) or `.tiles`
/// (look 2b: white track, violet fill and thumb), set with `.hmSlideLook(.tiles)` (Noah, 2026-12-14: HiveMind AI's
/// Slide to optimize must match its tiles).
public enum HMSlideLook: Sendable { case classic, tiles }

private struct HMSlideLookKey: EnvironmentKey { static let defaultValue = HMSlideLook.classic }

public extension EnvironmentValues {
    var hmSlideLook: HMSlideLook {
        get { self[HMSlideLookKey.self] }
        set { self[HMSlideLookKey.self] = newValue }
    }
}

public extension View {
    /// Draws every `HMSlideToConfirm` inside in `look`.
    func hmSlideLook(_ look: HMSlideLook) -> some View { environment(\.hmSlideLook, look) }
}

public struct HMSlideToConfirm: View {
    let title: String
    var value: String?
    var workingTitle: String
    var isWorking: Bool
    let action: () -> Void

    @State private var drag: CGFloat = 0
    @State private var fired = 0
    @ScaledMetric(relativeTo: .headline) private var height: CGFloat = 56
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControl
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.layoutDirection) private var direction
    @Environment(\.hmSlideLook) private var look
    @Environment(\.colorScheme) private var scheme

    /// `title` e.g. "Slide to optimize"; `value` e.g. "+0.8"; `workingTitle` shows with a spinner while `isWorking`.
    public init(_ title: String, value: String? = nil, workingTitle: String = "Working…", isWorking: Bool = false,
                action: @escaping () -> Void) {
        self.title = title
        self.value = value
        self.workingTitle = workingTitle
        self.isWorking = isWorking
        self.action = action
    }

    private let inset: CGFloat = 4

    public var body: some View {
        if voiceOver || switchControl || typeSize.isAccessibilitySize {
            Button(action: action) {
                if isWorking { HStack(spacing: 8) { ProgressView(); Text(workingTitle) } } else { buttonLabel }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(isWorking)
        } else {
            slider
        }
    }

    private var buttonLabel: some View {
        HStack(spacing: 8) {
            Text(title.replacingOccurrences(of: "Slide to ", with: "").capitalizedFirst)
            if let value { Text(value) }
        }
    }

    /// Laid out left-to-right on purpose, then mirrored by hand for right-to-left languages: the thumb starts at the
    /// reading start and slides toward the reading end.
    private var slider: some View {
        let rtl = direction == .rightToLeft
        return GeometryReader { geo in
            let thumb = height - 2 * inset
            let run = SlideToConfirm.run(trackWidth: geo.size.width, thumb: thumb, inset: inset)
            let progress = SlideToConfirm.progress(translation: drag, run: run)
            ZStack(alignment: rtl ? .trailing : .leading) {
                Capsule().fill(trackFill)
                Capsule().fill(actionFill)
                    .frame(width: thumb + 2 * inset + drag)
                    .opacity(isEnabled ? 0.35 + 0.65 * progress : 0)
                Capsule().strokeBorder(edge)
                Group {
                    if isWorking {
                        HStack(spacing: 8) { ProgressView(); Text(workingTitle).hmText(.emphasis) }
                    } else {
                        HStack(spacing: 8) {
                            Text(title).hmText(.emphasis, tint: titleColor)
                            if let value { Text(value).hmText(.emphasis, tint: valueColor).monospacedDigit() }
                        }
                        .opacity(1 - min(1, progress * 1.6))
                    }
                }
                .environment(\.layoutDirection, direction)  // the words read in their own direction
                .lineLimit(1)
                // padding in the slider's physical left-to-right space: room for the thumb on the side it starts
                .padding(rtl ? .trailing : .leading, thumb + 2 * inset + 8).padding(rtl ? .leading : .trailing, 16)
                .frame(maxWidth: .infinity)
                Circle().fill(isEnabled ? AnyShapeStyle(actionFill) : AnyShapeStyle(edge))
                    .frame(width: thumb, height: thumb)
                    .overlay(Image(systemName: rtl ? "chevron.left.2" : "chevron.right.2").font(.system(size: thumb * 0.36, weight: .bold))
                        .foregroundStyle(thumbIcon))
                    .offset(x: rtl ? -(inset + drag) : inset + drag)
                    .opacity(isWorking ? 0 : 1)
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { g in drag = min(run, max(0, rtl ? -g.translation.width : g.translation.width)) }
                        .onEnded { _ in
                            if SlideToConfirm.fires(progress: SlideToConfirm.progress(translation: drag, run: run)) {
                                drag = run
                                fired += 1
                                action()
                                if !isWorking { settle() }
                            } else {
                                settle()
                            }
                        })
                    .allowsHitTesting(isEnabled && !isWorking)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(height: height)
        .contentShape(Capsule())
        .sensoryFeedback(.success, trigger: fired)
        .onChange(of: isWorking) { _, working in if !working { settle() } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isWorking ? workingTitle : [title, value].compactMap { $0 }.joined(separator: " "))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { if !isWorking { action() } }
    }

    private var tiles: Bool { look == .tiles }
    private var trackFill: Color { tiles ? .tl(.card) : .hm(.raise) }
    private var edge: Color { tiles ? .tl(.ring) : .hm(.edge) }
    private var actionFill: LinearGradient {
        tiles ? LinearGradient(colors: [.tl(.violetA), .tl(.violetB)], startPoint: .topLeading, endPoint: .bottomTrailing)
              : .hmAction
    }
    private var titleColor: Color { tiles ? (isEnabled ? .tl(.ink) : .tl(.faint)) : .hm(isEnabled ? .ink : .muted) }
    /// Bright violet on the dark track: `.violetA` on dark `.card` is only 3:1 (Codex, hive-design#37).
    private var valueColor: Color { tiles ? (isEnabled ? .tl(scheme == .dark ? .glow : .violetA) : .tl(.faint)) : .hm(isEnabled ? .accent : .muted) }
    private var thumbIcon: Color { tiles ? .white : .hm(.onGrad) }

    private func settle() {
        if reduceMotion { drag = 0 } else { withAnimation(.snappy) { drag = 0 } }
    }
}

private extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}
#endif
