#if os(iOS)
import SwiftUI

/// Matches the host app's legacy semi-jailbreak violet glass look while keeping
/// the standalone Tweak Loader demo self-contained.
enum TweakTheme {
    static let bgTop = Color(red: 0.035, green: 0.025, blue: 0.075)
    static let bgMid = Color(red: 0.085, green: 0.050, blue: 0.155)
    static let bgBottom = Color(red: 0.125, green: 0.065, blue: 0.210)
    static let accent = Color(red: 0.72, green: 0.48, blue: 1.0)
    static let accentBright = Color(red: 0.86, green: 0.66, blue: 1.0)
    static let pink = Color(red: 0.96, green: 0.50, blue: 0.78)
    static let cyan = Color(red: 0.48, green: 0.78, blue: 1.0)
    static let green = Color(red: 0.38, green: 0.95, blue: 0.68)
    static let orange = Color(red: 1.0, green: 0.70, blue: 0.32)
    static let card = Color.white.opacity(0.065)
    static let stroke = Color.white.opacity(0.11)
    static let secondary = Color.white.opacity(0.60)
    static let gradient = LinearGradient(
        colors: [Color(red: 0.54, green: 0.30, blue: 0.92),
                 Color(red: 0.76, green: 0.38, blue: 0.88)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct TweakBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [TweakTheme.bgTop, TweakTheme.bgMid, TweakTheme.bgBottom],
                           startPoint: .top, endPoint: .bottom)
            GeometryReader { geo in
                Circle()
                    .fill(RadialGradient(colors: [TweakTheme.accent.opacity(0.20), .clear],
                                         center: .center, startRadius: 0, endRadius: geo.size.width * 0.72))
                    .frame(width: geo.size.width * 1.3, height: geo.size.width * 1.3)
                    .offset(x: -geo.size.width * 0.48, y: -geo.size.height * 0.28)
                Circle()
                    .fill(RadialGradient(colors: [TweakTheme.pink.opacity(0.12), .clear],
                                         center: .center, startRadius: 0, endRadius: geo.size.width * 0.6))
                    .frame(width: geo.size.width * 1.1, height: geo.size.width * 1.1)
                    .offset(x: geo.size.width * 0.42, y: geo.size.height * 0.42)
            }
        }
        .ignoresSafeArea()
    }
}
#endif
