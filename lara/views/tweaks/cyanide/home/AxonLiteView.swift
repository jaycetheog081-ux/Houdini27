//
//  AxonLiteView.swift
//  lara-f2 — Cyanide Home/SpringBoard port (AGPL-3.0, kolbicz/Cyanide)
//
//  Axon Lite groups Notification Center notifications by app with a live
//  RemoteCall polling loop. While running, laramgr keeps the SpringBoard
//  RemoteCall and Terminus carrier alive in the background (silent audio
//  keep-alive, same method as Cyanide's DSKeepAlive); stopping Axon Lite runs
//  the normal background teardown again.
//

import SwiftUI
import Combine

final class AxonLiteController: ObservableObject {
    @Published var running = false
    @Published var status = ""
    @Published var tick = 0
    private var flag = false
    private let lock = NSLock()

    private func isFlagSet() -> Bool {
        lock.lock(); defer { lock.unlock() }
        return flag
    }

    func start(mgr: laramgr) {
        guard !running else { return }
        guard mgr.rcready, let proc = mgr.sbProc else {
            Alertinator.shared.alert(title: L("RemoteCall Not Ready"),
                                     body: L("Initialize RemoteCall on SpringBoard first (Applying tab)."))
            return
        }
        lock.lock(); flag = true; lock.unlock()
        running = true
        status = L("Running. Background hold active.")
        mgr.axonLiteBackgroundHold = true
        AudioKeepAlive.shared.start()
        CyanideHomeRuntime.bootstrap()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            ch_remote_set_session(proc)
            var localTick = 0
            while self.isFlagSet() {
                let ok = ch_axonlite_apply()
                localTick += 1
                if localTick <= 2 || localTick % 10 == 0 {
                    DispatchQueue.main.async {
                        self.tick = localTick
                        self.status = ok ? LF("Running (tick %d).", localTick)
                                         : LF("Running (tick %d), waiting for Notification Center.", localTick)
                    }
                }
                usleep(700_000)
            }
            if mgr.rcready, let current = mgr.sbProc {
                ch_remote_set_session(current)
                _ = ch_axonlite_stop()
            } else {
                ch_axonlite_forget()
            }
            DispatchQueue.main.async {
                self.running = false
                self.status = L("Stopped.")
                mgr.logmsg("(ch) Axon Lite stopped")
                AudioKeepAlive.shared.stop()
                mgr.releaseAxonLiteBackgroundHold()
            }
        }
    }

    func stop() {
        guard running else { return }
        lock.lock(); flag = false; lock.unlock()
        status = L("Stopping…")
    }

    func resetSelection(mgr: laramgr) {
        CyanideHomeRuntime.runSpringBoard(mgr, name: "Axon Lite reset selection") {
            ch_axonlite_reset_selection()
        } completion: { ok in
            self.status = ok ? L("Selection reset to All.") : L("Reset failed.")
        }
    }
}

struct AxonLiteView: View {
    @ObservedObject var mgr: laramgr
    @StateObject private var controller = AxonLiteController()

    var body: some View {
        List {
            Section(header: HeaderLabel(text: "Axon Lite", icon: "bell.badge"),
                    footer: Text("Groups Notification Center notifications by app with a filter strip and coalesced expansion. While Axon Lite runs, lara keeps its SpringBoard connection alive in the background with a silent audio session so the bar stays usable in Notification Center. Warning: this keeps the exploit runtime active while lara is backgrounded — force-quitting lara while Axon Lite runs can reboot the device. Stop Axon Lite before leaving lara. A respring restores normal notifications.")) {
                CyanideHomeRunButton(title: controller.running ? "Stop Axon Lite" : "Start Axon Lite",
                                     systemImage: controller.running ? "stop.circle" : "play.circle",
                                     disabled: !mgr.rcready, running: false) {
                    if controller.running { controller.stop() } else { controller.start(mgr: mgr) }
                }
                Button {
                    controller.resetSelection(mgr: mgr)
                } label: {
                    Text(L("Reset Selection to All"))
                }
                .disabled(!mgr.rcready || !controller.running)
            }
            CyanideHomeStatusBanner(text: controller.status)
        }
        .navigationTitle("Axon Lite")
        .houdiniListScreen()
        .onAppear { CyanideHomeRuntime.bootstrap() }
        .onDisappear { controller.stop() }
    }
}
