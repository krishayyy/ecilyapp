//
//  AuthViewModel.swift
//  ecily
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import FirebaseAnalytics
import GoogleSignIn
import AuthenticationServices
import CryptoKit

enum AuthState {
    case loading, authenticated, unauthenticated, guest
}

@MainActor
class AuthViewModel: NSObject, ObservableObject {
    @Published var authState: AuthState = .loading
    @Published var currentUser: FirebaseAuth.User?
    @Published var errorMessage: String? = nil

    private var currentNonce: String?
    private var authStateHandle: AuthStateDidChangeListenerHandle?
    private var loadingTimeoutTask: Task<Void, Never>?
    private var appleDelegate: AppleSignInDelegate?

    override init() {
        super.init()
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            // ── FIX: was DispatchQueue.main.async which deadlocks on @MainActor in iOS 26 ──
            Task { @MainActor [weak self] in
                guard let self else { return }
                // Firebase responded, cancel the loading-timeout safety net so it
                // can't race the listener and flip state back to .unauthenticated.
                self.loadingTimeoutTask?.cancel()
                self.loadingTimeoutTask = nil
                self.currentUser = user
                self.authState = user != nil ? .authenticated : .unauthenticated
            }
        }
        // Safety net: if Firebase hasn't responded in 4 seconds, default to unauthenticated
        // so the user never stares at a loading screen indefinitely. Cancellable so the
        // real auth callback wins when both fire close together.
        loadingTimeoutTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled, let self, self.authState == .loading else { return }
            self.authState = .unauthenticated
        }
    }

    deinit {
        loadingTimeoutTask?.cancel()
        if let handle = authStateHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    // MARK: - Google Sign In
    func signInWithGoogle() async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw AuthError.missingClientID
        }

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            throw AuthError.missingRootViewController
        }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
        guard let idToken = result.user.idToken?.tokenString else {
            throw AuthError.missingIDToken
        }

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
        try await Auth.auth().signIn(with: credential)
        EcilyEvent.signIn(method: "google")
    }

    // MARK: - Apple Sign In
    func signInWithApple() async throws {
        let nonce = randomNonceString()
        currentNonce = nonce

        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)

        let authorization = try await withCheckedThrowingContinuation { continuation in
            // Retain the delegate on self instead of via objc_setAssociatedObject so
            // its lifetime is explicit and we don't leak controllers per sign-in attempt.
            let delegate = AppleSignInDelegate(continuation: continuation)
            self.appleDelegate = delegate
            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = delegate
            controller.performRequests()
        }
        appleDelegate = nil

        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let appleIDToken = appleIDCredential.identityToken,
              let idTokenString = String(data: appleIDToken, encoding: .utf8),
              let nonce = currentNonce else {
            throw AuthError.appleSignInFailed
        }

        let credential = OAuthProvider.appleCredential(
            withIDToken: idTokenString,
            rawNonce: nonce,
            fullName: appleIDCredential.fullName
        )
        try await Auth.auth().signIn(with: credential)
        EcilyEvent.signIn(method: "apple")
    }

    // MARK: - Guest Mode
    func startGuestMode() {
        authState = .guest
    }

    func exitGuestMode() {
        authState = .unauthenticated
    }

    // MARK: - Sign Out
    func signOut() throws {
        try Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
        currentUser = nil
        authState = .unauthenticated
    }

    // MARK: - Delete Account
    // Deletes everything the account left behind, public leaderboard entry,
    // username handle, playlists, challenges, friend-list entries on other
    // users' docs, personalization cache, then the user doc, then the Auth
    // account. Apple (5.1.1(v)) and our own privacy policy require full
    // removal, not just the user doc.
    //
    // This client-side pass is best-effort: it covers everything the security
    // rules let the client touch, so deletion works even before the backend is
    // deployed. The authoritative sweep is the `purgeUserData` Cloud Function
    // (functions/index.js), an Auth onDelete trigger that fires when
    // `user.delete()` below succeeds and also purges what the client CANNOT
    // (league membership, classroom rosters, _meta usage counters).
    func deleteAccount(uid: String) async throws {
        guard let user = Auth.auth().currentUser else { throw AuthError.notAuthenticated }

        // Firebase refuses account deletion on stale credentials. Check up
        // front so we fail BEFORE purging data, never halfway through.
        let tokenResult = try await user.getIDTokenResult()
        if let authTime = (tokenResult.claims["auth_time"] as? NSNumber)?.doubleValue,
           Date().timeIntervalSince1970 - authTime > 5 * 60 {
            throw AuthError.recentLoginRequired
        }

        let db = Firestore.firestore()

        // Public footprint first (visible to other users), best-effort so one
        // missing doc can't strand the rest of the deletion.
        try? await db.collection("leaderboard").document(uid).delete()
        if let handles = try? await db.collection("usernames")
            .whereField("uid", isEqualTo: uid).getDocuments() {
            for doc in handles.documents { try? await doc.reference.delete() }
        }
        if let playlists = try? await db.collection("playlists")
            .whereField("ownerUID", isEqualTo: uid).getDocuments() {
            for doc in playlists.documents { try? await doc.reference.delete() }
        }
        for field in ["creatorID", "opponentID"] {
            if let duels = try? await db.collection("challenges")
                .whereField(field, isEqualTo: uid).getDocuments() {
                for doc in duels.documents { try? await doc.reference.delete() }
            }
        }
        if let cache = try? await db.collection("users").document(uid)
            .collection("personalization_cache").getDocuments() {
            for doc in cache.documents { try? await doc.reference.delete() }
        }

        // Friends' docs: pull our uid out of each friend's friendIDs, the
        // rules let a peer remove exactly their own uid. Read our own doc
        // (still present at this point) to learn who they are.
        if let snapshot = try? await db.collection("users").document(uid).getDocument(),
           let friendIDs = snapshot.data()?["friendIDs"] as? [String] {
            for friendUID in friendIDs {
                try? await db.collection("users").document(friendUID)
                    .updateData(["friendIDs": FieldValue.arrayRemove([uid])])
            }
        }

        // The Auth account is the source of truth, deleting it is what must
        // succeed. The user doc is best-effort here: if a transient failure
        // blocked it, it can't strand the Auth deletion, and the purgeUserData
        // onDelete trigger sweeps the user doc server-side once user.delete()
        // fires. So delete the account last and let it gate success.
        try? await db.collection("users").document(uid).delete()
        try await user.delete()

        GIDSignIn.sharedInstance.signOut()
        currentUser = nil
        authState = .unauthenticated
    }

    // MARK: - Nonce Helpers
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        _ = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._")
        return String(randomBytes.map { charset[Int($0) % charset.count] })
    }

    private func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8))
            .compactMap { String(format: "%02x", $0) }
            .joined()
    }
}

// MARK: - Auth Errors

enum AuthError: LocalizedError {
    case missingClientID
    case missingRootViewController
    case missingIDToken
    case appleSignInFailed
    case notAuthenticated
    case recentLoginRequired

    var errorDescription: String? {
        switch self {
        case .missingClientID:           return "Firebase client ID not found."
        case .missingRootViewController: return "Could not find root view controller."
        case .missingIDToken:            return "ID token missing."
        case .appleSignInFailed:         return "Apple Sign In failed."
        case .notAuthenticated:          return "No authenticated user found."
        case .recentLoginRequired:       return "For your security, sign out and back in first, then try deleting again."
        }
    }
}

// MARK: - Apple Sign In Delegate

private class AppleSignInDelegate: NSObject, ASAuthorizationControllerDelegate {
    private let continuation: CheckedContinuation<ASAuthorization, Error>
    // Guard against the documented-but-rare case where Apple fires both success
    // and failure callbacks for the same request, resuming a continuation twice
    // is a hard crash.
    private var didResume = false

    init(continuation: CheckedContinuation<ASAuthorization, Error>) {
        self.continuation = continuation
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithAuthorization authorization: ASAuthorization) {
        guard !didResume else { return }
        didResume = true
        continuation.resume(returning: authorization)
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithError error: Error) {
        guard !didResume else { return }
        didResume = true
        continuation.resume(throwing: error)
    }
}

// MARK: - User-Facing Error Mapping

extension AuthViewModel {
    /// Converts any auth error into something a teen can read, or `nil` when it
    /// should be silent (they just cancelled). Raw `localizedDescription` strings
    /// like "keychain error" must NEVER reach the screen.
    static func friendlyMessage(_ error: Error) -> String? {
        let ns = error as NSError

        // User backed out of the Apple sheet, say nothing.
        if let apple = error as? ASAuthorizationError {
            switch apple.code {
            case .canceled, .unknown: return nil
            default: break
            }
        }
        // User backed out of the Google sheet (GIDSignInError.canceled == -5).
        if ns.domain == "com.google.GIDSignIn" && ns.code == -5 { return nil }
        if ns.code == NSUserCancelledError { return nil }

        let desc = ns.localizedDescription.lowercased()

        // Keychain / secure-storage failures (common on simulators & some restores).
        if desc.contains("keychain") || desc.contains("secitem") || ns.code == -34018 {
            return "Couldn't sign you in on this device just now. Try again, or tap “Explore first” to look around."
        }
        // No connection.
        if ns.domain == NSURLErrorDomain {
            return "No internet connection, check your network and try again."
        }
        // Anything else: friendly, never raw.
        return "Couldn't sign you in. Please try again."
    }
}
