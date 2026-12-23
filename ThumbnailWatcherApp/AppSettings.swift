//
//  AppSettings.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import Foundation

@MainActor
@Observable
final class AppSettings {
    private let defaults: UserDefaults

    var monitoringOnLaunch: Bool {
        didSet {
            defaults.set(monitoringOnLaunch, forKey: "monitoringOnLaunch")
        }
    }

    var terminationThreshold: Int {
        didSet {
            defaults.set(terminationThreshold, forKey: "terminationThreshold")
        }
    }

    var monitoringInterval: Int {
        didSet {
            defaults.set(monitoringInterval, forKey: "monitoringInterval")
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        defaults.register(defaults: [
            "monitoringOnLaunch": true,
            "terminationThreshold": 9,
            "monitoringInterval": 5
        ])

        self.monitoringOnLaunch = defaults.bool(forKey: "monitoringOnLaunch")
        self.terminationThreshold = defaults.integer(forKey: "terminationThreshold")
        self.monitoringInterval = defaults.integer(forKey: "monitoringInterval")
    }
}
