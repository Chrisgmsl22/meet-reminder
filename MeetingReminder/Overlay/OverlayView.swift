import SwiftUI

struct OverlayView: View {
    let event: CalendarEvent
    let onJoin: () -> Void
    let onSnooze: (TimeInterval) -> Void
    let onDismiss: () -> Void

    @State private var secondsRemaining: Int = 60

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.opacity(0.95)

            VStack(spacing: 24) {
                Text(countdownText)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text(event.title)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(.white)

                Text(timeRangeText)
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.7))

                Spacer().frame(height: 16)

                if event.meetingLink != nil {
                    Button(action: onJoin) {
                        Text("Join Meeting")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }

                Spacer().frame(height: 8)

                HStack(spacing: 16) {
                    snoozeButton(label: "5 min", interval: 5 * 60)
                    snoozeButton(label: "20 min", interval: 20 * 60)
                    snoozeButton(label: "30 min", interval: 30 * 60)
                }

                Spacer().frame(height: 8)

                Button(action: onDismiss) {
                    Text("Dismiss")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
        }
        .ignoresSafeArea()
        .onReceive(timer) { _ in
            let remaining = Int(event.startTime.timeIntervalSinceNow)
            secondsRemaining = max(remaining, 0)
        }
        .onAppear {
            secondsRemaining = max(Int(event.startTime.timeIntervalSinceNow), 0)
        }
    }

    private var countdownText: String {
        if secondsRemaining <= 0 {
            return "Meeting started"
        }
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "Meeting in %d:%02d", minutes, seconds)
    }

    private var timeRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return "\(formatter.string(from: event.startTime)) – \(formatter.string(from: event.endTime))"
    }

    private func snoozeButton(label: String, interval: TimeInterval) -> some View {
        Button(action: { onSnooze(interval) }) {
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.15))
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}
