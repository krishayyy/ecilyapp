//
//  PlaylistService.swift
//  ecily
//
//  Firestore-backed playlist management. Real-time listener for owned playlists,
//  arrayUnion/arrayRemove for symbol mutations, trending feed for Discover.

import Foundation
import Combine
import FirebaseFirestore
import SwiftUI

@MainActor
final class PlaylistService: ObservableObject {

    @Published var myPlaylists: [StockPlaylist] = []
    @Published var trendingPlaylists: [StockPlaylist] = []
    @Published var isLoading = false

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    private var currentUID: String = ""

    // MARK: - Lifecycle

    func bootstrap(uid: String) {
        guard uid != currentUID || listener == nil else { return }
        teardown()
        currentUID = uid

        listener = db.collection(StockPlaylist.collection)
            .whereField("ownerUID", isEqualTo: uid)
            .order(by: "updatedAt", descending: true)
            .addSnapshotListener { [weak self] snap, error in
                guard let self, error == nil, let docs = snap?.documents else { return }
                self.myPlaylists = docs.compactMap { try? $0.data(as: StockPlaylist.self) }
            }

        Task { await loadTrending() }
    }

    func teardown() {
        listener?.remove()
        listener = nil
        myPlaylists = []
        trendingPlaylists = []
        currentUID = ""
    }

    // MARK: - Create / Delete

    func createPlaylist(
        name: String,
        tagline: String,
        accentHex: String,
        isPublic: Bool,
        ownerDisplayName: String,
        ownerUsername: String
    ) async throws {
        let playlist = StockPlaylist(
            ownerUID: currentUID,
            ownerDisplayName: ownerDisplayName,
            ownerUsername: ownerUsername,
            name: name,
            tagline: tagline,
            symbols: [],
            accentHex: accentHex,
            isPublic: isPublic,
            followerUIDs: [],
            createdAt: Date(),
            updatedAt: Date()
        )
        _ = try db.collection(StockPlaylist.collection).addDocument(from: playlist)
    }

    func deletePlaylist(id: String) async throws {
        try await db.collection(StockPlaylist.collection).document(id).delete()
    }

    // MARK: - Symbol Mutations (arrayUnion / arrayRemove)

    func addSymbol(_ symbol: String, to playlistID: String) async throws {
        try await db.collection(StockPlaylist.collection).document(playlistID).updateData([
            "symbols":   FieldValue.arrayUnion([symbol]),
            "updatedAt": Timestamp(date: Date())
        ])
    }

    func removeSymbol(_ symbol: String, from playlistID: String) async throws {
        try await db.collection(StockPlaylist.collection).document(playlistID).updateData([
            "symbols":   FieldValue.arrayRemove([symbol]),
            "updatedAt": Timestamp(date: Date())
        ])
    }

    // MARK: - Metadata Mutations

    func togglePrivacy(playlist: StockPlaylist) async throws {
        guard let id = playlist.id else { return }
        try await db.collection(StockPlaylist.collection).document(id).updateData([
            "isPublic":  !playlist.isPublic,
            "updatedAt": Timestamp(date: Date())
        ])
    }

    func renamePlaylist(id: String, name: String, tagline: String) async throws {
        try await db.collection(StockPlaylist.collection).document(id).updateData([
            "name":      name,
            "tagline":   tagline,
            "updatedAt": Timestamp(date: Date())
        ])
    }

    func setAccent(id: String, accentHex: String) async throws {
        try await db.collection(StockPlaylist.collection).document(id).updateData([
            "accentHex": accentHex,
            "updatedAt": Timestamp(date: Date())
        ])
    }

    // MARK: - Follow / Unfollow

    func toggleFollow(playlist: StockPlaylist, uid: String) async throws {
        guard let id = playlist.id else { return }
        let already = playlist.followerUIDs.contains(uid)
        try await db.collection(StockPlaylist.collection).document(id).updateData([
            "followerUIDs": already
                ? FieldValue.arrayRemove([uid])
                : FieldValue.arrayUnion([uid])
        ])
    }

    // MARK: - Trending

    func loadTrending() async {
        do {
            let snap = try await db.collection(StockPlaylist.collection)
                .whereField("isPublic", isEqualTo: true)
                .order(by: "updatedAt", descending: true)
                .limit(to: 12)
                .getDocuments()
            trendingPlaylists = snap.documents.compactMap { try? $0.data(as: StockPlaylist.self) }
        } catch {
            // Trending is non-critical — fail silently
        }
    }
}
