# Meeting Reminder

A macOS menu bar app that shows full-screen, impossible-to-ignore reminders before your meetings start. Inspired by [InYourFace](https://inyourface.app).

## Features

- **Full-screen overlay** across all displays — can't miss it
- **Google Calendar** integration with automatic polling
- **One-click join** for Google Meet and Zoom meetings
- **Snooze** for 5, 20, or 30 minutes
- **Apple Calendar** fallback (optional)
- **Launch at login** support
- Lightweight menu bar app — no dock icon

## Setup

### Prerequisites

- macOS 14 (Sonoma) or later
- Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

### Build

```bash
xcodegen generate
open MeetingReminder.xcodeproj
```

Build and run in Xcode (⌘R).

### Google Calendar

Follow [docs/GCP_SETUP.md](docs/GCP_SETUP.md) to create OAuth credentials and connect your Google Calendar.

## Architecture

See [ACTION_PLAN.md](ACTION_PLAN.md) for the full design spec.
