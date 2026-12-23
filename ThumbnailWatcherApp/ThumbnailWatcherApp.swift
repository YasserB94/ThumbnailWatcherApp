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
    @State private var settings:AppSettings
    
    
    init() {
        do {
            let vm = try WatcherViewModel()
            self._vm = State(initialValue: vm);
            
            let settings = AppSettings()
            self._settings = State(initialValue: settings)
            
            if settings.monitoringOnLaunch {
                vm.start()
            }

        }catch {
            fatalError("App Boot Failed \(error.localizedDescription)")
        }
    }
    
    var body: some Scene {
        MenuBarExtra("ThumbnailWatcher", systemImage: "lamp.desk"){
            MenubarView(vm:self.vm)
        }
        .menuBarExtraStyle(.window)
        
        Settings{
            SettingsView( settings: self.settings)
        }
        
        Window("Diagnostics", id: "diagnostics") {
            DiagnosticsView()
        }.defaultSize(width:800,height:800)
        
        
    }
}
