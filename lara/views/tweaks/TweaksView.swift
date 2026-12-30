//
//  TweaksView.swift
//  lara
//
//  Created by lunginspector on 5/3/26.
//

import SwiftUI

struct TweaksView: View {
    @AppStorage("logsdisplaymode") private var selectedlogsdisplaymode: logsdisplaymode = .toolbar
    @ObservedObject var mgr: laramgr

    private func gated(_ local: Bool = false) -> Bool {
        local || !mgr.dsready || mgr.sceneTransitioning
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HoudiniCard(prominent: true) {
                        VStack(alignment: .leading, spacing: 12) {
                            HoudiniLogo(compact: true)
                            NavigationLink(destination: LaraLoaderScreen()) {
                                HStack(spacing: 12) {
                                    Image(systemName: "slider.horizontal.3")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(.white)
                                        .frame(width: 34, height: 34)
                                        .background(HoudiniTheme.gradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Tweak Loader").font(.system(size: 16, weight: .bold, design: .rounded))
                                        Text("Preview and manage Home Screen tweaks")
                                            .font(.caption).foregroundStyle(.white.opacity(0.68))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.white.opacity(0.7))
                                }
                                .foregroundStyle(.white)
                                .padding(12)
                                .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
                            }
                            .accessibilityIdentifier("tweakLoader")
                        }
                    }

                    tweakSection("SpringBoard", icon: "house.fill", tint: HoudiniTheme.accent) {
                        TweakLinkRow(title: "RemoteCall Customizer", icon: "slider.horizontal.3", disabled: gated(!mgr.rcready)) {
                            RemoteView(mgr: mgr)
                        }
                        TweakLinkRow(title: "Liquid Glass", icon: "drop.fill", disabled: gated(!mgr.vfsready)) {
                            LiquidGlassView()
                        }
                        TweakLinkRow(title: "SpringBoard Customizer", icon: "rectangle.3.group.fill", disabled: gated(!mgr.vfsready)) {
                            SpringBoardView(mgr: mgr)
                        }
                        TweakLinkRow(title: "Fluidity", icon: "waveform.path.ecg", disabled: gated(!mgr.rcready)) {
                            FluidityTweakView(mgr: mgr)
                        }
                    }

                    tweakSection("Lock Screen", icon: "lock.fill", tint: HoudiniTheme.accentBright) {
                        TweakLinkRow(title: "Passcode Theme", icon: "key.fill", disabled: gated(!mgr.sbxready)) {
                            PasscodeView(mgr: mgr)
                        }
                    }

                    tweakSection("Apps", icon: "square.grid.2x2.fill", tint: HoudiniTheme.cyan) {
                        TweakLinkRow(title: "Card Overwrite", icon: "rectangle.portrait.on.rectangle.portrait", disabled: gated(!mgr.vfsready)) {
                            CardView()
                        }
                        TweakLinkRow(title: "App Decrypt", icon: "lock.open.fill", disabled: gated(!mgr.sbxready)) {
                            DecryptView()
                        }
                        TweakLinkRow(title: "3 App Bypass", icon: "person.3.fill", disabled: gated(!mgr.sbxready)) {
                            AppsView()
                        }
                        TweakLinkRow(title: "Unblacklist", icon: "list.bullet.rectangle", disabled: gated(!mgr.sbxready)) {
                            WhitelistView()
                        }
                        TweakLinkRow(title: "JIT Enabler", icon: "bolt.fill", disabled: gated(!mgr.sbxready)) {
                            JitView()
                        }
                        TweakLinkRow(title: L("Camera Tweaks"), icon: "camera.fill", disabled: gated(!mgr.sbxready && !mgr.vfsready)) {
                            CameraTweaksView(mgr: mgr)
                        }
                    }

                    tweakSection("User Interface", icon: "eye.fill", tint: HoudiniTheme.green) {
                        TweakLinkRow(title: L("Animation Tweaks"), icon: "sparkles", disabled: gated(!mgr.sbxready && !mgr.vfsready)) {
                            AnimationTweaksView(mgr: mgr)
                        }
                        TweakLinkRow(title: "dirtyZero", icon: "brush.fill", disabled: gated(!mgr.vfsready)) {
                            dirtyZeroView()
                        }
                        TweakLinkRow(title: "Show Hidden Icons", icon: "eye.trianglebadge.exclamationmark", disabled: gated(!mgr.sbxready && !mgr.vfsready)) {
                            ShowHiddenIconsView(mgr: mgr)
                        }
                        TweakLinkRow(title: "MobileGestalt", icon: "gearshape.2.fill", disabled: gated(!mgr.sbxready)) {
                            GestaltView(mgr: mgr)
                        }
                        TweakLinkRow(title: "Font Overwrite", icon: "textformat", disabled: gated(!mgr.vfsready)) {
                            FontPicker(mgr: mgr)
                        }
                        TweakLinkRow(title: "SystemColor Patcher", icon: "paintpalette.fill", disabled: gated(!mgr.sbxready || !mgr.vfsready)) {
                            SystemColor(mgr: mgr)
                        }
                    }

                    tweakSection("System", icon: "gearshape.fill", tint: HoudiniTheme.orange) {
                        TweakLinkRow(title: L("System Tweaks"), icon: "dial.medium.fill", disabled: gated(!mgr.sbxready && !mgr.vfsready)) {
                            SystemTweaksView(mgr: mgr)
                        }
                        TweakLinkRow(title: L("Flag Flipper"), icon: "flag.fill", disabled: gated(!mgr.sbxready && !mgr.vfsready)) {
                            FeatureFlagsView(mgr: mgr)
                        }
                        TweakLinkRow(title: "VarClean", icon: "sparkles.rectangle.stack", disabled: gated(!mgr.sbxready)) {
                            VarCleanView()
                        }
                        TweakLinkRow(title: "Custom Overwrite", icon: "doc.badge.gearshape", disabled: gated(!mgr.vfsready)) {
                            CustomView(mgr: mgr)
                        }
                        TweakLinkRow(title: "OTA Updates", icon: "arrow.triangle.2.circlepath", disabled: gated(false)) {
                            OTAView(mgr: mgr)
                        }
                        TweakLinkRow(title: "Screen Time", icon: "hourglass", disabled: gated(false)) {
                            ScreenTimeView(mgr: mgr)
                        }
                    }

                    tweakSection("Cyanide Ports", icon: "shippingbox.fill", tint: HoudiniTheme.accent) {
                        TweakLinkRow(title: "Home / SpringBoard / Lock Screen", icon: "house", disabled: gated(!mgr.dsready)) {
                            CyanideHomeTweaksView(mgr: mgr)
                        }
                        TweakLinkRow(title: "Status / Theming / System", icon: "wifi", disabled: gated(!mgr.dsready)) {
                            CyanideStatusHubView(mgr: mgr)
                        }
                        TweakLinkRow(title: "Tools & JS Tweaks", icon: "wrench.and.screwdriver", disabled: gated(!mgr.dsready)) {
                            CyanideToolsView()
                        }
                    }

                    tweakSection("Broken", icon: "exclamationmark.triangle.fill", tint: HoudiniTheme.orange) {
                        TweakLinkRow(title: "DarkBoard", icon: "rectangle.slash", disabled: true) {
                            DarkBoardView()
                        }
                    }

                    HoudiniCard {
                        TweakLinkRow(title: "Extra Tools", icon: "shippingbox.and.arrow.backward.fill", disabled: false, embedded: true) {
                            ToolListDestination()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background { HoudiniBackground() }
            .scrollIndicators(.hidden)
            .navigationTitle("Tweaks")
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedlogsdisplaymode == .toolbar {
                        Button(action: {
                            mgr.showLogs.toggle()
                        }) {
                            Image(systemName: "terminal")
                        }
                    }
                }
            }
        }
        .houdiniScreen()
    }

    private func tweakSection<Content: View>(_ title: String, icon: String, tint: Color, @ViewBuilder content: @escaping () -> Content) -> some View {
        HoudiniCard(padding: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HoudiniCardHeader(title: title, systemImage: icon, tint: tint)
                VStack(spacing: 0) {
                    content()
                }
            }
        }
    }
}

/// Extra Tools lives behind its own NavigationStack; keep the same screen intact.
private struct ToolListDestination: View {
    var body: some View {
        ToolsView()
    }
}

private struct TweakLinkRow<Destination: View>: View {
    let title: String
    let icon: String
    let disabled: Bool
    var embedded: Bool = false
    let destination: () -> Destination

    var body: some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(disabled ? Color.white.opacity(0.35) : HoudiniTheme.accentBright)
                    .frame(width: 30, height: 30)
                    .background(Color.white.opacity(disabled ? 0.04 : 0.09), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(disabled ? 0.38 : 0.94))
                    .lineLimit(2)
                Spacer(minLength: 6)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white.opacity(disabled ? 0.16 : 0.45))
            }
            .padding(.vertical, 9)
            .padding(.horizontal, embedded ? 2 : 0)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .accessibilityLabel(title)
    }
}
