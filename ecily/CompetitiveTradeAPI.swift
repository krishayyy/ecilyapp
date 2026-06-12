// CompetitiveTradeAPI.swift
// ecily — Client for the executeTrade Cloud Function.
//
// Competitive (challenge & league) trades execute SERVER-SIDE: the client
// sends only symbol + shares, and the function resolves the live market price
// itself before mutating the portfolio with the Admin SDK. Firestore rules
// reject direct client writes to challenge portfolios and league member docs,
// so a modified client cannot fabricate fills at made-up prices
// (docs/report-card.md Trust & Safety #1).
//
// Wire format is the Firebase callable protocol the app already speaks for
// the Groq proxy (see GroqService.callGroqFunction): POST {"data": {...}}
// with a Firebase ID token, success = {"result": {...}},
// failure = {"error": {"message": "...", "status": "..."}}.

import Foundation
import FirebaseAuth

enum CompetitiveTradeAPI {

    /// HTTPS callable endpoint for functions/index.js → executeTrade.
    /// us-central1 matches the existing callGroq deployment region.
    private static let endpoint =
        URL(string: "https://us-central1-ecily-2a679.cloudfunctions.net/executeTrade")

    enum Action: String {
        case challengeBuy, challengeSell, challengeRefresh, leagueBuy, leagueSell
    }

    struct TradeResult: Decodable {
        let price: Double?      // authoritative fill price (buy/sell actions)
        let symbol: String?
        let shares: Double?
        let refreshed: Bool?    // challengeRefresh actions
    }

    /// Executes a competitive trade (or mark-to-market refresh) on the server.
    /// Errors carry teen-readable messages: server-sent messages are written
    /// for the app's audience, and transport failures map to a friendly
    /// fallback — the trade sheet surfaces `localizedDescription` directly.
    @discardableResult
    static func call(
        _ action: Action,
        id: String,
        symbol: String? = nil,
        shares: Double? = nil
    ) async throws -> TradeResult {
        guard let user = Auth.auth().currentUser else { throw SocialError.notSignedIn }
        guard let endpoint else { throw CompetitiveTradeError.network }
        let idToken = try await user.getIDToken()

        var data: [String: Any] = ["action": action.rawValue, "id": id]
        if let symbol { data["symbol"] = symbol }
        if let shares { data["shares"] = shares }

        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 20
        req.httpBody = try JSONSerialization.data(withJSONObject: ["data": data])

        let responseData: Data
        let response: URLResponse
        do {
            (responseData, response) = try await URLSession.shared.data(for: req)
        } catch {
            throw CompetitiveTradeError.network
        }

        struct ErrorEnvelope: Decodable {
            struct Body: Decodable {
                let message: String?
                let status: String?
            }
            let error: Body
        }
        struct ResultEnvelope: Decodable { let result: TradeResult }

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            if let env = try? JSONDecoder().decode(ErrorEnvelope.self, from: responseData),
               let message = env.error.message, !message.isEmpty {
                throw CompetitiveTradeError.server(message)
            }
            throw CompetitiveTradeError.network
        }

        guard let env = try? JSONDecoder().decode(ResultEnvelope.self, from: responseData) else {
            throw CompetitiveTradeError.network
        }
        return env.result
    }
}

enum CompetitiveTradeError: LocalizedError {
    /// Transport / unexpected-shape failures — friendly, teen-readable.
    case network
    /// Server-sent message (already written for the app's audience).
    case server(String)

    var errorDescription: String? {
        switch self {
        case .network:
            return "Couldn't reach the trading desk. Check your connection and try again."
        case .server(let message):
            return message
        }
    }
}
