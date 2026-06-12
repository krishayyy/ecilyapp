//
//  PlaylistViews.swift
//  ecily
//
//  Spotify-inspired stock playlists — curate, name, share.
//  Design: album-cover grid card, colored gradient headers, spring-first motion.

import SwiftUI

// MARK: - Playlists Section (embedded in PortfolioTab)

struct PlaylistsSection: View {
    @EnvironmentObject private var playlistService: PlaylistService
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme

    @State private var showCreate = false
    @State private var selectedPlaylist: StockPlaylist?

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerRow
            if playlistService.myPlaylists.isEmpty {
                emptyState
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(playlistService.myPlaylists) { playlist in
                            PlaylistCard(playlist: playlist, quotes: stockService.quotes)
                                .onTapGesture {
                                    selectedPlaylist = playlist
                                }
                        }
                        newPlaylistButton
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.vertical, 4)
                }
                .padding(.horizontal, -EcilyDesign.Spacing.md)
            }
        }
        .sheet(isPresented: $showCreate) {
            CreatePlaylistSheet()
                .environmentObject(playlistService)
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $selectedPlaylist) { playlist in
            PlaylistDetailSheet(playlist: playlist)
                .environmentObject(playlistService)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }

    private var headerRow: some View {
        HStack {
            Text("MY PLAYLISTS")
                .font(EcilyDesign.Typography.caption(.black))
                .foregroundColor(isDark ? Color.white.opacity(0.32) : Color(hex: "#1A1A1A").opacity(0.38))
                .tracking(1.8)
            Spacer()
            if !playlistService.myPlaylists.isEmpty {
                Button { showCreate = true } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(EcilyDesign.Fonts.display(10, weight: .bold))
                        Text("NEW")
                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                            .tracking(0.8)
                    }
                    .foregroundColor(EcilyDesign.Colors.xpBlue)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule().fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.14 : 0.10))
                    )
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    private var emptyState: some View {
        Button { showCreate = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.14 : 0.10))
                        .frame(width: 48, height: 48)
                    Image(systemName: "music.note.list")
                        .font(EcilyDesign.Fonts.sans(20, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("CREATE YOUR FIRST PLAYLIST")
                        .font(EcilyDesign.Typography.label(.black))
                        .foregroundColor(isDark ? Color.white.opacity(0.85) : EcilyDesign.Colors.surface1)
                        .tracking(0.2)
                    Text("Group your stocks like albums — share or keep it private")
                        .font(EcilyDesign.Typography.caption(.regular))
                        .foregroundColor(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45))
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.xpBlue.opacity(0.6))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(isDark ? EcilyDesign.Colors.darkSurface : EcilyDesign.Colors.lightCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .strokeBorder(EcilyDesign.Colors.xpBlue.opacity(0.22), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var newPlaylistButton: some View {
        Button { showCreate = true } label: {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isDark ? Color(hex: "#1C1C26") : Color(hex: "#EEECEA"))
                        .frame(width: 108, height: 108)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(
                                    isDark ? Color.white.opacity(0.08) : Color(hex: "#D8D6D0"),
                                    style: StrokeStyle(lineWidth: 1, dash: [4, 3])
                                )
                        )
                    VStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(EcilyDesign.Fonts.sans(22, weight: .semibold))
                            .foregroundColor(isDark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.35))
                        Text("NEW")
                            .font(EcilyDesign.Fonts.display(9, weight: .black))
                            .foregroundColor(isDark ? Color.white.opacity(0.22) : Color(hex: "#1A1A1A").opacity(0.28))
                            .tracking(1.2)
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(width: 108)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

// MARK: - Playlist Card

struct PlaylistCard: View {
    let playlist: StockPlaylist
    let quotes: [String: StockQuote]

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { Color(hex: playlist.accentHex) }
    private var avgChange: Double { playlist.avgChangePct(from: quotes) }
    private var isUp: Bool { avgChange >= 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Album cover
            coverArt
                .frame(width: 108, height: 108)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: accent.opacity(isDark ? 0.35 : 0.22), radius: 12, y: 4)

            // Name + meta
            VStack(alignment: .leading, spacing: 2) {
                Text(playlist.name)
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundColor(isDark ? Color.white.opacity(0.88) : EcilyDesign.Colors.surface1)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    if !playlist.isPublic {
                        Image(systemName: "lock.fill")
                            .font(EcilyDesign.Fonts.sans(8, weight: .semibold))
                            .foregroundColor(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.32))
                    }
                    Text("\(playlist.symbols.count) stocks")
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                        .foregroundColor(isDark ? Color.white.opacity(0.32) : Color(hex: "#1A1A1A").opacity(0.38))
                    if !playlist.symbols.isEmpty {
                        Text("·")
                            .foregroundColor(isDark ? Color.white.opacity(0.20) : Color(hex: "#1A1A1A").opacity(0.25))
                            .font(EcilyDesign.Fonts.sans(10, weight: .regular))
                        Text(String(format: "%@%.1f%%", isUp ? "+" : "", avgChange))
                            .font(EcilyDesign.Fonts.mono(10, weight: .bold))
                            .foregroundColor(isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    }
                }
            }
            .frame(width: 108, alignment: .leading)
        }
    }

    private var coverArt: some View {
        ZStack {
            // Gradient background from accent
            LinearGradient(
                colors: [accent.opacity(0.85), accent.opacity(0.40)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )

            if playlist.symbols.isEmpty {
                Image(systemName: "music.note.list")
                    .font(EcilyDesign.Fonts.sans(30, weight: .semibold))
                    .foregroundColor(.white.opacity(0.55))
            } else {
                // 2×2 logo grid
                let grid = Array(playlist.symbols.prefix(4))
                let size: CGFloat = grid.count >= 4 ? 46 : 62
                LazyVGrid(
                    columns: [GridItem(.fixed(size), spacing: 4), GridItem(.fixed(size), spacing: 4)],
                    spacing: 4
                ) {
                    ForEach(grid, id: \.self) { symbol in
                        PlaylistLogoCell(symbol: symbol, size: size)
                    }
                }
                .padding(grid.count >= 4 ? 8 : 14)
            }
        }
    }
}

// MARK: - Playlist Logo Cell (used in cover grid)

struct PlaylistLogoCell: View {
    let symbol: String
    let size: CGFloat

    private var logoURL: URL? {
        guard let domain = stockDomains[symbol] else { return nil }
        return URL(string: "https://logo.clearbit.com/\(domain)?size=80")
    }
    private var fallbackBg: Color {
        let hue = Double(symbol.unicodeScalars.first?.value ?? 65) / 128.0
        return Color(hue: hue.truncatingRemainder(dividingBy: 1.0), saturation: 0.45, brightness: 0.45)
    }

    var body: some View {
        Group {
            if let url = logoURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFill()
                            .frame(width: size, height: size)
                            .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
                    default:
                        letterCell
                    }
                }
            } else {
                letterCell
            }
        }
        .frame(width: size, height: size)
    }

    private var letterCell: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22).fill(fallbackBg)
            Text(symbol.prefix(1).uppercased())
                .font(EcilyDesign.Fonts.display(size * 0.38, weight: .black))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Playlist Detail Sheet

struct PlaylistDetailSheet: View {
    let playlist: StockPlaylist

    @EnvironmentObject private var playlistService: PlaylistService
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var showAddSymbol = false
    @State private var confirmDelete = false

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { Color(hex: playlist.accentHex) }
    private var isOwner: Bool { userVM.user?.uid == playlist.ownerUID }
    private var avgChange: Double { playlist.avgChangePct(from: stockService.quotes) }
    private var isUp: Bool { avgChange >= 0 }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        coverHeader
                        stockList
                        if isOwner { addButton }
                        Spacer(minLength: 60)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("CLOSE") { dismiss() }
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(accent)
                }
                ToolbarItem(placement: .primaryAction) {
                    if isOwner {
                        Menu {
                            Button {
                                Task { try? await playlistService.togglePrivacy(playlist: playlist) }
                            } label: {
                                Label(
                                    playlist.isPublic ? "Make Private" : "Make Public",
                                    systemImage: playlist.isPublic ? "lock.fill" : "globe"
                                )
                            }
                            if playlist.isPublic {
                                ShareLink(
                                    item: "Check out my \(playlist.name) playlist on Ecily!",
                                    subject: Text(playlist.name),
                                    message: Text("I'm trading \(playlist.symbols.joined(separator: ", ")) — \(playlist.tagline)")
                                ) {
                                    Label("Share Playlist", systemImage: "square.and.arrow.up")
                                }
                            }
                            Divider()
                            Button(role: .destructive) { confirmDelete = true } label: {
                                Label("Delete Playlist", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .foregroundColor(isDark ? Color.white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50))
                        }
                    } else {
                        Button {
                            guard let uid = userVM.user?.uid else { return }
                            Task { try? await playlistService.toggleFollow(playlist: playlist, uid: uid) }
                        } label: {
                            let following = playlist.followerUIDs.contains(userVM.user?.uid ?? "")
                            Image(systemName: following ? "heart.fill" : "heart")
                                .foregroundColor(following ? accent : (isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40)))
                        }
                    }
                }
            }
            .confirmationDialog("Delete \"\(playlist.name)\"?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    if let id = playlist.id {
                        Task {
                            try? await playlistService.deletePlaylist(id: id)
                            dismiss()
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddSymbol) {
                AddSymbolToPlaylistSheet(playlist: playlist)
                    .environmentObject(playlistService)
                    .environmentObject(stockService)
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(32)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: Cover Header

    private var coverHeader: some View {
        ZStack(alignment: .bottom) {
            // Gradient background
            LinearGradient(
                colors: [accent.opacity(0.80), accent.opacity(0.30), Color.clear],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 260)
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 14) {
                // Cover art
                PlaylistCard(playlist: playlist, quotes: stockService.quotes)
                    .allowsHitTesting(false)
                    .scaleEffect(1.28)
                    .padding(.top, 48)

                // Name + tagline
                VStack(spacing: 5) {
                    Text(playlist.name)
                        .font(EcilyDesign.Fonts.display(22, weight: .black))
                        .foregroundColor(isDark ? .white : EcilyDesign.Colors.surface1)
                        .multilineTextAlignment(.center)

                    if !playlist.tagline.isEmpty {
                        Text(playlist.tagline)
                            .font(EcilyDesign.Typography.label(.regular))
                            .foregroundColor(isDark ? Color.white.opacity(0.52) : Color(hex: "#1A1A1A").opacity(0.50))
                            .multilineTextAlignment(.center)
                    }

                    // Meta chips
                    HStack(spacing: 8) {
                        metaChip(
                            icon: playlist.isPublic ? "globe" : "lock.fill",
                            label: playlist.isPublic ? "PUBLIC" : "PRIVATE"
                        )
                        if !playlist.symbols.isEmpty {
                            metaChip(
                                icon: isUp ? "arrow.up.right" : "arrow.down.right",
                                label: String(format: "%@%.1f%%", isUp ? "+" : "", avgChange),
                                color: isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
                            )
                        }
                        if !isOwner && playlist.followerCount > 0 {
                            metaChip(icon: "heart.fill", label: "\(playlist.followerCount)")
                        }
                    }
                    .padding(.top, 2)
                }
                .padding(.top, 72)
                .padding(.bottom, 20)
                .padding(.horizontal, 24)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, EcilyDesign.Spacing.lg)
    }

    private func metaChip(icon: String, label: String, color: Color? = nil) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(9, weight: .semibold))
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .black))
                .tracking(0.6)
        }
        .foregroundColor(color ?? (isDark ? Color.white.opacity(0.60) : Color(hex: "#1A1A1A").opacity(0.55)))
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Capsule().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)))
    }

    // MARK: Stock List

    private var stockList: some View {
        VStack(alignment: .leading, spacing: 0) {
            if playlist.symbols.isEmpty {
                emptySymbolsPrompt
            } else {
                ForEach(playlist.symbols, id: \.self) { symbol in
                    PlaylistStockRow(
                        symbol: symbol,
                        quote: stockService.quotes[symbol],
                        isOwner: isOwner,
                        onRemove: {
                            guard let id = playlist.id else { return }
                            Task { try? await playlistService.removeSymbol(symbol, from: id) }
                        }
                    )
                    if symbol != playlist.symbols.last {
                        Divider()
                            .padding(.horizontal, EcilyDesign.Spacing.md)
                            .opacity(0.35)
                    }
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(isDark ? EcilyDesign.Colors.darkSurface : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .strokeBorder(isDark ? Color.white.opacity(0.06) : Color(hex: "#E4E2DC"), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, EcilyDesign.Spacing.md)
    }

    private var emptySymbolsPrompt: some View {
        VStack(spacing: 10) {
            Image(systemName: "plus.circle.dashed")
                .font(EcilyDesign.Fonts.sans(32, weight: .light))
                .foregroundColor(accent.opacity(0.55))
            Text("No stocks yet")
                .font(EcilyDesign.Typography.label(.semibold))
                .foregroundColor(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
            Text("Tap ADD STOCKS to build your playlist")
                .font(EcilyDesign.Typography.caption(.regular))
                .foregroundColor(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
    }

    private var addButton: some View {
        Button { showAddSymbol = true } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                Text("ADD STOCKS")
                    .font(EcilyDesign.Typography.label(.black))
                    .tracking(0.4)
            }
            .foregroundColor(isDark ? Color(hex: "#050508") : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm).fill(accent))
        }
        .buttonStyle(PressableButtonStyle())
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }
}

// MARK: - Playlist Stock Row

struct PlaylistStockRow: View {
    let symbol: String
    let quote: StockQuote?
    let isOwner: Bool
    let onRemove: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        HStack(spacing: 12) {
            SymbolBadge(symbol: symbol)

            VStack(alignment: .leading, spacing: 2) {
                Text(symbol)
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(isDark ? Color.white.opacity(0.88) : EcilyDesign.Colors.surface1)
                if let desc = stockDescriptions[symbol] {
                    Text(desc)
                        .font(EcilyDesign.Typography.caption(.regular))
                        .foregroundColor(isDark ? Color.white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.42))
                        .lineLimit(1)
                }
            }
            Spacer()

            if let q = quote {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(EcilyFormat.currency(q.price))
                        .font(EcilyDesign.Fonts.mono(13, weight: .semibold))
                        .foregroundColor(isDark ? Color.white.opacity(0.85) : EcilyDesign.Colors.surface1)
                    Text(q.changePercentString)
                        .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                        .foregroundColor(q.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }
            }

            if isOwner {
                Button { onRemove() } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(EcilyDesign.Fonts.sans(20, weight: .regular))
                        .foregroundColor(EcilyDesign.Colors.error.opacity(0.70))
                }
                .buttonStyle(.plain)
                .padding(.leading, 4)
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

// MARK: - Trending Playlists Row (Discover tab)

struct TrendingPlaylistsRow: View {
    @EnvironmentObject private var playlistService: PlaylistService
    @EnvironmentObject private var stockService: StockService
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedPlaylist: StockPlaylist?

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        if !playlistService.trendingPlaylists.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    Text("TRENDING PLAYLISTS")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundColor(isDark ? Color.white.opacity(0.32) : Color(hex: "#1A1A1A").opacity(0.38))
                        .tracking(2)
                    Spacer()
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(playlistService.trendingPlaylists) { playlist in
                            PlaylistCard(playlist: playlist, quotes: stockService.quotes)
                                .onTapGesture { selectedPlaylist = playlist }
                        }
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.vertical, 4)
                }
            }
            .sheet(item: $selectedPlaylist) { playlist in
                PlaylistDetailSheet(playlist: playlist)
                    .environmentObject(playlistService)
                    .environmentObject(userVM)
                    .environmentObject(stockService)
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(32)
            }
        }
    }
}
