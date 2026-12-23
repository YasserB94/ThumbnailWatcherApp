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
    @Environment(\.openSettings) private var openSettings
    
    var body: some View {
        VStack(spacing: 8) {
            monitorStatus
            Divider()
            VStack(spacing: 8){
                MenubarButtonView(
                    title: vm.isWatching ? "Stop monitoring" : "Start monitoring",
                    sysImage: vm.isWatching ? "stop.fill" : "play.fill",
                    shortcut:("T")
                ){
                    guard vm.isWatching else {
                        vm.start()
                        return
                    }
                    Task {
                        await vm.stop()
                    }
                }
                .tint(vm.isWatching ? .red : .accentColor)
                .buttonStyle(.borderedProminent)
                MenubarButtonView(
                    title: "Open Diagnostics",
                    sysImage: "ladybug.fill",
                    shortcut:"D"
                ){
                    // Menu bar app is background - bring to foreground so the window is visible
                    NSApplication.shared.activate()
                    openWindow(id: "diagnostics")
                }
            }
            MenubarButtonView(title: "Settings", sysImage: "gearshape", shortcut: ","){
                NSApplication.shared.activate()
                openSettings()
            }
            MenubarButtonView(
                title: "Quit Application",
                sysImage: "escape",
                shortcut:"Q"
            ){
                NSApplication.shared.terminate(nil)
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
                Text("\(vm.observedProcessCount) / \(vm.processTerminationTreshold + 1)")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .task {
            await vm.refreshObservedProcesscount()
        }
        
    }
    
    
}

#Preview {
    if let vm = try? WatcherViewModel() {
        MenubarView(vm: vm)
    }
}
