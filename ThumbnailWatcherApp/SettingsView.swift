//
//  SettingsView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("monitoringOnLaunch")
    private var monitoringOnLaunch = true
    
    @AppStorage("maxNumberOfProcesses")
    private var maxNumberOfProcesses = 10
    
    
   
    
    // FIXME: Text cut off by window width
    var body: some View {
        Form {
            Section("Monitoring"){
                Toggle(
                    "Start monitoring when the application launches",
                    isOn: $monitoringOnLaunch
                )
            }
        }.padding()
        
    }
}

#Preview {
    SettingsView()
}
