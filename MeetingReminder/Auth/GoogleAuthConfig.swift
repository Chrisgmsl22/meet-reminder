import Foundation

enum GoogleAuthConfig {
    // ⚠️ Replace this — see docs/GCP_SETUP.md for instructions
    static let clientID = "YOUR_CLIENT_ID.apps.googleusercontent.com"

    static let callbackScheme = "com.chrisgmsl22.meetingreminder"
    static let redirectURI = "\(callbackScheme):/oauth2callback"
    static let scope = "https://www.googleapis.com/auth/calendar.readonly"
    static let authURL = "https://accounts.google.com/o/oauth2/v2/auth"
    static let tokenURL = "https://oauth2.googleapis.com/token"

    static let keychainService = "com.chrisgmsl22.MeetingReminder"
    static let accessTokenAccount = "google-access-token"
    static let refreshTokenAccount = "google-refresh-token"
}
