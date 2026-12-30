//
//  TweaksView.swift
//  lara
//
//  Created by lunginspector on 5/11/26.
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
            List {
                Section {
                    NavigationLink(destination: LaraLoaderScreen()) {
                        HStack(spacing: 12) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 32, height: 32)
                                .background(HoudiniTheme.gradient, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Tweak Loader").font(.system(size: 15, weight: .semibold))
                                Text("Preview and manage Home Screen tweaks")
                                    .font(.caption).foregroundStyle(HoudiniTheme.secondaryText)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(HoudiniRowBackground())
                    .listRowSeparator(.hidden)
                    .accessibilityIdentifier("tweakLoader")
                }

                Section(header: HoudiniSectionHeader(title: "SpringBoard", icon: "house.fill")) {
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

                Section(header: HoudiniSectionHeader(title: "Lock Screen", icon: "lock.fill")) {
                    TweakLinkRow(title: "Passcode Theme", icon: "key.fill", disabled: gated(!mgr.sbxready)) {
                        PasscodeView(mgr: mgr)
                    }
                }

                Section(header: HoudiniSectionHeader(title: "Apps", icon: "square.grid.2x2.fill")) {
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

                Section(header: HoudiniSectionHeader(title: "User Interface", icon: "eye.fill")) {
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
                    TweakLinkRow(title: "SystemColor Patcher", icon: "paintpalette.fill", disabled: gated(!mgr.sbxready && !mgr.vfsready)) {
                        SystemColor(mgr: mgr)
                    }
                }

                Section(header: HoudiniSectionHeader(title: "System", icon: "gearshape.fill")) {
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

                Section(header: HoudiniSectionHeader(title: "Cyanide Ports", icon: "shippingbox.fill")) {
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

                Section(header: HoudiniSectionHeader(title: "Broken", icon: "exclamationmark.triangle.fill")) {
                    TweakLinkRow(title: "DarkBoard", icon: "rectangle.slash", disabled: true) {
                        DarkBoardView()
                    }
                }

                Section(header: HoudiniSectionHeader(title: "Extras", icon: "shippingbox.and.arrow.backward.fill")) {
                    TweakLinkRow(title: "Extra Tools", icon: "shippingbox.and.arrow.backward.fill", disabled: false) {
                        ToolsView()
                    }
                }
            }
            .listStyle(.insetGrouped)
            .environment(\.defaultMinListRowHeight, 46)
            .scrollContentBackground(.hidden)
            .background { HoudiniBackground() }
            .navigationTitle("Tweaks")
            .houdiniListScreen()
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if selectedlogsdisplaymode == .toolbar {
                        Button {
                            mgr.showLogs.toggle()
                        } label: {
                            Image(systemName: "terminal")
                        }
                    }
                }
            }
        }
        .houdiniScreen()
    }
}

private struct TweakLinkRow<Destination: View>: View {
    let title: String
    let icon: String
    let disabled: Bool
    let destination: () -> Destination

    var body: some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(disabled ? Color.white.opacity(0.32) : HoudiniTheme.accentBright)
                    .frame(width: 28, height: 28)
                    .background(Color.white.opacity(disabled ? 0.035 : 0.075), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                Text(title)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(.white.opacity(disabled ? 0.36 : 0.94))
                    .lineLimit(2)
                Spacer(minLength: 6)
            }
            .padding(.vertical, 5)
            .contentShape(Rectangle())
        }
        .listRowBackground(HoudiniRowBackground())
        .listRowSeparator(.hidden)
        .disabled(disabled)
        .accessibilityLabel(title)
    }
}
