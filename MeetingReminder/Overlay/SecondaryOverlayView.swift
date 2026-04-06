import SwiftUI

struct SecondaryOverlayView: View {
    let event: CalendarEvent

    var body: some View {
        ZStack {
            Color.black.opacity(0.95)

            Text(event.title)
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
        }
        .ignoresSafeArea()
    }
}
