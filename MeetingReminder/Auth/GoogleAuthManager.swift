import AuthenticationServices
import Foundation
import SwiftUI

@MainActor
final class GoogleAuthManager: NSObject, ObservableObject {
    @Published var isSignedIn = false
    @Published var isLoading = false

    private var authSession: ASWebAuthenticationSession?

    override init() {
        super.init()
        isSignedIn = KeychainHelper.read(
            service: GoogleAuthConfig.keychainService,
            account: GoogleAuthConfig.refreshTokenAccount
        ) != nil
    }

    var accessToken: String? {
        guard let data = KeychainHelper.read(
            service: GoogleAuthConfig.keychainService,
            account: GoogleAuthConfig.accessTokenAccount
        ) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    // MARK: - Sign In

    func signIn() {
        isLoading = true

        var components = URLComponents(string: GoogleAuthConfig.authURL)!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: GoogleAuthConfig.clientID),
            URLQueryItem(name: "redirect_uri", value: GoogleAuthConfig.redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: GoogleAuthConfig.scope),
            URLQueryItem(name: "access_type", value: "offline"),
            URLQueryItem(name: "prompt", value: "consent"),
        ]

        let session = ASWebAuthenticationSession(
            url: components.url!,
            callbackURLScheme: GoogleAuthConfig.callbackScheme
        ) { [weak self] callbackURL, error in
            Task { @MainActor in
                guard let self else { return }
                self.isLoading = false

                if let error {
                    print("Auth error: \(error.localizedDescription)")
                    return
                }

                guard let callbackURL,
                      let code = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?
                          .queryItems?.first(where: { $0.name == "code" })?.value
                else {
                    print("No auth code received")
                    return
                }

                await self.exchangeCodeForTokens(code: code)
            }
        }

        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = false
        session.start()
        self.authSession = session
    }

    // MARK: - Token Exchange

    private func exchangeCodeForTokens(code: String) async {
        let body = [
            "code": code,
            "client_id": GoogleAuthConfig.clientID,
            "redirect_uri": GoogleAuthConfig.redirectURI,
            "grant_type": "authorization_code",
        ]

        guard let tokens = await postTokenRequest(body: body) else { return }
        saveTokens(tokens)
        isSignedIn = true
    }

    func refreshAccessToken() async -> Bool {
        guard let refreshData = KeychainHelper.read(
            service: GoogleAuthConfig.keychainService,
            account: GoogleAuthConfig.refreshTokenAccount
        ), let refreshToken = String(data: refreshData, encoding: .utf8) else {
            isSignedIn = false
            return false
        }

        let body = [
            "refresh_token": refreshToken,
            "client_id": GoogleAuthConfig.clientID,
            "grant_type": "refresh_token",
        ]

        guard let tokens = await postTokenRequest(body: body) else {
            return false
        }
        saveTokens(tokens)
        return true
    }

    // MARK: - Sign Out

    func signOut() {
        KeychainHelper.delete(service: GoogleAuthConfig.keychainService, account: GoogleAuthConfig.accessTokenAccount)
        KeychainHelper.delete(service: GoogleAuthConfig.keychainService, account: GoogleAuthConfig.refreshTokenAccount)
        isSignedIn = false
    }

    // MARK: - Helpers

    private func postTokenRequest(body: [String: String]) async -> TokenResponse? {
        var request = URLRequest(url: URL(string: GoogleAuthConfig.tokenURL)!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = body.map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .data(using: .utf8)

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            return try JSONDecoder().decode(TokenResponse.self, from: data)
        } catch {
            print("Token request failed: \(error)")
            return nil
        }
    }

    private func saveTokens(_ tokens: TokenResponse) {
        if let accessToken = tokens.accessToken?.data(using: .utf8) {
            KeychainHelper.save(
                service: GoogleAuthConfig.keychainService,
                account: GoogleAuthConfig.accessTokenAccount,
                data: accessToken
            )
        }
        if let refreshToken = tokens.refreshToken?.data(using: .utf8) {
            KeychainHelper.save(
                service: GoogleAuthConfig.keychainService,
                account: GoogleAuthConfig.refreshTokenAccount,
                data: refreshToken
            )
        }
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding

extension GoogleAuthManager: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        NSApplication.shared.keyWindow ?? NSWindow()
    }
}

// MARK: - Token Response

private struct TokenResponse: Codable {
    let accessToken: String?
    let refreshToken: String?
    let expiresIn: Int?
    let tokenType: String?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
        case tokenType = "token_type"
    }
}
