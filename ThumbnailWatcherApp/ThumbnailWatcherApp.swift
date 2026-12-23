//
//  ThumbnailWatcherApp.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI

@main
struct ThumbnailWatcherApp: App {
    var body: some Scene {
        MenuBarExtra("ThumbnailWatcher", systemImage: "lamp.desk", content:{
            Text("Hello World")
                .padding()
        })
        .menuBarExtraStyle(.window)
    }
}
