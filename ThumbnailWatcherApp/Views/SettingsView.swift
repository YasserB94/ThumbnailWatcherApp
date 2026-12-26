//
//  SettingsView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var settings: AppSettings

    
    @State private var confirmClear = false
    @State private var showError = false
    @State private var errorMessage = ""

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
            
            Section {
                Button("Clear diagnostic history…", role: .destructive) {
                    confirmClear = true
                }
                .confirmationDialog(
                    "Clear all diagnostic history?",
                    isPresented: $confirmClear
                ) {
                    Button("Clear history", role: .destructive) {
                        clearDiagnostics()
                    }

                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("All recorded incidents and file statistics will be permanently removed. Your actual files will remain untouched.")
                }
            } header: {
                Text("Diagnostics")
            } footer: {
                Text("Remove all collected diagnostic information and start with a clean history.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .alert("Unable to clear diagnostics", isPresented: $showError) {
            Button("OK") {}
        } message: {
            Text(errorMessage)
        }
    }
    private func clearDiagnostics() {
        do {
            // Fetch and remove relationships
            let entries = try modelContext.fetch(
                FetchDescriptor<DiagnosticEntry>()
            )

            let files = try modelContext.fetch(
                FetchDescriptor<DetectedFile>()
            )

            for entry in entries {
                entry.detectedFiles.removeAll()
            }

            // Delete entries
            for entry in entries {
                modelContext.delete(entry)
            }

            for file in files {
                modelContext.delete(file)
            }

            try modelContext.save()
        } catch {
            modelContext.rollback()
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

#Preview {
    SettingsView(settings: AppSettings())
}
