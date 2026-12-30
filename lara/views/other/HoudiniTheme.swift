//
//  HoudiniTheme.swift
//  Houdini27
//
//  Legacy iOS "semi-jailbreak" visual language inspired by Houdini:
//  deep violet gradient, glowing magenta/cyan accents, translucent glass cards
//  and rounded typography. All existing features stay reachable underneath.
//

import SwiftUI
import UIKit

enum HoudiniTheme {
    static let bgTop = Color(red: 0.075, green: 0.025, blue: 0.14)
    static let bgMid = Color(red: 0.16, green: 0.04, blue: 0.27)
    static let bgBottom = Color(red: 0.27, green: 0.055, blue: 0.36)

    static let accent = Color(red: 0.86, green: 0.32, blue: 1.0)
    static let accentBright = Color(red: 1.0, green: 0.40, blue: 0.80)
    static let cyan = Color(red: 0.36, green: 0.88, blue: 1.0)
    static let green = Color(red: 0.38, green: 0.95, blue: 0.68)
    static let orange = Color(red: 1.0, green: 0.68, blue: 0.28)

    static let card = Color.white.opacity(0.075)
    static let cardStrong = Color.white.opacity(0.12)
    static let stroke = Color.white.opacity(0.16)
    static let separator = Color.white.opacity(0.08)
    static let secondaryText = Color.white.opacity(0.64)

    static let gradient = LinearGradient(
        colors: [accent, accentBright],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let violetGradient = LinearGradient(
        colors: [
            Color(red: 0.36, green: 0.13, blue: 0.58),
            Color(red: 0.68, green: 0.17, blue: 0.56),
            Color(red: 0.22, green: 0.10, blue: 0.42),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func accentUIColor() -> UIColor {
        UIColor(red: 0.88, green: 0.40, blue: 1.0, alpha: 1.0)
    }

    /// Global UIKit chrome so even the dozens of existing secondary screens
    /// keep the same Houdini navigation/tab/toggle language.
    static func configureAppearance() {
        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        nav.backgroundColor = UIColor(red: 0.10, green: 0.035, blue: 0.17, alpha: 0.92)
        nav.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        nav.shadowColor = UIColor.white.withAlphaComponent(0.08)
        nav.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 17, weight: .bold)
        ]
        nav.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 32, weight: .heavy)
        ]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = accentUIColor()

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(red: 0.075, green: 0.025, blue: 0.13, alpha: 0.97)
        tab.shadowColor = UIColor.white.withAlphaComponent(0.08)
        let selected = accentUIColor()
        let normal = UIColor.white.withAlphaComponent(0.55)
        for item in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            item.normal.iconColor = normal
            item.normal.titleTextAttributes = [.foregroundColor: normal]
            item.selected.iconColor = selected
            item.selected.titleTextAttributes = [.foregroundColor: selected]
            item.normal.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: -1)
        }
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
        UITabBar.appearance().tintColor = accentUIColor()

        UISwitch.appearance().onTintColor = UIColor(red: 0.72, green: 0.22, blue: 0.88, alpha: 1.0)
        UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(red: 0.46, green: 0.18, blue: 0.68, alpha: 1.0)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white.withAlphaComponent(0.8)], for: .normal)
        UISlider.appearance().minimumTrackTintColor = accentUIColor()
        UISlider.appearance().maximumTrackTintColor = UIColor.white.withAlphaComponent(0.18)
    }
}

struct HoudiniBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [HoudiniTheme.bgTop, HoudiniTheme.bgMid, HoudiniTheme.bgBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                Circle()
                    .fill(RadialGradient(
                        colors: [HoudiniTheme.accent.opacity(0.38), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: w * 0.62))
                    .frame(width: w * 1.15, height: w * 1.15)
                    .offset(x: -w * 0.42, y: -h * 0.18)
                Circle()
                    .fill(RadialGradient(
                        colors: [HoudiniTheme.cyan.opacity(0.26), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: w * 0.55))
                    .frame(width: w * 1.0, height: w * 1.0)
                    .offset(x: w * 0.38, y: h * 0.24)
                Circle()
                    .fill(RadialGradient(
                        colors: [HoudiniTheme.accentBright.opacity(0.24), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: w * 0.5))
                    .frame(width: w * 0.95, height: w * 0.95)
                    .offset(x: w * 0.05, y: h * 0.62)
                SparkleField()
            }
        }
        .ignoresSafeArea()
    }
}

private struct SparkleField: View {
    var body: some View {
        Canvas { context, size in
            var seed: UInt64 = 0x484F5544_494E4932
            func next() -> Double {
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                return Double((seed >> 33) & 0xffff) / 65535.0
            }
            for _ in 0..<64 {
                let x = next() * size.width
                let y = next() * size.height
                let radius = 0.5 + next() * 1.3
                let alpha = 0.08 + next() * 0.22
                let rect = CGRect(x: x, y: y, width: radius, height: radius)
                context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(alpha)))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Translucent glass platter with the purple glow Houdini used for cards.
struct HoudiniCard<Content: View>: View {
    let prominent: Bool
    let padding: CGFloat
    let content: () -> Content

    init(prominent: Bool = false, padding: CGFloat = 16, @ViewBuilder content: @escaping () -> Content) {
        self.prominent = prominent
        self.padding = padding
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(prominent ? AnyShapeStyle(HoudiniTheme.violetGradient.opacity(0.86)) : AnyShapeStyle(HoudiniTheme.card))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(
                                prominent ? HoudiniTheme.accent.opacity(0.55) : HoudiniTheme.stroke,
                                lineWidth: 1
                            )
                    }
                    .shadow(color: Color.black.opacity(prominent ? 0.35 : 0.20), radius: prominent ? 18 : 10, y: 6)
            }
    }
}

struct HoudiniCardHeader: View {
    let title: String
    let systemImage: String
    var tint: Color = HoudiniTheme.accent

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(
                    LinearGradient(colors: [tint, tint.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                )
            Text(title)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .textCase(.uppercase)
                .tracking(0.8)
                .foregroundStyle(.white.opacity(0.92))
            Spacer()
        }
    }
}

struct HoudiniStatusPill: View {
    let title: String
    let active: Bool
    var warning: Bool = false

    private var color: Color {
        if warning { return HoudiniTheme.orange }
        return active ? HoudiniTheme.green : Color.white.opacity(0.48)
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.black.opacity(0.22), in: Capsule())
        .overlay(Capsule().strokeBorder(color.opacity(0.35), lineWidth: 1))
    }
}

struct HoudiniActionButton: View {
    enum Style: Equatable {
        case primary, secondary, danger
    }

    let title: String
    let systemImage: String
    var style: Style = .secondary
    var disabled: Bool = false
    var progress: Double? = nil
    var busy: Bool = false
    let action: () -> Void

    private var background: AnyShapeStyle {
        switch style {
        case .primary: return AnyShapeStyle(HoudiniTheme.gradient)
        case .secondary: return AnyShapeStyle(Color.white.opacity(0.10))
        case .danger: return AnyShapeStyle(Color.red.opacity(0.28))
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if busy {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                if let progress {
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(background, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(style == .primary ? Color.white.opacity(0.22) : HoudiniTheme.stroke, lineWidth: 1)
            )
            .shadow(color: style == .primary ? HoudiniTheme.accent.opacity(0.35) : .clear, radius: 12, y: 4)
            .opacity(disabled ? 0.42 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }
}

struct HoudiniInfoRow: View {
    let label: String
    let value: String
    var color: Color = .white

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(HoudiniTheme.secondaryText)
            Spacer(minLength: 12)
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(color)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct HoudiniSectionTitle: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(HoudiniTheme.accentBright)
            Text(title)
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .textCase(.uppercase)
                .tracking(1.1)
                .foregroundStyle(HoudiniTheme.accentBright)
            Spacer()
        }
        .padding(.top, 4)
    }
}

struct HoudiniLogo: View {
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(HoudiniTheme.gradient)
                    .frame(width: compact ? 48 : 58, height: compact ? 48 : 58)
                    .shadow(color: HoudiniTheme.accent.opacity(0.65), radius: 16)
                Image(systemName: "wand.and.stars")
                    .font(.system(size: compact ? 24 : 28, weight: .bold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text("Houdini")
                        .font(.system(size: compact ? 24 : 30, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: HoudiniTheme.accent.opacity(0.45), radius: 8)
                    Text("27")
                        .font(.system(size: compact ? 12 : 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(HoudiniTheme.accentBright.opacity(0.80), in: Capsule())
                }
                Text("iOS 27 SEMI-JAILBREAK")
                    .font(.system(size: compact ? 10 : 11, weight: .bold, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.68))
            }
            Spacer()
        }
    }
}

extension View {
    /// Standard Houdini backdrop + rounded typography for a root screen.
    func houdiniScreen() -> some View {
        self
            .background { HoudiniBackground() }
            .environment(\.font, .system(.body, design: .rounded))
            .tint(HoudiniTheme.accent)
            .preferredColorScheme(.dark)
    }

    /// Transparent List over the Houdini backdrop.
    func houdiniListScreen() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background { HoudiniBackground() }
            .environment(\.font, .system(.body, design: .rounded))
            .tint(HoudiniTheme.accent)
            .preferredColorScheme(.dark)
    }

    /// Glassy grouped row used by the remaining List-based screens.
    func houdiniListRow() -> some View {
        self
            .listRowBackground(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(HoudiniTheme.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(HoudiniTheme.stroke, lineWidth: 0.5)
                    )
                    .padding(.vertical, 2)
            )
            .listRowSeparatorTint(HoudiniTheme.separator)
    }
}
