#if os(iOS)
import SwiftUI

/// Matches the host app's Houdini-inspired violet glass look while keeping the
/// standalone Tweak Loader demo self-contained.
enum TweakTheme {
    static let bgTop = Color(red: 0.075, green: 0.025, blue: 0.14)
    static let bgMid = Color(red: 0.16, green: 0.04, blue: 0.27)
    static let bgBottom = Color(red: 0.27, green: 0.055, blue: 0.36)
    static let accent = Color(red: 0.86, green: 0.32, blue: 1.0)
    static let accentBright = Color(red: 1.0, green: 0.40, blue: 0.80)
    static let cyan = Color(red: 0.36, green: 0.88, blue: 1.0)
    static let green = Color(red: 0.38, green: 0.95, blue: 0.68)
    static let orange = Color(red: 1.0, green: 0.68, blue: 0.28)
    static let card = Color.white.opacity(0.075)
    static let stroke = Color.white.opacity(0.16)
    static let secondary = Color.white.opacity(0.64)
    static let gradient = LinearGradient(colors: [accent, accentBright],
                                        startPoint: .topLeading, endPoint: .bottomTrailing)
}

struct TweakBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [TweakTheme.bgTop, TweakTheme.bgMid, TweakTheme.bgBottom],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            GeometryReader { geo in
                Circle()
                    .fill(RadialGradient(colors: [TweakTheme.accent.opacity(0.34), .clear],
                                         center: .center, startRadius: 0, endRadius: geo.size.width * 0.6))
                    .frame(width: geo.size.width * 1.1, height: geo.size.width * 1.1)
                    .offset(x: -geo.size.width * 0.4, y: -geo.size.height * 0.2)
                Circle()
                    .fill(RadialGradient(colors: [TweakTheme.cyan.opacity(0.22), .clear],
                                         center: .center, startRadius: 0, endRadius: geo.size.width * 0.5))
                    .frame(width: geo.size.width, height: geo.size.width)
                    .offset(x: geo.size.width * 0.4, y: geo.size.height * 0.3)
            }
        }
        .ignoresSafeArea()
    }
 }
#endif
