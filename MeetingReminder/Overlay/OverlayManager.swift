import AppKit
import Foundation

@MainActor
final class OverlayManager: ObservableObject {
    @Published var isShowingOverlay = false

    private var windows: [OverlayWindow] = []
    private var snoozedEvents: [String: Date] = [:]
    private var dismissedEvents: Set<String> = []

    func showOverlay(for event: CalendarEvent) {
        guard !isShowingOverlay else { return }
        guard !dismissedEvents.contains(event.id) else { return }

        if let snoozeUntil = snoozedEvents[event.id], Date() < snoozeUntil {
            return
        }

        isShowingOverlay = true
        let screens = NSScreen.screens
        let primaryScreen = NSScreen.main ?? screens[0]

        for screen in screens {
            let isPrimary = screen == primaryScreen
            let window: OverlayWindow

            if isPrimary {
                window = OverlayWindow(
                    screen: screen,
                    isPrimary: true,
                    content: OverlayView(
                        event: event,
                        onJoin: { [weak self] in self?.joinMeeting(event) },
                        onSnooze: { [weak self] interval in self?.snoozeMeeting(event, interval: interval) },
                        onDismiss: { [weak self] in self?.dismissMeeting(event) }
                    )
                )
            } else {
                window = OverlayWindow(
                    screen: screen,
                    isPrimary: false,
                    content: SecondaryOverlayView(event: event)
                )
            }

            windows.append(window)
        }
    }

    private func closeAllWindows() {
        for window in windows {
            window.close()
        }
        windows.removeAll()
        isShowingOverlay = false
    }

    private func joinMeeting(_ event: CalendarEvent) {
        if let link = event.meetingLink {
            NSWorkspace.shared.open(link)
        }
        dismissedEvents.insert(event.id)
        closeAllWindows()
    }

    private func snoozeMeeting(_ event: CalendarEvent, interval: TimeInterval) {
        snoozedEvents[event.id] = Date().addingTimeInterval(interval)
        closeAllWindows()
    }

    private func dismissMeeting(_ event: CalendarEvent) {
        dismissedEvents.insert(event.id)
        closeAllWindows()
    }

    func checkForUpcomingMeetings(events: [CalendarEvent], reminderMinutes: Double) {
        for event in events {
            if event.isHappeningSoon(withinMinutes: reminderMinutes) {
                showOverlay(for: event)
                break
            }
        }
    }

    func resetState() {
        dismissedEvents.removeAll()
        snoozedEvents.removeAll()
    }
}
