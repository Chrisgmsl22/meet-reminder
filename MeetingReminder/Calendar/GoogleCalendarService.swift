import Foundation

@MainActor
final class GoogleCalendarService: ObservableObject {
    @Published var events: [CalendarEvent] = []
    @Published var isStale = false

    private let authManager: GoogleAuthManager
    private var pollingTimer: Timer?

    private static let calendarBaseURL = "https://www.googleapis.com/calendar/v3"

    init(authManager: GoogleAuthManager) {
        self.authManager = authManager
    }

    func startPolling() {
        fetchEvents()
        pollingTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.fetchEvents()
            }
        }
    }

    func stopPolling() {
        pollingTimer?.invalidate()
        pollingTimer = nil
    }

    private func fetchEvents() {
        Task {
            guard let token = authManager.accessToken else { return }

            let now = Date()
            let twoHoursLater = now.addingTimeInterval(2 * 60 * 60)
            let formatter = ISO8601DateFormatter()

            var components = URLComponents(string: "\(Self.calendarBaseURL)/calendars/primary/events")!
            components.queryItems = [
                URLQueryItem(name: "timeMin", value: formatter.string(from: now)),
                URLQueryItem(name: "timeMax", value: formatter.string(from: twoHoursLater)),
                URLQueryItem(name: "singleEvents", value: "true"),
                URLQueryItem(name: "orderBy", value: "startTime"),
            ]

            var request = URLRequest(url: components.url!)
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

            do {
                let (data, response) = try await URLSession.shared.data(for: request)

                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
                    if await authManager.refreshAccessToken() {
                        fetchEvents()
                    }
                    return
                }

                self.events = Self.parseEventsResponse(data: data)
                self.isStale = false
            } catch {
                print("Calendar fetch failed: \(error)")
                self.isStale = true
            }
        }
    }

    static func parseEventsResponse(data: Data) -> [CalendarEvent] {
        do {
            let response = try JSONDecoder().decode(GoogleCalendarEventsResponse.self, from: data)
            return (response.items ?? []).map { CalendarEvent(from: $0) }
        } catch {
            print("Parse error: \(error)")
            return []
        }
    }
}
