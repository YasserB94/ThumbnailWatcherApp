//
//  ThumbnailWatcherApp.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI

@main
struct ThumbnailWatcherApp: App {
    @State private var vm:WatcherViewModel
    
    init() {
        self.vm = WatcherViewModel()
        self.vm.start()
    }
    
    init(vm: WatcherViewModel = WatcherViewModel()) {
        self.vm = vm
    }
    
    var body: some Scene {
        MenuBarExtra("ThumbnailWatcher", systemImage: "lamp.desk"){
            MenubarView(vm:self.vm)
        }
        .menuBarExtraStyle(.window)
        
        Window("Diagnostics", id: "diagnostics") {
            DiagnosticsView()
        }.defaultSize(width:800,height:800)
    }
}
