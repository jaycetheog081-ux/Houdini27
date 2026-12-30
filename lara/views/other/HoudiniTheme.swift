//
//  HoudiniTheme.swift
//  Houdini27
//
//  A restrained legacy-iOS semi-jailbreak look: deep indigo backdrop, soft
//  violet glass cards, rounded controls and a magic-wand identity. Designed
//  to stay readable on small screens while matching every tab and tool.
//

import SwiftUI
import UIKit

enum HoudiniTheme {
    static let bgTop = Color(red: 0.035, green: 0.025, blue: 0.075)
    static let bgMid = Color(red: 0.085, green: 0.050, blue: 0.155)
    static let bgBottom = Color(red: 0.125, green: 0.065, blue: 0.210)

    static let accent = Color(red: 0.72, green: 0.48, blue: 1.0)
    static let accentBright = Color(red: 0.86, green: 0.66, blue: 1.0)
    static let pink = Color(red: 0.96, green: 0.50, blue: 0.78)
    static let cyan = Color(red: 0.48, green: 0.78, blue: 1.0)
    static let green = Color(red: 0.42, green: 0.90, blue: 0.64)
    static let orange = Color(red: 1.0, green: 0.70, blue: 0.32)

    static let card = Color.white.opacity(0.065)
    static let cardStrong = Color.white.opacity(0.10)
    static let stroke = Color.white.opacity(0.11)
    static let separator = Color.white.opacity(0.08)
    static let secondaryText = Color.white.opacity(0.60)

    static let gradient = LinearGradient(
        colors: [Color(red: 0.54, green: 0.30, blue: 0.92),
                 Color(red: 0.76, green: 0.38, blue: 0.88)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let headerGradient = LinearGradient(
        colors: [Color(red: 0.20, green: 0.10, blue: 0.36),
                 Color(red: 0.13, green: 0.075, blue: 0.24)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func accentUIColor() -> UIColor {
        UIColor(red: 0.76, green: 0.55, blue: 1.0, alpha: 1.0)
    }

    /// UIKit chrome for navigation bars, tab bar and standard controls.
    static func configureAppearance() {
        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        nav.backgroundColor = UIColor(red: 0.050, green: 0.032, blue: 0.105, alpha: 0.94)
        nav.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        nav.shadowColor = UIColor.clear
        nav.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]
        nav.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 30, weight: .bold)
        ]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = accentUIColor()

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(red: 0.045, green: 0.030, blue: 0.095, alpha: 0.98)
        tab.shadowColor = UIColor.white.withAlphaComponent(0.08)
        let selected = accentUIColor()
        let normal = UIColor.white.withAlphaComponent(0.50)
        for item in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            item.normal.iconColor = normal
            item.normal.titleTextAttributes = [.foregroundColor: normal, .font: UIFont.systemFont(ofSize: 10, weight: .medium)]
            item.selected.iconColor = selected
            item.selected.titleTextAttributes = [.foregroundColor: selected, .font: UIFont.systemFont(ofSize: 10, weight: .semibold)]
        }
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
        UITabBar.appearance().tintColor = accentUIColor()

        UISwitch.appearance().onTintColor = UIColor(red: 0.62, green: 0.36, blue: 0.94, alpha: 1.0)
        UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(red: 0.30, green: 0.18, blue: 0.48, alpha: 1.0)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white.withAlphaComponent(0.78)], for: .normal)
        UISlider.appearance().minimumTrackTintColor = accentUIColor()
        UISlider.appearance().maximumTrackTintColor = UIColor.white.withAlphaComponent(0.16)
    }
}

struct HoudiniBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [HoudiniTheme.bgTop, HoudiniTheme.bgMid, HoudiniTheme.bgBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                Circle()
                    .fill(RadialGradient(
                        colors: [HoudiniTheme.accent.opacity(0.20), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: w * 0.72))
                    .frame(width: w * 1.3, height: w * 1.3)
                    .offset(x: -w * 0.48, y: -h * 0.28)
                Circle()
                    .fill(RadialGradient(
                        colors: [HoudiniTheme.pink.opacity(0.12), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: w * 0.6))
                    .frame(width: w * 1.1, height: w * 1.1)
                    .offset(x: w * 0.42, y: h * 0.42)
            }
        }
        .ignoresSafeArea()
    }
}

struct HoudiniCard<Content: View>: View {
    let prominent: Bool
    let padding: CGFloat
    let content: () -> Content

    init(prominent: Bool = false, padding: CGFloat = 14, @ViewBuilder content: @escaping () -> Content) {
        self.prominent = prominent
        self.padding = padding
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(prominent ? AnyShapeStyle(HoudiniTheme.headerGradient) : AnyShapeStyle(HoudiniTheme.card))
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(prominent ? HoudiniTheme.accent.opacity(0.35) : HoudiniTheme.stroke, lineWidth: 0.8)
                    }
            }
    }
}

struct HoudiniCardHeader: View {
    let title: String
    let systemImage: String
    var tint: Color = HoudiniTheme.accent

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.16), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            Text(title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.94))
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
        return active ? HoudiniTheme.green : Color.white.opacity(0.42)
    }

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(active || warning ? 0.88 : 0.55))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.06), in: Capsule())
    }
}

struct HoudiniActionButton: View {
    enum Style: Equatable { case primary, secondary, danger }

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
        case .secondary: return AnyShapeStyle(Color.white.opacity(0.08))
        case .danger: return AnyShapeStyle(Color.red.opacity(0.22))
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                if busy {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: systemImage)
                        .font(.system(size: 14, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                if let progress {
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.82))
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 13)
            .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
            .background(background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(style == .primary ? Color.white.opacity(0.18) : HoudiniTheme.stroke, lineWidth: 0.8)
            )
            .opacity(disabled ? 0.40 : 1.0)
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
                .font(.system(size: 14))
                .foregroundStyle(HoudiniTheme.secondaryText)
            Spacer(minLength: 12)
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(color)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct HoudiniSectionHeader: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .semibold))
            Text(title)
                .font(.system(size: 13, weight: .semibold))
            Spacer()
        }
        .foregroundStyle(HoudiniTheme.accentBright)
        .textCase(nil)
        .padding(.horizontal, 4)
    }
}

struct HoudiniLogo: View {
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: compact ? 13 : 16, style: .continuous)
                    .fill(HoudiniTheme.gradient)
                    .frame(width: compact ? 44 : 52, height: compact ? 44 : 52)
                    .shadow(color: HoudiniTheme.accent.opacity(0.35), radius: 10, y: 4)
                Image(systemName: "wand.and.stars")
                    .font(.system(size: compact ? 20 : 24, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("Houdini")
                        .font(.system(size: compact ? 23 : 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("27")
                        .font(.system(size: compact ? 11 : 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(HoudiniTheme.accent.opacity(0.55), in: Capsule())
                }
                Text("iOS 27 Semi-Jailbreak")
                    .font(.system(size: compact ? 11 : 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.62))
            }
            Spacer()
        }
    }
}

/// Row background for the remaining native List screens.
struct HoudiniRowBackground: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 13, style: .continuous)
            .fill(HoudiniTheme.card)
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(HoudiniTheme.stroke, lineWidth: 0.6)
            )
            .padding(.vertical, 3)
    }
}

extension View {
    func houdiniScreen() -> some View {
        self
            .background { HoudiniBackground() }
            .environment(\.font, .system(.body, design: .rounded))
            .tint(HoudiniTheme.accent)
            .preferredColorScheme(.dark)
    }

    func houdiniListScreen() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background { HoudiniBackground() }
            .environment(\.font, .system(.body, design: .rounded))
            .tint(HoudiniTheme.accent)
            .preferredColorScheme(.dark)
    }

    func houdiniListRow() -> some View {
        self
            .listRowBackground(HoudiniRowBackground())
            .listRowSeparator(.hidden)
    }
}
