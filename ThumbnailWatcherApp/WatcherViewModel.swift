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
    
    private(set) var isWatching = false
    private(set) var observedProcessCount = 0
    
    init(watcher: ThumbnailWatcher){
        self.watcher = watcher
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
            fatalError("Monitoring Failed: \(error.localizedDescription)")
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
