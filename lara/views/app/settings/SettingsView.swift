//
//  SettingsView.swift
//  lara
//
//  Created by ruter on 29.03.26.
//

import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum method: String, CaseIterable {
    case vfs = "VFS"
    case sbx = "SBX"
    case hybrid = "Hybrid"
}

enum fmAppsDisplayMode: String, CaseIterable {
    case UUID = "UUID"
    case bundleID = "Bundle ID"
    case appName = "App Name"
}

enum logsdisplaymode: String, CaseIterable {
    case tabs = "In Tabs"
    case toolbar = "In Toolbar"
    case content = "Directly in ContentView"
}

struct SettingsView: View {
    @EnvironmentObject var mgr: laramgr
    
    @AppStorage("selectedMethod") private var selectedMethod: method = .hybrid
    @AppStorage("keepAlive") private var keepAlive: Bool = false
    @AppStorage("stashKRW") private var stashKRW: Bool = false
    @AppStorage("keepSpringBoardRemoteCallAliveIOS16") private var keepSpringBoardRemoteCallAliveIOS16: Bool = false
    
    @State private var showkcachetips: Bool = false
    @State private var stashingKRWNow: Bool = false
    @State private var refreshingProfile: Bool = false
    
    @AppStorage("logsdisplaymode") private var selectedlogdisplaymode: logsdisplaymode = .toolbar
    @AppStorage("loggerNoBS") private var loggerNoBS: Bool = true
    
    @AppStorage("showFMInTabs") private var showFMInTabs: Bool = true
    @AppStorage("selectedFMAppsDisplayMode") private var selectedFMAppsDisplayMode: fmAppsDisplayMode = .appName
    @AppStorage("fmRecursiveSearch") private var fmRecursiveSearch: Bool = false
    
    @AppStorage("rcDockUnlimited") private var rcDockUnlimited: Bool = false
    @AppStorage("appLanguage") private var appLanguage: String = AppLanguage.system.rawValue
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: HeaderLabel(text: "About", icon: "info.circle")) {
                    AppInfoCell()
                    NavigationLink("Credits", destination: CreditsView())
                }

                Section(header: HeaderLabel(text: "Profile", icon: "arrow.triangle.2.circlepath")) {
                    Button {
                        guard !refreshingProfile else { return }
                        refreshingProfile = true
                        RemoteProfileUpdater.shared.refreshProfile { ok, status in
                            DispatchQueue.main.async {
                                refreshingProfile = false
                                Alertinator.shared.alert(
                                    title: ok ? "Profile refreshed" : "Profile refresh failed",
                                    body: "status=\(status)",
                                    showCancel: false
                                ) {}
                            }
                        }
                    } label: {
                        HStack {
                            Text("Refresh profile")
                            Spacer()
                            if refreshingProfile { ProgressView() }
                        }
                    }
                    .disabled(refreshingProfile)
                }
                
                Section(header: HeaderLabel(text: "Exploit", icon: "ant")) {
                    Picker("", selection: $selectedMethod) {
                        ForEach(method.allCases, id: \.self) { method in
                            Text(L(method.rawValue)).tag(method)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    NavigationLink("Modify Offsets", destination: OffsetManagementView())
                }
                
                Section(header: HeaderLabel(text: "Language", icon: "globe"), footer: Text("Changes take effect after restarting lara.")) {
                    Picker("Language", selection: $appLanguage) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang.rawValue)
                        }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: appLanguage) { newValue in
                        AppLanguage.apply(newValue)
                        Alertinator.shared.alert(
                            title: "Language Changed",
                            body: "Restart lara to apply the new language.",
                            showCancel: false,
                            actionLabel: "OK"
                        ) {}
                    }
                }
                
                Section(header: HeaderLabel(text: "App", icon: "gearshape"), footer: Text("If keep alive is enabled, the app will continue running even if it is minimized.")) {
                    Toggle("Keep Alive", isOn: $keepAlive)
                        .onChange(of: keepAlive) { _ in
                            if keepAlive {
                                if !kaenabled { toggleka() }
                            } else {
                                if kaenabled { toggleka() }
                            }
                        }
                    Toggle("Disable Log Dividers", isOn: $loggerNoBS)
                    Picker("Logs Display", selection: $selectedlogdisplaymode) {
                        ForEach(logsdisplaymode.allCases, id: \.self) { mode in
                            Text(L(mode.rawValue)).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section(header: HeaderLabel(text: "File Manager", icon: "folder"), footer: Text("Display Mode lets you change the way app folders get displayed in the file manager.")) {
                    Picker("Display Mode", selection: $selectedFMAppsDisplayMode) {
                        ForEach(fmAppsDisplayMode.allCases, id: \.self) { mode in
                            Text(L(mode.rawValue)).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                    Toggle("Recursive Search in File Manager", isOn: $fmRecursiveSearch)
                    Toggle("Show File Manager in Tabs", isOn: $showFMInTabs)
                }
                
                #if !DISABLE_REMOTECALL
                Section(header: HeaderLabel(text: "RemoteCall", icon: "syringe")) {
                    Toggle("Stash KRW primitives", isOn: $stashKRW)
                        .onChange(of: stashKRW) { enabled in
                            if enabled && isIOS16() {
                                Alertinator.shared.alert(
                                    title: "iOS 16 Warning",
                                    body: "Saving KRW on iOS 16 is currently unstable. If it fails, manually stash KRW a few more times."
                                )
                            }
                        }
                    if isIOS16() {
                        Toggle("Keep SpringBoard RemoteCall alive in background", isOn: $keepSpringBoardRemoteCallAliveIOS16)
                        Text("Warning: If Lara exits while RemoteCall is active, SpringBoard may respring.")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(.red)

                        Button {
                            guard !stashingKRWNow else { return }
                            stashingKRWNow = true
                            mgr.stashKRWToLaunchd { success in
                                stashingKRWNow = false
                                if success {
                                    Alertinator.shared.alert(
                                        title: "KRW Stashed",
                                        body: "KRW primitives were successfully stashed to launchd."
                                    )
                                } else {
                                    let error = mgr.rcLastError ?? "Please try manually stashing KRW a few more times."
                                    Alertinator.shared.alert(
                                        title: "Failed to Stash KRW",
                                        body: error
                                    )
                                }
                            }
                        } label: {
                            if stashingKRWNow {
                                HStack {
                                    Text("Stashing KRW to launchd...")
                                    Spacer()
                                    ProgressView()
                                }
                            } else {
                                Text("Stash KRW to launchd now")
                            }
                        }
                        .disabled(!mgr.dsready || mgr.rcrunning || stashingKRWNow)
                    }
                    Toggle("Allow >10 dock icons", isOn: $rcDockUnlimited)
                }
                #endif
            }
            .navigationTitle("Settings")
            .houdiniListScreen()
        }
    }
    

}
