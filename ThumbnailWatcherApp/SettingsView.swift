//
//  SettingsView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI

import SwiftUI

struct SettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        Form {
            Section {
                Toggle(
                    "Start monitoring on launch",
                    isOn: $settings.monitoringOnLaunch
                )
            } footer: {
                Text("Automatically start monitoring on launch.")
            }

            Section {
                Stepper(
                    "Process limit: \(settings.terminationThreshold)",
                    value: $settings.terminationThreshold,
                    in: 1...50
                )
            } footer: {
                Text("When \(settings.terminationThreshold + 1) processes are found all will be stopped.")
            }

            Section {
                Stepper(
                    "Check interval: \(settings.monitoringInterval) seconds",
                    value: $settings.monitoringInterval,
                    in: 1...60
                )
            } footer: {
                Text("How often to check for running processes.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
    }
}

#Preview {
    SettingsView(settings: AppSettings())
}
