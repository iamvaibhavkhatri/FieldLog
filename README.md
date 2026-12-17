# FieldLog

A two-screen SwiftUI app for logging shop visits without a connection. Save writes to SwiftData first. A visit can stay pending through a restart and upload later.

## Screen recordings

| Walkthrough | What to watch for |
| --- | --- |
| [Fresh install (30s)](Docs/FieldLog.mp4) · [Download MP4](https://raw.githubusercontent.com/iamvaibhavkhatri/FieldLog/main/Docs/FieldLog.mp4) | Save River Market offline, reopen the app and see the pending visit sync after reconnecting. |
| [Visit history (24s)](Docs/VisitHistory.mp4) · [Download MP4](https://raw.githubusercontent.com/iamvaibhavkhatri/FieldLog/main/Docs/VisitHistory.mp4) | Expand earlier dates, add City Mart today and see the older section stay open while today’s totals update. |

## Run

Use Xcode 26 or later with an installed iPhone simulator running iOS 18 or later. No signing account, package downloads or server are needed.

```sh
make run
```

The script prefers a booted iPhone. Set `DEVICE_ID` to select a specific simulator. You can also open `FieldLog.xcodeproj`, choose the shared FieldLog scheme and press Run.

## Visit history

Today stays open and the summary counts only today’s visits. Tap a previous date to expand or collapse its visits. Dates and shops are ordered newest first. Adding a visit keeps expanded dates open.

<img src="Docs/Dashboard.png" width="300" alt="Today's synced visit above two visits from an expanded previous date">

## Try an outage

1. Log a visit. Enter a shop, choose an outcome and optionally add a note. Watch the row change to **Synced**.
2. Open the **…** menu and enable **Simulate Offline**. Save another visit.
3. Terminate FieldLog and reopen it. The second visit should still say **Pending sync**.
4. Turn off **Simulate Offline**. The same row should sync automatically. Pull down to request another pass.

On a phone, you can also leave **Simulate Offline** off and disable Wi-Fi and cellular data. Wait for **No network connection**, save a visit and restore either connection. Previously synced visits keep their status.

FieldLog waits for iOS to report a usable network path through NWPathMonitor. Losing that path pauses uploads and retries. The simulation switch forces offline mode even if the device has a network path, including across launches. The local stub acknowledges after one second without sending any data. A usable path does not guarantee internet access or a reachable server, so Wi-Fi without upstream internet can still produce a simulated success.

## How it works

- **Features** groups VisitDashboard and LogVisit by screen, each with its own model, view model and SwiftUI views. AppRootView presents the sheet and coordinates the refresh after a save.
- **Shared** defines the value-type Visit and the VisitRepository contract. The features never read SwiftData objects.
- **Core** owns navigation, the stub client, sync and persistence. SwiftDataVisitRepository maps VisitEntity to Visit, explicitly saves changes and rolls back a failed write. The form stays open if saving fails.

The dashboard groups visits by the start of each local calendar day. Sync reads every unsynced visit, oldest first, including prior days. The stored visits are the queue. Only the active upload ID lives in memory, so an interrupted upload remains eligible on restart.

One worker handles uploads. A request made during a pass schedules another fetch. On transient failure the service retries after 2, 4 and 8 seconds, then waits for a new trigger. Saving, returning to the foreground, restoring connectivity and pulling to refresh all trigger sync.

## Verification

```sh
make test
```

Four Swift Testing cases cover reading a saved visit in a fresh context, grouping visits across midnight as new ones arrive, handling offline starts and interrupted uploads, and recovering an older visit after a failed upload without resending it after success. A scripted client makes the failure repeatable without sleeping.

Both recordings use the iPhone 17 simulator with shorter pauses. The first starts with an empty store and uses **Simulate Offline**. The second includes six sample visits across three previous dates. Sample data is confined to the recording build.

Built with Xcode 26.6 and exercised on an iPhone 17 simulator running iOS 26.5. The deployment target is iOS 18.0. An iOS 18 runtime was unavailable locally.

## What I’d change next

For a real backend I’d make the server deduplicate by visit UUID. If the server accepts a visit but the app closes before saving the acknowledgement, the next attempt must be safe. The stub cannot prove that guarantee. Sync currently runs only while the app is active. Photos are out of scope.

## Development

I used Codex to plan, implement and verify the app. I chose feature-based MVVM, a repository boundary and a deterministic offline switch. Each feature was developed in small commits and squash-merged into main. The feat branches retain the intermediate changes.
