//
//  DynamicStageLiteView.swift
//  lara — Experimental: floating app windows (Dynamic Stage Lite).
//  Engine ported from Cyanide's stagestrip (AGPL-3.0); uses lara's RemoteCall.
//

import SwiftUI

struct DynamicStageLiteView: View {
    @ObservedObject var mgr: laramgr
    @AppStorage("cy.stage.slots") private var maxSlots: Int = 4
    @State private var status = ""
    @State private var working = false
    @State private var running = false

    var body: some View {
        List {
            Section(header: HeaderLabel(text: L("Options"), icon: "rectangle.stack")) {
                Stepper(LF("Max floating apps: %d", maxSlots), value: $maxSlots, in: 1...4)
            }

            Section(header: HeaderLabel(text: L("Actions"), icon: "wrench.and.screwdriver")) {
                Button {
                    apply()
                } label: {
                    if working {
                        HStack { Text(L("Installing…")); Spacer(); ProgressView() }
                    } else {
                        Label(L("Install Dynamic Stage Lite"), systemImage: "play.fill")
                    }
                }
                .disabled(working || !mgr.rcready)
                Button(role: .destructive) {
                    stop()
                } label: {
                    Label(L("Stop and Clean Up"), systemImage: "stop.fill")
                }
                .disabled(working || !mgr.rcready)
                if !status.isEmpty {
                    Text(status).font(.caption).foregroundColor(.secondary)
                }
            }

            Section(footer: Text(L("Installs a floating picker and app windows in SpringBoard. A respring or Stop removes them. While it runs, lara keeps its SpringBoard connection alive in the background with a silent audio session. Warning: this keeps the exploit runtime active while lara is backgrounded — force-quitting lara while Dynamic Stage Lite runs can reboot the device. Stop it before leaving lara."))) {
                EmptyView()
            }

            CyanideStatusLogBox()
        }
        .navigationTitle("Dynamic Stage Lite")
        .houdiniListScreen()
        .onAppear {
            cySyncVarRW(mgr)
            running = cy_stagestrip_running()
        }
        .onDisappear { running = cy_stagestrip_running() }
    }

    private func apply() {
        guard mgr.rcready, mgr.sbProc != nil else { status = L("RemoteCall on SpringBoard is not ready."); return }
        working = true
        status = L("Installing…")
        let slots = Int32(maxSlots)
        CyanideHomeRuntime.bootstrap()
        CyanideHomeRuntime.runSpringBoardWithSession(mgr, name: "Dynamic Stage Lite", work: { proc in
            let procPtr = Unmanaged.passUnretained(proc).toOpaque()
            let ok = cy_stagestrip_apply(procPtr, slots)
            if ok { cy_stagestrip_start_loop() }
            return ok
        }, completion: { ok in
            working = false
            running = cy_stagestrip_running()
            if ok {
                mgr.stageStripBackgroundHold = true
                AudioKeepAlive.shared.start()
                mgr.logmsg("lifecycle background: Dynamic Stage Lite hold active")
            }
            status = ok ? L("Dynamic Stage Lite installed.") : L("Install failed. Check the log.")
            mgr.logmsg("[DynamicStageLite] apply ok=\(ok) slots=\(slots)")
        })
    }

    private func stop() {
        working = true
        status = L("Stopping…")
        CyanideHomeRuntime.bootstrap()
        CyanideHomeRuntime.runSpringBoardWithSession(mgr, name: "Dynamic Stage Lite stop", work: { proc in
            let procPtr = Unmanaged.passUnretained(proc).toOpaque()
            let ok = cy_stagestrip_stop(procPtr)
            cy_stagestrip_forget()
            return ok
        }, completion: { ok in
            working = false
            running = cy_stagestrip_running()
            AudioKeepAlive.shared.stop()
            mgr.releaseStageStripBackgroundHold()
            status = ok ? L("Stopped.") : L("Stop incomplete; respring to clear.")
            mgr.logmsg("[DynamicStageLite] stop ok=\(ok)")
        })
    }
}
