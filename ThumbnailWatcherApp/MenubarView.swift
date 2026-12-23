//
//  MenubarView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI

struct MenubarView: View {
    let vm:WatcherViewModel
    var body: some View {
           VStack(alignment: .leading, spacing: 12) {
               HStack {
                   Circle()
                       .fill(vm.isWatching ? Color.green : Color.secondary)
                       .frame(width: 8, height: 8)

                   Text(vm.isWatching ? "Monitoring active" : "Monitoring stopped")
                       .foregroundStyle(.secondary)
               }
               Divider()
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

               Divider()

               Button("Quit ThumbnailWatcher") {
                   NSApplication.shared.terminate(nil)
               }
               .keyboardShortcut("q")
               .buttonStyle(.plain)
           }
           .padding()
           .frame(width: 260)
       }
}

#Preview {
    MenubarView(vm: WatcherViewModel())
}
