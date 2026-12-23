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
    // TODO: Setting
    private(set) var processTerminationTreshold = 9
    private let watcher: ThumbnailWatcher
    
    private(set) var isWatching = false
    private(set) var observedProcessCount = 0
    
    
    
    init(watcher:ThumbnailWatcher? = nil) throws{
        if let watcher = watcher {
            self.watcher = watcher
            return
        }
        self.watcher = try ThumbnailWatcher(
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
            // TODO: Setting
            terminationThreshold: 9,
            processNames: ["bat"]
        )
        
        
    }
    
    deinit {
      let watcher = self.watcher

      Task {
        await watcher.stop()
      }
    }
    
    func start() {
        guard !isWatching else {
            // TODO: Throw here
            return;
        }
        isWatching = true
      Task { [weak self, watcher] in
          defer {
              self?.isWatching = false
          }
        do {
          try await watcher.start()
        } catch is CancellationError {
          // Intentionally stopped.
        } catch {
          print("Monitoring failed: \(error)")
        }
      }
    }
    
    func stop() async {
        await watcher.stop()
    }
    
    func refreshObservedProcesscount() async {
        // TODO: Watcher.onSnapshotUpdate ?
        let snapshot = await watcher.processesSnapshot
        self.observedProcessCount = snapshot.count
    }
}
