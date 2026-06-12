//
//  PlaylistFormViews.swift
//  ecily
//
//  Playlist creation form and "add stock to playlist" sheet.

import SwiftUI

// MARK: - Create Playlist Sheet

struct CreatePlaylistSheet: View {
    @EnvironmentObject private var playlistService: PlaylistService
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var tagline: String = ""
    @State private var selectedAccent: String = StockPlaylist.presetAccents[0]
    @State private var isPublic: Bool = false
    @State private var isSaving = false

    @FocusState private var focusedField: Field?
    private enum Field { case name, tagline }

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { Color(hex: selectedAccent) }
    private var canCreate: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.lg) {
                    // Live preview card
                    livePreview

                    // Fields
                    VStack(spacing: 14) {
                        field("PLAYLIST NAME", placeholder: "e.g. AI Takeover", text: $name, focus: .name)
                        field("TAGLINE", placeholder: "What's the vibe?", text: $tagline, focus: .tagline)
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)

                    // Color picker
                    accentPicker

                    // Privacy toggle
                    privacyToggle

                    // Create button
                    createButton
                }
                .padding(.top, EcilyDesign.Spacing.md)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("New Playlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .font(EcilyDesign.Fonts.display(14, weight: .medium))
                        .foregroundColor(isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45))
                }
            }
            .background(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
    }

    // MARK: Live Preview

    private var livePreview: some View {
        HStack {
            Spacer()
            PlaylistCard(
                playlist: StockPlaylist(
                    ownerUID: "", ownerDisplayName: "", ownerUsername: "",
                    name: name.isEmpty ? "My Playlist" : name,
                    tagline: tagline,
                    symbols: [],
                    accentHex: selectedAccent,
                    isPublic: isPublic,
                    followerUIDs: [],
                    createdAt: Date(), updatedAt: Date()
                ),
                quotes: [:]
            )
            .scaleEffect(1.4)
            .padding(.vertical, 24)
            Spacer()
        }
        .background(
            LinearGradient(
                colors: [accent.opacity(isDark ? 0.18 : 0.10), Color.clear],
                startPoint: .top, endPoint: .bottom
            )
        )
    }

    // MARK: Field

    private func field(_ label: String, placeholder: String, text: Binding<String>, focus: Field) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .foregroundColor(isDark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.35))
                .tracking(1.4)
            TextField(placeholder, text: text)
                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                .foregroundColor(isDark ? Color.white.opacity(0.88) : EcilyDesign.Colors.surface1)
                .focused($focusedField, equals: focus)
                .submitLabel(focus == .name ? .next : .done)
                .onSubmit {
                    if focus == .name { focusedField = .tagline }
                    else { focusedField = nil }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                        .fill(isDark ? EcilyDesign.Colors.darkSurface : EcilyDesign.Colors.lightCard)
                        .overlay(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                .strokeBorder(
                                    focusedField == focus ? accent.opacity(0.55) : (isDark ? Color.white.opacity(0.08) : Color(hex: "#E4E2DC")),
                                    lineWidth: 1
                                )
                        )
                )
                .animation(.easeOut(duration: 0.18), value: focusedField)
        }
    }

    // MARK: Accent Picker

    private var accentPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("COLOR")
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .foregroundColor(isDark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.35))
                .tracking(1.4)
                .padding(.horizontal, EcilyDesign.Spacing.md)

            HStack(spacing: 14) {
                ForEach(StockPlaylist.presetAccents, id: \.self) { hex in
                    let isSelected = hex == selectedAccent
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                            selectedAccent = hex
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: isSelected ? 36 : 30, height: isSelected ? 36 : 30)
                            if isSelected {
                                Circle()
                                    .strokeBorder(.white.opacity(0.85), lineWidth: 2.5)
                                    .frame(width: 36, height: 36)
                                Image(systemName: "checkmark")
                                    .font(EcilyDesign.Fonts.sans(11, weight: .black))
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
        }
    }

    // MARK: Privacy Toggle

    private var privacyToggle: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isPublic
                        ? EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.16 : 0.12)
                        : (isDark ? Color.white.opacity(0.06) : Color(hex: "#EEECEA"))
                    )
                    .frame(width: 44, height: 44)
                Image(systemName: isPublic ? "globe" : "lock.fill")
                    .font(EcilyDesign.Fonts.sans(18, weight: .semibold))
                    .foregroundColor(isPublic ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color.white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.40)))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(isPublic ? "Public playlist" : "Private playlist")
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundColor(isDark ? Color.white.opacity(0.85) : EcilyDesign.Colors.surface1)
                Text(isPublic ? "Anyone on Ecily can see & follow this" : "Only you can see this playlist")
                    .font(EcilyDesign.Typography.caption(.regular))
                    .foregroundColor(isDark ? Color.white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.42))
            }

            Spacer()

            Toggle("", isOn: $isPublic)
                .tint(EcilyDesign.Colors.wallStreetGreen)
                .labelsHidden()
        }
        .padding(EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(isDark ? EcilyDesign.Colors.darkSurface : EcilyDesign.Colors.lightCard)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .strokeBorder(isDark ? Color.white.opacity(0.06) : Color(hex: "#E4E2DC"), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, EcilyDesign.Spacing.md)
    }

    // MARK: Create Button

    private var createButton: some View {
        Button {
            guard canCreate, !isSaving else { return }
            isSaving = true
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            let user = userVM.user
            Task {
                try? await playlistService.createPlaylist(
                    name: name.trimmingCharacters(in: .whitespaces),
                    tagline: tagline.trimmingCharacters(in: .whitespaces),
                    accentHex: selectedAccent,
                    isPublic: isPublic,
                    ownerDisplayName: user?.name ?? "",
                    ownerUsername: user?.username ?? ""
                )
                isSaving = false
                dismiss()
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                    .fill(canCreate ? accent : (isDark ? Color.white.opacity(0.08) : Color(hex: "#E4E2DC")))
                HStack(spacing: 8) {
                    if isSaving {
                        ProgressView().tint(.white).scaleEffect(0.85)
                    } else {
                        Image(systemName: "music.note.list")
                            .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                        Text("CREATE PLAYLIST")
                            .font(EcilyDesign.Fonts.display(14, weight: .black))
                            .tracking(0.4)
                    }
                }
                .foregroundColor(canCreate ? (isDark ? Color(hex: "#050508") : .white) : (isDark ? Color.white.opacity(0.22) : Color(hex: "#1A1A1A").opacity(0.25)))
                .padding(.vertical, 16)
            }
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!canCreate || isSaving)
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .animation(.easeOut(duration: 0.18), value: canCreate)
    }
}

// MARK: - Add to Playlist Sheet (from StockDetailSheet)

struct AddToPlaylistSheet: View {
    let symbol: String

    @EnvironmentObject private var playlistService: PlaylistService
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var showCreate = false
    @State private var actionInProgress: String? = nil

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Handle bar already provided by presentationDragIndicator

                // Header
                VStack(spacing: 6) {
                    Text("ADD \(symbol) TO PLAYLIST")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .foregroundColor(isDark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.35))
                        .tracking(1.6)
                    Text("Pick a playlist or create a new one")
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(isDark ? Color.white.opacity(0.75) : Color(hex: "#1A1A1A").opacity(0.65))
                }
                .padding(.top, EcilyDesign.Spacing.md)
                .padding(.bottom, EcilyDesign.Spacing.lg)

                Divider().opacity(0.35)

                if playlistService.myPlaylists.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "music.note.list")
                            .font(EcilyDesign.Fonts.sans(36, weight: .light))
                            .foregroundColor(isDark ? Color.white.opacity(0.18) : Color.black.opacity(0.12))
                        Text("No playlists yet")
                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                            .foregroundColor(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.42))
                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(playlistService.myPlaylists) { playlist in
                                AddToPlaylistRow(
                                    symbol: symbol,
                                    playlist: playlist,
                                    inProgress: actionInProgress == playlist.id,
                                    onToggle: { toggle(symbol: symbol, in: playlist) }
                                )
                                Divider().padding(.horizontal, EcilyDesign.Spacing.md).opacity(0.35)
                            }
                        }
                    }
                }

                // New Playlist button
                Button {
                    showCreate = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                        Text("NEW PLAYLIST")
                            .font(EcilyDesign.Fonts.display(14, weight: .black))
                            .tracking(0.3)
                    }
                    .foregroundColor(EcilyDesign.Colors.xpBlue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                            .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.12 : 0.08))
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.vertical, EcilyDesign.Spacing.md)
            }
            .background(isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(isDark ? Color.white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50))
                }
            }
        }
        .sheet(isPresented: $showCreate) {
            CreatePlaylistSheet()
                .environmentObject(playlistService)
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationDetents([.medium, .large])
        }
    }

    private func toggle(symbol: String, in playlist: StockPlaylist) {
        guard let id = playlist.id else { return }
        actionInProgress = id
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let alreadyIn = playlist.symbols.contains(symbol)
        Task {
            if alreadyIn {
                try? await playlistService.removeSymbol(symbol, from: id)
            } else {
                try? await playlistService.addSymbol(symbol, to: id)
            }
            actionInProgress = nil
        }
    }
}

// MARK: - Add To Playlist Row

struct AddToPlaylistRow: View {
    let symbol: String
    let playlist: StockPlaylist
    let inProgress: Bool
    let onToggle: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var contains: Bool { playlist.symbols.contains(symbol) }
    private var accent: Color { Color(hex: playlist.accentHex) }

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 14) {
                // Mini cover
                PlaylistCoverMini(playlist: playlist)

                VStack(alignment: .leading, spacing: 2) {
                    Text(playlist.name)
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(isDark ? Color.white.opacity(0.88) : EcilyDesign.Colors.surface1)
                    Text("\(playlist.symbols.count) stocks · \(playlist.isPublic ? "Public" : "Private")")
                        .font(EcilyDesign.Typography.caption(.regular))
                        .foregroundColor(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.40))
                }

                Spacer()

                if inProgress {
                    ProgressView()
                        .scaleEffect(0.8)
                        .tint(accent)
                } else {
                    Image(systemName: contains ? "checkmark.circle.fill" : "plus.circle")
                        .font(EcilyDesign.Fonts.sans(22, weight: .regular))
                        .foregroundColor(contains ? accent : (isDark ? Color.white.opacity(0.22) : Color.black.opacity(0.20)))
                        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: contains)
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Playlist Cover Mini (40×40)

struct PlaylistCoverMini: View {
    let playlist: StockPlaylist
    private var accent: Color { Color(hex: playlist.accentHex) }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [accent.opacity(0.85), accent.opacity(0.40)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            if !playlist.symbols.isEmpty {
                let s = playlist.symbols.prefix(1)
                ForEach(Array(s), id: \.self) { sym in
                    PlaylistLogoCell(symbol: sym, size: 26)
                }
            } else {
                Image(systemName: "music.note.list")
                    .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .frame(width: 40, height: 40)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

// MARK: - Add Symbol to Playlist Sheet (inside PlaylistDetailSheet)

struct AddSymbolToPlaylistSheet: View {
    let playlist: StockPlaylist

    @EnvironmentObject private var playlistService: PlaylistService
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var searchText: String = ""

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { Color(hex: playlist.accentHex) }

    private var visibleSymbols: [String] {
        let all = Array(stockDescriptions.keys).sorted()
        if searchText.isEmpty { return all }
        let q = searchText.uppercased()
        return all.filter { $0.contains(q) || (stockDescriptions[$0]?.lowercased().contains(searchText.lowercased()) ?? false) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                        .foregroundColor(isDark ? Color.white.opacity(0.35) : Color.black.opacity(0.30))
                    TextField("Search stocks...", text: $searchText)
                        .font(EcilyDesign.Fonts.display(15, weight: .medium))
                        .foregroundColor(isDark ? Color.white.opacity(0.88) : EcilyDesign.Colors.surface1)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(isDark ? Color.white.opacity(0.30) : Color.black.opacity(0.25))
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                        .fill(isDark ? EcilyDesign.Colors.darkCard : Color(hex: "#F0EEEA"))
                )
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.sm)
                .padding(.bottom, EcilyDesign.Spacing.sm)

                Divider().opacity(0.35)

                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(visibleSymbols, id: \.self) { symbol in
                            let contains = playlist.symbols.contains(symbol)
                            Button {
                                guard let id = playlist.id else { return }
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                Task {
                                    if contains {
                                        try? await playlistService.removeSymbol(symbol, from: id)
                                    } else {
                                        try? await playlistService.addSymbol(symbol, to: id)
                                    }
                                }
                            } label: {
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
                                    Image(systemName: contains ? "checkmark.circle.fill" : "plus.circle")
                                        .font(EcilyDesign.Fonts.sans(22, weight: .regular))
                                        .foregroundColor(contains ? accent : (isDark ? Color.white.opacity(0.22) : Color.black.opacity(0.18)))
                                        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: contains)
                                }
                                .padding(.horizontal, EcilyDesign.Spacing.md)
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Divider().padding(.horizontal, EcilyDesign.Spacing.md).opacity(0.28)
                        }
                    }
                }
            }
            .background(isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase)
            .navigationTitle("Add Stocks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(EcilyDesign.Fonts.display(14, weight: .bold))
                        .foregroundColor(accent)
                }
            }
        }
    }
}
