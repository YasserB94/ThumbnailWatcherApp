//
//  MenubarView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI

struct MenubarView: View {
    let vm:WatcherViewModel
    @Environment(\.openWindow) private var openWindow
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            monitorStatus
            Divider()
            monitorToggle
            
            Divider()
            Button("Open Diagnostics...") {
                // Menu bar app is background - bring to foreground so the window is visible
                NSApplication.shared.activate()
                openWindow(id: "diagnostics")
            }
            quitButton
        }
        .padding()
        .frame(width: 260)
    }
    var monitorStatus: some View {
        HStack {
            Circle()
                .fill(vm.isWatching ? Color.green : Color.secondary)
                .frame(width: 8, height: 8)
            
            Text(vm.isWatching ? "Monitoring active" : "Monitoring stopped")
                .foregroundStyle(.secondary)
        }
    }
    
    var monitorToggle: some View {
        Button {
            if vm.isWatching {
                Task {
                    await vm.stop()
                }
            } else {
                vm.start()
            }
        } label: {
            Label(
                vm.isWatching ? "Stop monitoring" : "Start monitoring",
                systemImage: vm.isWatching ? "stop.fill" : "play.fill"
            )
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(vm.isWatching ? .red : .accentColor)
    }
    
    var quitButton: some View {
        Button("Quit ThumbnailWatcher") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
        .buttonStyle(.plain)
    }
}

#Preview {
    MenubarView(vm: WatcherViewModel())
}
