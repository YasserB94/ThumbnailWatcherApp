# ThumbnailWatcher

ThumbnailWatcher is a macOS menu bar app that helps you find documents associated with runaway Quick Look thumbnail generation. When too many thumbnail processes build up, it force-quits them and records which files they had open.

If your Mac slows down while you work with Microsoft Office files, check which workbooks or documents appear across multiple incidents. That can help you decide which files to investigate or re-save. ThumbnailWatcher is a workaround for the slowdown. It doesn't fix the underlying cause.

## Install

Requires **macOS 14.6 or later** on Apple silicon or Intel.

> [!WARNING]
> Monitoring starts automatically on first launch. Every 5 seconds, ThumbnailWatcher counts `WebThumbnailExtension`, `OfficeThumbnailExtension`, and `WebThumbnailExtension Web Content` processes together. If it finds 10 or more, it attempts to force-quit **all matching processes** using `SIGKILL`. This can interrupt legitimate thumbnail generation.

1. Open [GitHub Releases](https://github.com/YasserB94/ThumbnailWatcherApp/releases/latest). Under **Assets**, download **ThumbnailWatcherApp.zip**. The **Source code** archives are for developers.
2. Double-click the ZIP in Finder, then drag **ThumbnailWatcherApp.app** to **Applications**.
3. Open **ThumbnailWatcherApp** from Applications and look for the desk lamp in the menu bar.

> [!IMPORTANT]
> The release build isn't signed with an Apple Developer ID or notarized. macOS may block it from opening. Review [Apple’s guidance on opening apps from unidentified developers](https://support.apple.com/en-us/102445) and proceed only if you trust the app and its source.

## Find and use the menu bar app

<img src="art/menubaricon.webp" width="37" alt="Desk lamp icon in the macOS menu bar"> **Click the desk lamp** near the top-right corner of your screen. ThumbnailWatcher runs in the menu bar, so you won't see a Dock icon or a main window when it launches.

| Monitoring active | Monitoring stopped |
| --- | --- |
| <img src="art/menubarwindow_monitoring-active.webp" width="290" alt="Menu showing a green status dot and Stop monitoring"> | <img src="art/menubarwindow.webp" width="290" alt="Menu showing a gray status dot and Start monitoring"> |
| Choose **Stop monitoring** to pause checks and keep the app open. | Choose **Start monitoring** to resume checks. |

In either state, choose **Open Diagnostics** to review past incidents or **Settings** to adjust monitoring. **Quit Application** stops monitoring and removes the lamp from the menu bar until you reopen the app.

## Monitoring settings

| Setting | What it controls |
| --- | --- |
| Open at login | Opens ThumbnailWatcher when you sign in to macOS. |
| Start monitoring on launch | Starts checking processes whenever the app opens. Enabled by default. |
| Process limit | Sets the maximum combined count allowed, from 5 to 20. The default is **9**. |
| Check interval | Sets the time between checks, from 1 to 60 seconds. The default is **5 seconds**. |

For example, six web and three Office thumbnail processes are within the default limit. If a tenth is present at the next check, the watcher attempts to stop all ten.

<img src="art/settings.webp" width="390" alt="Settings for login, monitoring, process limit, check interval, and diagnostic history">

## Investigate a recurring problem

Click the desk lamp and choose **Open Diagnostics**. Each time the watcher finds more processes than the limit allows, it groups the processes it terminates into one incident.

### Files

Start with **Files** to see which documents turn up repeatedly. **Incidents** counts separate events, while **Occurrences** counts how many process records mention the file. A workbook open in six processes during one incident contributes one incident and six occurrences.

Filter by **Office**, **Excel**, **Word**, or **PDF** and choose **Open in Finder** to locate a file. Repeated appearances are a clue. They don't prove the document caused the problem.

![Files ranked by incident count with first and last detection dates](art/diagnostic_filestab.webp)

### History

Select a process to inspect its PID, memory use, CPU time, and open files. A helper matched by its display name may appear here under its system process name.

An incident can show **0 files** even when the watcher successfully sent the termination signal. Only files still open and accessible at the time of inspection can appear here.

The screenshot shows a test run with `gtail`.

![History with a selected process and its open files](art/diagnostics_processestab_withdetail.webp)

### Diagnostic data

ThumbnailWatcher stores process details and file paths locally using SwiftData. At launch and every 24 hours while running, it removes entries older than 30 days and file records with no remaining entries.

To remove all records sooner, choose **Settings → Clear diagnostic history…**. Clearing history leaves the original files untouched.

## Build from source

The project was last updated with Xcode 27.3 and uses the [ThumbnailWatcher Swift package](https://github.com/YasserB94/ThumbnailWatcher).

1. Open `ThumbnailWatcherApp.xcodeproj` in Xcode and let Swift Package Manager resolve the dependency.
2. Select the **ThumbnailWatcherApp** scheme and **My Mac**. Choose your signing team if Xcode asks, then press **⌘R**.
3. [Click the desk lamp in the menu bar](#find-and-use-the-menu-bar-app) to check monitoring status.

## AI disclosure

AI-assisted tools were used during development, code review and documentation.
