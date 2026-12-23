//
//  WatcherViewModel.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import Foundation
import Observation
import ThumbnailWatch

@MainActor
@Observable
final class WatcherViewModel {
    private let watcher: ThumbnailWatcher
    
    init(watcher:ThumbnailWatcher? = nil){
        let watcher = watcher ?? ThumbnailWatcher(
            onTerminated: { terminatedProcesses in
                print("Terminated \(terminatedProcesses.count) processes:")
                for p in terminatedProcesses {
                    print(" \(p.info.name)")
                }
            },
            onBeforeTerminationCallback: { process, filePaths in
                print("About to terminate process: \(process.name)")
                print(" Open files: ")
                for f in filePaths {
                    print("    \(f)")
                }
            },
            terminationThreshold: 5,
            processNames: ["bat"]
        )
        self.watcher = watcher
    }
    
    func start() {
    print("Start")
      Task {
        do {
          try await watcher.start()
        } catch is CancellationError {
          // Intentionally stopped.
        } catch {
          print("Monitoring failed: \(error)")
        }
      }
    }
    

}
