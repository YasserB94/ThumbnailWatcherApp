# ThumbnailWatcher
ThumbnailWatcher is a macOS menu bar app designed to help investigate
and mitigate runaway thumbnail generation processes.

When working with certain documents, particularly Microsoft Office
files, thumbnail processes can accumulate, causing excessive CPU usage
and making macOS unresponsive.

ThumbnailWatcher monitors these processes, automatically force-quits
them when they exceed a configurable limit, and records which files
they had open to help identify potentially problematic documents.

> [!NOTE]
> ThumbnailWatcher is a workaround and diagnostic tool. It does not
> resolve the underlying cause of the thumbnail generation issue.


> [!WARNING]
> Monitoring starts on first launch. By default, if the combined count of `WebThumbnailExtension` and `OfficeThumbnailExtension` reaches 10 or more at a check, the watcher attempts to force-quit **all matching processes** using `SIGKILL`.

## Goal
Identify Microsoft Office files that choke the Quicklook preview generaiton on macOS to be able to remove/re-save them.

## Installation

Requires macOS 14.6 or later.

1. Download the latest ZIP from [Releases](../../releases).
2. Extract the archive.
3. Move ThumbnailWatcherApp to your Applications folder.
4. Launch the application.

> [!IMPORTANT]
> The application is not signed with an Apple Developer ID or notarized.
> macOS may prevent it from opening. Only proceed if you trust the
> application and its source.
>
> See [Apple's instructions](https://support.apple.com/en-us/102445)
> for opening applications from unidentified developers.

## Monitoring settings

The watcher checks the combined count of matching processes every **5 seconds** by default. With a limit of **9**, six web and three Office thumbnail processes can run together. If a tenth is present at the next check, the watcher attempts to stop all ten.

| Setting | What it controls |
| --- | --- |
| Open at login | Launches the app when you sign in to macOS. |
| Start monitoring on launch | Starts checking processes whenever the app opens. Enabled by default. |
| Process limit | Allows 5–20 matching processes before the next match triggers termination. |
| Check interval | Sets the time between checks, from 1 to 60 seconds. |

<img src="art/settings.webp" width="390" alt="Settings for login, monitoring, process limit, check interval, and diagnostic history">

## Investigate a recurring problem

Choose **Open Diagnostics** from the menu bar. Each time the watcher exceeds the limit, it groups the processes it terminates into one incident.

### Files

Start here to see which documents turn up repeatedly. **Incidents** counts separate events, while **Occurrences** counts how many process records mention the file.
A workbook open in six processes during one incident contributes one incident and six occurrences.

Filter by Office, Excel, Word, or PDF and use **Open in Finder** to locate a file. 
Repeated appearances are a clue. They don't prove the document caused the problem.

![Files ranked by incident count with first and last detection dates](art/diagnostic_filestab.webp)

### History

Select a process to inspect its PID, memory use, CPU time, and the files it had open. A file that closed before the check may be missing. The screenshots use `gtail` as a test process.

![History with a selected process and its open files](art/diagnostics_processestab_withdetail.webp)

### Diagnostic data

ThumbnailWatcher stores process details and file paths locally using SwiftData. At launch and every 24 hours while running, it removes entries older than 30 days and file records with no remaining entries.

To remove all records sooner, choose **Settings → Clear diagnostic history…**. Clearing history leaves the original files untouched.

## Build and run using XCode

The app targets macOS 14.6 or later. The project was last updated with Xcode 27.3 and uses the [ThumbnailWatcher Swift package](https://github.com/YasserB94/ThumbnailWatcher).

1. Open `ThumbnailWatcherApp.xcodeproj` in Xcode and let Swift Package Manager resolve the dependency.
2. Select the **ThumbnailWatcherApp** scheme and **My Mac**. Choose your signing team if Xcode asks, then press **⌘R**.
3. Click the desk lamp <img src="art/menubaricon.webp" width="37" alt="ThumbnailWatcher menu bar icon"> in the menu bar to check monitoring status, pause monitoring, or open Diagnostics.

| Monitoring stopped | Monitoring active |
| --- | --- |
| <img src="art/menubarwindow.webp" width="290" alt="Menu with Start monitoring"> | <img src="art/menubarwindow_monitoring-active.webp" width="290" alt="Menu with Stop monitoring"> |
\

## Limitations

- Legitimate bursts of thumbnail generation may trigger termination.
- Only files that are still open and accessible during inspection
  can be recorded.
- Frequently detected files are potential suspects. Their presence
  does not establish causality.
- Monitoring stops when the application quits.

## AI Disclosure
- AI was used for documentation and review purposes.
