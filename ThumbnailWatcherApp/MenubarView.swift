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
        VStack(spacing: 8) {
            monitorStatus
            Divider()
            VStack(spacing: 8){
                monitorToggle
                diagnosticWindowToggle
                quitButton
            }
        }
        .padding()
        .frame(width: 260)
    }
    var monitorStatus: some View {
        VStack{
            HStack {
                Circle()
                    .fill(vm.isWatching ? Color.green : Color.secondary)
                    .frame(width: 8, height: 8)
                
                Text(vm.isWatching ? "Monitoring active" : "Monitoring stopped")
                    .foregroundStyle(.secondary)
                
            }
            if(vm.isWatching){
                Text("\(vm.observedProcessCount) / \(vm.observedProcessCount)")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .task {
            await vm.refreshObservedProcesscount()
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
            HStack{
                Label(
                    vm.isWatching ? "Stop monitoring" : "Start monitoring",
                    systemImage: vm.isWatching ? "stop.fill" : "play.fill"
                )
                Spacer()
                Text("⌘T")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(vm.isWatching ? .red : .accentColor)
        .keyboardShortcut("t")
    }
    
    var diagnosticWindowToggle: some View {
        Button{
            // Menu bar app is background - bring to foreground so the window is visible
            NSApplication.shared.activate()
            openWindow(id: "diagnostics")
        } label: {
            HStack {
                Label("Open Diagnostics", systemImage: "ladybug.fill")
                Spacer()
                Text("⌘D")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth:.infinity)
            
        }
        .buttonStyle(.borderedProminent)
        .keyboardShortcut("d")
    }
    
    var quitButton: some View {
        Button {
            NSApplication.shared.terminate(nil)
        }label: {
            HStack{
                Label("Quit ThumbnailWatcher", systemImage: "escape")
                    .frame(maxWidth: .infinity)
Spacer()
                Text("⌘Q")
                    .foregroundStyle(.secondary)

            }
        }
        .keyboardShortcut("q")
    }
}

#Preview {
    MenubarView(vm: WatcherViewModel())
}
