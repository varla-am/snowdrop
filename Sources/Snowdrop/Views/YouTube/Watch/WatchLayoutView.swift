import SwiftUI

enum WatchTab: String, CaseIterable, Identifiable {
    case home
    case search
    case subscriptions
    case history

    var id: String {
        self.rawValue
    }

    var title: String {
        switch self {
        case .home: "Home"
        case .search: "Search"
        case .subscriptions: "Subscriptions"
        case .history: "History"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .search: "magnifyingglass"
        case .subscriptions: "rectangle.stack.fill"
        case .history: "clock.arrow.circlepath"
        }
    }

    var needsAccount: Bool {
        self == .subscriptions || self == .history
    }
}

struct WatchRow: Identifiable {
    let id: String
    let title: String?
    let videos: [YouTubeVideo]
}

struct WatchLayoutView: View {
    let store: YouTubeViewModelStore
    let playback: WatchPlayback
    let close: () -> Void

    @Environment(AuthService.self) private var authService

    @State private var tab = WatchTab.home
    @State private var row = 0
    @State private var column = 0
    @FocusState private var searchFocused: Bool

    private static let cardWidth: CGFloat = 300
    private static let chunkSize = 6

    private var rows: [WatchRow] {
        switch self.tab {
        case .home:
            var shelves = self.store.home.sections.map { WatchRow(id: $0.id, title: $0.title, videos: $0.videos.filter { !$0.isShort }) }
            shelves += Self.chunked(self.store.home.videos, idPrefix: "home", title: "For you")
            return shelves.filter { !$0.videos.isEmpty }
        case .search:
            return Self.chunked(self.store.search.results.videos, idPrefix: "search", title: nil)
        case .subscriptions:
            return Self.chunked(self.store.subscriptions.videos, idPrefix: "subs", title: "Latest from your channels")
        case .history:
            return Self.chunked(self.store.history.videos, idPrefix: "history", title: "Watch again")
        }
    }

    private static func chunked(_ videos: [YouTubeVideo], idPrefix: String, title: String?) -> [WatchRow] {
        let playable = videos.filter { !$0.isShort }
        return stride(from: 0, to: playable.count, by: Self.chunkSize).map { start in
            WatchRow(
                id: "\(idPrefix)-\(start)",
                title: start == 0 ? title : nil,
                videos: Array(playable[start ..< min(start + Self.chunkSize, playable.count)])
            )
        }
    }

    private var visibleTabs: [WatchTab] {
        WatchTab.allCases.filter { !$0.needsAccount || self.authService.hasPersonalAccount }
    }

    private var loadingState: LoadingState {
        switch self.tab {
        case .home: self.store.home.loadingState
        case .search: self.store.search.loadingState
        case .subscriptions: self.store.subscriptions.loadingState
        case .history: self.store.history.loadingState
        }
    }

    private func focusedVideo(in rows: [WatchRow]) -> YouTubeVideo? {
        guard rows.indices.contains(self.row), rows[self.row].videos.indices.contains(self.column) else { return nil }
        return rows[self.row].videos[self.column]
    }

    var body: some View {
        let rows = self.rows
        let focused = self.focusedVideo(in: rows)
        Group {
            if self.playback.isOpen {
                WatchPlayerView(playback: self.playback)
            } else {
                VStack(spacing: 0) {
                    self.topBar
                    self.hero(for: focused)
                    self.content(rows: rows)
                }
                .background { self.backdrop(for: focused) }
            }
        }
        .background(Color.black)
        .task(id: self.tab) { await self.loadCurrentTab() }
        .onAppear {
            WatchInputHub.shared.handler = { action in self.handle(action) }
            WatchInputHub.shared.start()
        }
        .onDisappear {
            WatchInputHub.shared.handler = nil
            WatchInputHub.shared.stop()
            self.playback.close()
        }
        .onChange(of: self.authService.hasPersonalAccount) {
            if !self.visibleTabs.contains(self.tab) { self.tab = .home }
        }
    }

    private func backdrop(for video: YouTubeVideo?) -> some View {
        GeometryReader { proxy in
            ZStack {
                Color.black
                if let url = video?.thumbnailURL {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                                .frame(width: proxy.size.width, height: proxy.size.height)
                                .clipped()
                                .blur(radius: 40)
                                .drawingGroup()
                                .opacity(0.5).transition(.opacity)
                        }
                    }
                    .id(url)
                }
                LinearGradient(colors: [.black.opacity(0.55), .clear, .black.opacity(0.75)], startPoint: .top, endPoint: .bottom)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.5), value: video?.videoId)
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Image(systemName: "snowflake").font(.system(size: 22, weight: .semibold)).foregroundStyle(Color.accentColor)
            Text("Snowdrop Watch").font(.system(size: 20, weight: .bold, design: .rounded))
            Spacer()
            ForEach(self.visibleTabs) { item in
                Button {
                    self.select(item)
                } label: {
                    Label(item.title, systemImage: item.symbol)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 14).frame(height: 34)
                        .foregroundStyle(item == self.tab ? Color.white : Color.secondary)
                        .background {
                            if item == self.tab { Capsule().fill(Color.accentColor.gradient) } else { Capsule().fill(.white.opacity(0.08)) }
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer()
            TimelineView(.everyMinute) { timeline in
                Text(timeline.date, format: .dateTime.hour().minute())
                    .font(.system(size: 18, weight: .semibold, design: .rounded)).monospacedDigit()
            }
            Button {
                self.close()
            } label: {
                Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).frame(width: 34, height: 34).background(.white.opacity(0.1), in: Circle())
            }
            .buttonStyle(.plain)
            .help("Leave Watch")
        }
        .padding(.horizontal, 36).padding(.top, 22).padding(.bottom, 8)
    }

    private func hero(for video: YouTubeVideo?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if self.tab == .search {
                self.searchField
            } else if let video {
                Text(video.title)
                    .font(.system(size: 34, weight: .bold, design: .rounded)).lineLimit(2)
                HStack(spacing: 10) {
                    if let channel = video.channelName { Text(channel).fontWeight(.semibold) }
                    if let views = video.viewCountText { Text(views) }
                    if let published = video.publishedText { Text(published) }
                    if let length = video.lengthText { Text(length).monospacedDigit() }
                    if video.isLive { Text("LIVE").font(.caption.bold()).padding(.horizontal, 6).padding(.vertical, 2).background(.red, in: Capsule()) }
                }
                .font(.system(size: 15, design: .rounded)).foregroundStyle(.secondary)
            }
        }
        .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
        .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
        .padding(.horizontal, 44).padding(.vertical, 10)
        .animation(.smooth(duration: 0.25), value: video?.videoId)
    }

    private var searchField: some View {
        WatchSearchField(search: self.store.search, isFocused: self.$searchFocused) {
            self.row = 0
            self.column = 0
        }
    }

    @ViewBuilder
    private func content(rows: [WatchRow]) -> some View {
        if rows.isEmpty {
            self.placeholder
        } else {
            ScrollViewReader { reader in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 26) {
                        ForEach(Array(rows.enumerated()), id: \.element.id) { index, shelf in
                            WatchShelf(row: shelf, focusedColumn: index == self.row ? self.column : nil) { column in
                                self.row = index
                                self.column = column
                                self.open(shelf.videos[column])
                            }
                            .id(shelf.id)
                        }
                    }
                    .padding(.vertical, 20)
                }
                .onChange(of: self.row) { _, new in
                    guard rows.indices.contains(new) else { return }
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { reader.scrollTo(rows[new].id, anchor: .center) }
                }
            }
        }
    }

    @ViewBuilder
    private var placeholder: some View {
        VStack(spacing: 14) {
            switch self.loadingState {
            case .loading, .loadingMore:
                ProgressView().controlSize(.large)
                Text("Loading…").foregroundStyle(.secondary)
            case let .error(error):
                Image(systemName: "exclamationmark.triangle").font(.system(size: 34))
                Text(error.message).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Text("Press A to try again").font(.caption).foregroundStyle(.tertiary)
            default:
                Image(systemName: self.tab == .search ? "magnifyingglass" : "tray").font(.system(size: 34)).foregroundStyle(.secondary)
                Text(self.tab == .search ? "Type a search and press Return" : "Nothing here yet").foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func select(_ item: WatchTab) {
        guard item != self.tab else { return }
        self.tab = item
        self.row = 0
        self.column = 0
        self.searchFocused = item == .search
    }

    private func loadCurrentTab() async {
        switch self.tab {
        case .home: await self.store.home.load()
        case .search: break
        case .subscriptions: await self.store.subscriptions.load()
        case .history: await self.store.history.load()
        }
    }

    private func open(_ video: YouTubeVideo) {
        self.playback.open(video)
    }

    private func loadMoreIfNeeded(rowCount: Int) async {
        guard self.row >= rowCount - 2 else { return }
        switch self.tab {
        case .home: await self.store.home.loadMore()
        case .search: await self.store.search.loadMore()
        case .subscriptions: await self.store.subscriptions.loadMore()
        case .history: await self.store.history.loadMore()
        }
    }

    private func handle(_ action: WatchAction) -> Bool {
        if self.playback.isOpen {
            if !self.playback.handle(action), action == .back { self.playback.close() }
            return true
        }
        if self.searchFocused { return false }
        let rows = self.rows
        switch action {
        case .left: self.column = max(self.column - 1, 0)
        case .right:
            let count = rows.indices.contains(self.row) ? rows[self.row].videos.count : 0
            self.column = min(self.column + 1, max(count - 1, 0))
        case .up: self.move(by: -1, in: rows)
        case .down: self.move(by: 1, in: rows)
        case .select:
            if let video = self.focusedVideo(in: rows) {
                self.open(video)
            } else {
                Task { await self.loadCurrentTab() }
            }
        case .back:
            if self.tab == .home { self.close() } else { self.select(.home) }
        case .previousTab: self.step(tab: -1)
        case .nextTab: self.step(tab: 1)
        case .playPause, .seekBack, .seekForward: return false
        }
        return true
    }

    private func move(by delta: Int, in rows: [WatchRow]) {
        guard !rows.isEmpty else { return }
        let next = min(max(self.row + delta, 0), rows.count - 1)
        guard next != self.row else {
            if delta < 0, self.tab == .search { self.searchFocused = true }
            return
        }
        self.row = next
        self.column = min(self.column, max(rows[next].videos.count - 1, 0))
        Task { await self.loadMoreIfNeeded(rowCount: rows.count) }
    }

    private func step(tab delta: Int) {
        let tabs = self.visibleTabs
        guard let index = tabs.firstIndex(of: self.tab), !tabs.isEmpty else { return }
        self.select(tabs[(index + delta + tabs.count) % tabs.count])
    }
}

private struct WatchShelf: View {
    let row: WatchRow
    let focusedColumn: Int?
    let open: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title = self.row.title {
                Text(title).font(.system(size: 22, weight: .bold, design: .rounded)).padding(.horizontal, 44)
            }
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 22) {
                        ForEach(Array(self.row.videos.enumerated()), id: \.element.id) { index, video in
                            WatchCard(video: video, isFocused: index == self.focusedColumn)
                                .equatable()
                                .frame(width: 300)
                                .id(video.id)
                                .onTapGesture { self.open(index) }
                        }
                    }
                    .padding(.horizontal, 44).padding(.vertical, 18)
                }
                .onChange(of: self.focusedColumn) { _, new in
                    guard let new, self.row.videos.indices.contains(new) else { return }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { reader.scrollTo(self.row.videos[new].id, anchor: .center) }
                }
            }
        }
    }
}

private struct WatchCard: View, Equatable {
    let video: YouTubeVideo
    let isFocused: Bool

    nonisolated static func == (lhs: WatchCard, rhs: WatchCard) -> Bool {
        lhs.video.id == rhs.video.id && lhs.isFocused == rhs.isFocused
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VideoThumbnailView(video: self.video, cornerRadius: 16)
            Text(self.video.title)
                .font(.system(size: 15, weight: .semibold, design: .rounded)).lineLimit(2)
            if let channel = self.video.channelName {
                Text(channel).font(.system(size: 13, design: .rounded)).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .padding(8)
        .background {
            if self.isFocused { RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.white.opacity(0.12)) }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(self.isFocused ? Color.accentColor : .clear, lineWidth: 3)
        }
        .scaleEffect(self.isFocused ? 1.06 : 1)
        .shadow(color: self.isFocused ? Color.accentColor.opacity(0.4) : .clear, radius: 10, y: 4)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: self.isFocused)
        .contentShape(Rectangle())
    }
}

private struct WatchSearchField: View {
    @Bindable var search: YouTubeSearchViewModel
    var isFocused: FocusState<Bool>.Binding
    let didSubmit: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Search YouTube with the keyboard", text: self.$search.query)
                .textFieldStyle(.plain)
                .font(.system(size: 22, weight: .medium, design: .rounded))
                .focused(self.isFocused)
                .onSubmit {
                    self.isFocused.wrappedValue = false
                    self.didSubmit()
                    Task { await self.search.submit() }
                }
        }
        .padding(.horizontal, 18).frame(height: 54).frame(maxWidth: 640)
        .background(.white.opacity(0.1), in: Capsule())
        .overlay {
            Capsule().strokeBorder(self.isFocused.wrappedValue ? Color.accentColor : .white.opacity(0.15), lineWidth: self.isFocused.wrappedValue ? 2 : 1)
        }
    }
}

struct WatchRootView: View {
    @State private var store: YouTubeViewModelStore
    @State private var playback: WatchPlayback
    let close: () -> Void

    init(client: any YouTubeClientProtocol, webKitManager: WebKitManager, close: @escaping () -> Void) {
        self._store = State(initialValue: YouTubeViewModelStore(client: client))
        self._playback = State(initialValue: WatchPlayback(client: client, webKitManager: webKitManager))
        self.close = close
    }

    var body: some View {
        WatchLayoutView(store: self.store, playback: self.playback, close: self.close)
            .preferredColorScheme(.dark)
    }
}
