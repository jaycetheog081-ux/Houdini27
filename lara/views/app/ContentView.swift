//
//  ContentView.swift
//  lara
//
//  Created by ruter on 23.03.26.
//

import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var mgr: laramgr
    @AppStorage("selectedMethod") private var selectedmethod: method = .hybrid
    @AppStorage("logsdisplaymode") private var selectedlogsdisplaymode: logsdisplaymode = .toolbar

    @State private var showSettings: Bool = false
    @State private var fetchingProfile: Bool = false

    init() {
        globallogger.capture()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    heroCard
                    if !mgr.hasOffsets {
                        HoudiniCard {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.title3)
                                    .foregroundStyle(HoudiniTheme.orange)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("No offsets found!")
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                    Text("Kernelcache offsets are missing. Click “Run Exploit” and then fetch the offsets.")
                                        .font(.footnote)
                                        .foregroundStyle(HoudiniTheme.secondaryText)
                                }
                            }
                        }
                    }
                    kernelCard
                    remoteCallCard
                    actionsCard
                    debugCard
                    InlineLogsView()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background { HoudiniBackground() }
            .scrollIndicators(.hidden)
            .navigationTitle("Houdini")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                if selectedlogsdisplaymode == .toolbar {
                    Button(action: {
                        mgr.showLogs.toggle()
                    }) {
                        Image(systemName: "terminal.fill")
                    }
                    .accessibilityLabel("Logs")
                }
                Button(action: {
                    showSettings.toggle()
                }) {
                    Image(systemName: "gearshape.fill")
                }
                .accessibilityLabel("Settings")
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .houdiniScreen()
            }
        }
        .houdiniScreen()
        .onAppear {
            if !mgr.profileReady && !fetchingProfile {
                fetchSignedProfile()
            }
        }
    }

    private var heroCard: some View {
        HoudiniCard(prominent: true) {
            VStack(alignment: .leading, spacing: 14) {
                HoudiniLogo()
                HStack(spacing: 8) {
                    HoudiniStatusPill(title: mgr.dsready ? "Kernel Active" : "Kernel Idle", active: mgr.dsready)
                    HoudiniStatusPill(title: (mgr.vfsready && mgr.sbxready) ? "System Ready" : "System Idle",
                                      active: mgr.vfsready && mgr.sbxready)
                    HoudiniStatusPill(title: mgr.rcready ? "RemoteCall On" : "RemoteCall Off",
                                      active: mgr.rcready && mgr.sbProc?.isBroken != true,
                                      warning: mgr.sbProc?.isBroken == true)
                }
                HStack {
                    Text("\(UIDevice.current.model) · iOS \(UIDevice.current.systemVersion)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.82))
                    Spacer()
                    Text(selectedmethod.rawValue)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.25), in: Capsule())
                }
            }
        }
    }

    private var kernelCard: some View {
        HoudiniCard {
            VStack(alignment: .leading, spacing: 12) {
                HoudiniCardHeader(title: "Kernel Access", systemImage: "bolt.shield.fill")

                HoudiniActionButton(
                    title: (mgr.dsattempted && mgr.dsfailed) ? "Retry Exploit" : "Run Exploit",
                    systemImage: "wand.and.stars",
                    style: .primary,
                    disabled: mgr.dsready || mgr.dsrunning || isdebugged() || !mgr.profileReady,
                    progress: mgr.dsrunning ? mgr.dsprogress : nil,
                    busy: mgr.dsrunning && mgr.dsprogress <= 0
                ) {
                    offsets_init()
                    mgr.profileReady = lara_profile_ready()
                    mgr.run()
                }

                if mgr.dsrunning {
                    HoudiniActionButton(title: "Cancel Exploit", systemImage: "xmark.circle.fill", style: .danger) {
                        mgr.cancelRun()
                    }
                }

                if !mgr.profileReady && !mgr.dsrunning && !mgr.dsready {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L("Unsupported device or iOS build: no signed profile available"))
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(.red)
                        Text(String(format: "%@ / %@", String(cString: lara_profile_current_machine()), String(cString: lara_profile_current_build())))
                            .font(.caption2)
                            .foregroundColor(HoudiniTheme.secondaryText)
                            .monospaced()
                        Text(L("This exploit supports iOS 27.0–27.2.1 with a signed profile. Refresh the profile cache or use a supported build."))
                            .font(.caption)
                            .foregroundColor(HoudiniTheme.secondaryText)
                        HoudiniActionButton(
                            title: fetchingProfile ? L("Fetching Signed Profile...") : L("Fetch Signed Profile"),
                            systemImage: "arrow.down.circle.fill",
                            disabled: fetchingProfile,
                            busy: fetchingProfile
                        ) {
                            fetchSignedProfile()
                        }
                    }
                } else if !mgr.dsstatus.isEmpty && !mgr.dsready && !mgr.dsrunning {
                    Text(mgr.dsstatus)
                        .font(.footnote.weight(.medium))
                        .foregroundColor(mgr.dsfailed ? HoudiniTheme.orange : HoudiniTheme.secondaryText)
                }

                if mgr.dsready {
                    HoudiniInfoRow(label: "Status", value: "Kernel read/write ready", color: HoudiniTheme.green)
                }

                if mgr.mteSafeMode && mgr.dsready {
                    Text(L("MTE hardware detected: socket-carrier-only mode; ANE DMA disabled."))
                        .font(.caption)
                        .foregroundColor(HoudiniTheme.orange)
                } else if mgr.mteDegradedMode && mgr.dsready {
                    Text(L("MTE hardware: socket carrier unavailable; ANE fallback active (may be unstable)."))
                        .font(.caption)
                        .foregroundColor(HoudiniTheme.orange)
                }

                if isdebugged() {
                    Text("Not available while a debugger is attached.")
                        .font(.footnote)
                        .foregroundStyle(HoudiniTheme.secondaryText)
                }

                Divider().overlay(HoudiniTheme.separator)
                HoudiniCardHeader(title: "System Initialization", systemImage: "shippingbox.fill", tint: HoudiniTheme.cyan)

                if selectedmethod == .hybrid {
                    HoudiniActionButton(
                        title: (mgr.vfsready && mgr.sbxready) ? "System Initialized" : "Initialize System",
                        systemImage: "checkmark.shield.fill",
                        style: .secondary,
                        disabled: !mgr.hasOffsets || !mgr.dsready || mgr.vfsrunning || mgr.sbxrunning || (mgr.vfsready && mgr.sbxready),
                        busy: mgr.vfsrunning || mgr.sbxrunning
                    ) {
                        mgr.vfsinit { _ in
                            mgr.sbxescape()
                        }
                    }
                    // VFS-only path for A19 MTE devices / Font Overwrite.
                    VStack(alignment: .leading, spacing: 4) {
                        HoudiniActionButton(
                            title: L("Font Overwrite"),
                            systemImage: "textformat",
                            disabled: !mgr.hasOffsets || !mgr.dsready || mgr.vfsrunning || mgr.sbxrunning || mgr.vfsready,
                            busy: mgr.vfsrunning
                        ) {
                            mgr.vfsinit()
                        }
                        Text(L("VFS only (skips sandbox escape)"))
                            .font(.caption2)
                            .foregroundStyle(HoudiniTheme.secondaryText)
                            .padding(.leading, 4)
                    }
                }

                if selectedmethod == .vfs {
                    HoudiniActionButton(
                        title: L("Initialize VFS"),
                        systemImage: "folder.badge.gearshape",
                        disabled: !mgr.dsready || mgr.vfsready || mgr.vfsrunning || isdebugged(),
                        progress: mgr.vfsrunning ? mgr.dsprogress : nil,
                        busy: mgr.vfsrunning && mgr.dsprogress <= 0
                    ) {
                        mgr.vfsinit()
                    }
                }

                if selectedmethod == .sbx {
                    HoudiniActionButton(
                        title: "Escape Sandbox",
                        systemImage: "lock.open.fill",
                        disabled: !mgr.dsready || mgr.sbxready || mgr.sbxrunning || isdebugged(),
                        busy: mgr.sbxrunning
                    ) {
                        mgr.sbxescape()
                    }
                }

                HStack(spacing: 8) {
                    HoudiniStatusPill(title: "VFS", active: mgr.vfsready)
                    HoudiniStatusPill(title: "SBX", active: mgr.sbxready)
                    if mgr.vfsattempted && mgr.vfsfailed {
                        HoudiniStatusPill(title: "VFS failed", active: false, warning: true)
                    }
                    if mgr.sbxattempted && mgr.sbxfailed {
                        HoudiniStatusPill(title: "SBX failed", active: false, warning: true)
                    }
                }
            }
        }
    }

    private var remoteCallCard: some View {
        Group {
            #if !DISABLE_REMOTECALL
            HoudiniCard {
                VStack(alignment: .leading, spacing: 12) {
                    HoudiniCardHeader(title: "RemoteCall", systemImage: "syringe.fill", tint: HoudiniTheme.accentBright)

                    if mgr.rcready {
                        HoudiniInfoRow(
                            label: "SpringBoard",
                            value: mgr.sbProc?.isBroken == true ? "Session faulted" : "Connected",
                            color: mgr.sbProc?.isBroken == true ? HoudiniTheme.orange : HoudiniTheme.green
                        )
                        HoudiniActionButton(title: "Destroy RemoteCall", systemImage: "xmark.octagon.fill", style: .danger) {
                            mgr.rcdestroy()
                        }
                    } else {
                        HoudiniActionButton(
                            title: "Initialize RemoteCall",
                            systemImage: "syringe.fill",
                            style: .primary,
                            disabled: !mgr.dsready || mgr.sceneTransitioning || isdebugged() || mgr.rcrunning || mgr.rcready,
                            busy: mgr.sceneTransitioning || mgr.rcrunning
                        ) {
                            mgr.rcinit(process: "SpringBoard", migbypass: false) { success in
                                if success {
                                    mgr.logmsg("rc init succeeded!")
                                    let pid = mgr.rccall(name: "getpid")
                                    mgr.logmsg("remote getpid() returned: \(pid)")
                                } else {
                                    mgr.logmsg("rc init failed")
                                    mgr.rcfailed = true
                                }
                            }
                        }
                        if mgr.sceneTransitioning || mgr.rcrunning {
                            Text(mgr.sceneTransitioning ? "Resuming…" : "Running…")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(HoudiniTheme.secondaryText)
                        } else if mgr.rcfailed {
                            HoudiniStatusPill(title: "Last attempt failed", active: false, warning: true)
                        }
                    }

                    if let error = mgr.rcLastError ?? mgr.sbProc?.lastError {
                        Text(LF("Error: %@", String(describing: error)))
                            .font(.footnote)
                            .foregroundColor(HoudiniTheme.orange)
                    }
                    if mgr.sbProc?.isBroken == true {
                        Text("This RemoteCall session is faulted and cannot be reused. Tap Respring, then Initialize RemoteCall again.")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(HoudiniTheme.orange)
                    }
                    if RemoteCall.isLiveContainerRuntime() && !RemoteCall.isLiveProcessRuntime() {
                        Text("RemoteCall needs a PAC-enabled LiveContainer launch context. The main exploit may still work when RemoteCall is unavailable.")
                            .font(.footnote)
                            .foregroundStyle(HoudiniTheme.secondaryText)
                    }
                    Text("RemoteCall is relatively unstable and may not work properly.")
                        .font(.footnote)
                        .foregroundStyle(HoudiniTheme.secondaryText)
                    if isIOS16() {
                        Text("iOS 16 tip: Open Control Center after tapping Initialize RemoteCall. This significantly improves the success rate and speed.")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(HoudiniTheme.orange)
                        Text("If initialization fails after about 2 minutes, respring, relaunch Lara, and try again.")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(.red)
                    }
                }
            }
            #endif
        }
    }

    private var actionsCard: some View {
        HoudiniCard {
            VStack(alignment: .leading, spacing: 12) {
                HoudiniCardHeader(title: "Actions", systemImage: "wrench.and.screwdriver.fill", tint: HoudiniTheme.cyan)
                HStack(spacing: 10) {
                    HoudiniActionButton(title: "Respring", systemImage: "arrow.clockwise.circle.fill") {
                        mgr.respring()
                    }
                    HoudiniActionButton(title: "Panic!", systemImage: "exclamationmark.octagon.fill", style: .danger) {
                        mgr.panic()
                    }
                }
                if isdebugged() {
                    HoudiniActionButton(title: "Detach Debugger", systemImage: "ladybug.fill") {
                        exit(0)
                    }
                }
            }
        }
    }

    @ViewBuilder private var debugCard: some View {
        if weonadebugbuild_pjbweouttahereexclamationmark && mgr.dsready {
            HoudiniCard {
                VStack(alignment: .leading, spacing: 10) {
                    HoudiniCardHeader(title: "Debug Only", systemImage: "ant.fill", tint: HoudiniTheme.orange)
                    HoudiniInfoRow(label: "kernel_base", value: String(format: "0x%llx", mgr.kernbase))
                    HoudiniInfoRow(label: "kernel_slide", value: String(format: "0x%llx", mgr.kernslide))
                }
            }
        }
    }

    private func fetchSignedProfile() {
        guard !fetchingProfile else { return }
        fetchingProfile = true
        RemoteProfileUpdater.shared.refreshProfile { ok, status in
            DispatchQueue.main.async {
                offsets_init()
                mgr.profileReady = lara_profile_ready()
                fetchingProfile = false
                print("[profileui] fetch result=\(ok ? 1 : 0) status=\(status) ready=\(mgr.profileReady ? 1 : 0)")
                fflush(stdout)
            }
        }
    }
}

// Separate observer so a new stdout line invalidates only the log card,
// not the whole Applying screen (and the other tab's retained views).
private struct InlineLogsView: View {
    @ObservedObject private var logger = globallogger
    @AppStorage("logsdisplaymode") private var selectedlogsdisplaymode: logsdisplaymode = .toolbar
    @AppStorage("loggerNoBS") private var loggernobs: Bool = true

    var body: some View {
        if selectedlogsdisplaymode == .content {
            HoudiniCard {
                VStack(alignment: .leading, spacing: 10) {
                    HoudiniCardHeader(title: "Logs", systemImage: "terminal.fill", tint: HoudiniTheme.green)
                    ScrollView {
                        if loggernobs {
                            let combined = logger.logs.joined(separator: "\n")
                            Text(combined)
                                .font(.system(size: 12, design: .monospaced))
                                .lineSpacing(1.5)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .onTapGesture {
                                    UIPasteboard.general.string = combined
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }
                        } else {
                            LazyVStack(alignment: .leading, spacing: 4) {
                                ForEach(Array(logger.logs.enumerated()), id: \.offset) { _, log in
                                    Text(log)
                                        .font(.system(size: 12, design: .monospaced))
                                        .lineSpacing(1.5)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .textSelection(.enabled)
                                        .onTapGesture {
                                            UIPasteboard.general.string = log
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        }
                                }
                            }
                        }
                    }
                    .frame(height: 240)
                    .padding(10)
                    .background(Color.black.opacity(0.30), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(HoudiniTheme.stroke, lineWidth: 0.5))

                    HStack(spacing: 10) {
                        HoudiniActionButton(title: "Copy All", systemImage: "doc.on.doc.fill") {
                            UIPasteboard.general.string = logger.logs.joined(separator: "\n\n")
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        }
                        HoudiniActionButton(title: "Clear", systemImage: "trash.fill", style: .danger) {
                            logger.clear()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(laramgr())
        .houdiniScreen()
}
