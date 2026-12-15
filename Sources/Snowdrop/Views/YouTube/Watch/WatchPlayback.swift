import Observation
import SwiftUI
import WebKit

@MainActor
@Observable
final class WatchPlayback {
    let engine: WatchPlayerEngine

    private(set) var video: YouTubeVideo?
    private(set) var details: YouTubeWatchViewModel?
    private(set) var controlsVisible = true
    private(set) var relatedOpen = false
    private(set) var relatedIndex = 0
    private(set) var interaction = 0

    private var lastPoke = ContinuousClock.now
    private let client: any YouTubeClientProtocol
    private static let seekStep = 10.0

    init(client: any YouTubeClientProtocol, webKitManager: WebKitManager) {
        self.client = client
        self.engine = WatchPlayerEngine(webKitManager: webKitManager)
    }

    var isOpen: Bool {
        self.video != nil
    }

    var related: [YouTubeVideo] {
        (self.details?.data.related ?? []).filter { !$0.isShort }
    }

    func open(_ video: YouTubeVideo) {
        self.details?.cancel()
        let details = YouTubeWatchViewModel(video: video, client: self.client)
        self.details = details
        self.video = video
        self.relatedOpen = false
        self.relatedIndex = 0
        self.poke()
        self.engine.load(videoId: video.videoId)
        Task { await details.load() }
    }

    func close() {
        self.engine.unload()
        self.details?.cancel()
        self.details = nil
        self.video = nil
        self.relatedOpen = false
    }

    func poke() {
        let now = ContinuousClock.now
        if self.controlsVisible, now - self.lastPoke < .milliseconds(500) { return }
        self.lastPoke = now
        self.controlsVisible = true
        self.interaction += 1
    }

    func hideControls() {
        guard !self.relatedOpen else { return }
        self.controlsVisible = false
    }

    func handle(_ action: WatchAction) -> Bool {
        self.poke()
        if self.relatedOpen { return self.handleRelated(action) }
        switch action {
        case .select, .playPause: self.engine.togglePlay()
        case .left, .seekBack: self.engine.seek(by: -Self.seekStep)
        case .right, .seekForward: self.engine.seek(by: Self.seekStep)
        case .down: if !self.related.isEmpty { self.relatedOpen = true }
        case .up, .previousTab, .nextTab: break
        case .back: return false
        }
        return true
    }

    private func handleRelated(_ action: WatchAction) -> Bool {
        let items = self.related
        switch action {
        case .left: self.relatedIndex = max(self.relatedIndex - 1, 0)
        case .right: self.relatedIndex = min(self.relatedIndex + 1, max(items.count - 1, 0))
        case .select: if items.indices.contains(self.relatedIndex) { self.open(items[self.relatedIndex]) }
        case .up, .back: self.relatedOpen = false
        default: break
        }
        return true
    }
}

struct WatchPlayerView: View {
    let playback: WatchPlayback

    private var engine: WatchPlayerEngine {
        self.playback.engine
    }

    private var fraction: Double {
        guard self.engine.duration > 0 else { return 0 }
        return min(max(self.engine.progress / self.engine.duration, 0), 1)
    }

    var body: some View {
        ZStack {
            Color.black
            WatchWebHost(webView: self.engine.webView)
            if !self.engine.hasVideo { ProgressView().controlSize(.large).tint(.white) }
            self.controls
            if self.playback.relatedOpen { self.relatedShelf }
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.25), value: self.playback.controlsVisible)
        .onContinuousHover { phase in
            if case .active = phase { self.playback.poke() }
        }
        .task(id: self.playback.interaction) {
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled, self.engine.isPlaying { self.playback.hideControls() }
        }
    }

    private var title: String {
        self.playback.details?.data.videoTitle ?? self.playback.video?.title ?? ""
    }

    @ViewBuilder
    private var controls: some View {
        if self.playback.controlsVisible { self.controlsContent.transition(.opacity) }
    }

    private var controlsContent: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text(self.title).font(.system(size: 30, weight: .bold, design: .rounded)).lineLimit(2)
                if let name = self.playback.details?.data.channel?.name ?? self.playback.video?.channelName {
                    Text(name).font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(.white.opacity(0.75))
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 44).padding(.top, 56).padding(.bottom, 40)
            .background(LinearGradient(colors: [.black.opacity(0.8), .clear], startPoint: .top, endPoint: .bottom))
            Spacer(minLength: 0)
            self.transport
        }
    }

    private var transport: some View {
        VStack(spacing: 14) {
            HStack(spacing: 28) {
                self.roundButton("gobackward.10") { self.engine.seek(by: -10) }
                self.roundButton(self.engine.isPlaying ? "pause.fill" : "play.fill", large: true) { self.engine.togglePlay() }
                self.roundButton("goforward.10") { self.engine.seek(by: 10) }
            }
            HStack(spacing: 14) {
                Text(Self.clock(self.engine.progress)).monospacedDigit()
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.25))
                        Capsule().fill(Color.accentColor).frame(width: max(proxy.size.width * self.fraction, 0))
                    }
                }
                .frame(height: 6)
                Text(Self.clock(self.engine.duration)).monospacedDigit()
            }
            .font(.system(size: 15, weight: .medium, design: .rounded))
            Text(self.playback.related.isEmpty ? "A play/pause  ·  ◀ ▶ skip 10 s  ·  B back" : "A play/pause  ·  ◀ ▶ skip 10 s  ·  ▼ up next  ·  B back")
                .font(.system(size: 13, design: .rounded)).foregroundStyle(.white.opacity(0.55))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 44).padding(.top, 50).padding(.bottom, 30)
        .background(LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .top, endPoint: .bottom))
    }

    private func roundButton(_ symbol: String, large: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            action()
            self.playback.poke()
        } label: {
            Image(systemName: symbol)
                .font(.system(size: large ? 30 : 22, weight: .bold))
                .frame(width: large ? 72 : 52, height: large ? 72 : 52)
                .background(.white.opacity(large ? 0.22 : 0.12), in: Circle())
        }
        .buttonStyle(.plain)
    }

    private var relatedShelf: some View {
        let items = self.playback.related
        return VStack(alignment: .leading, spacing: 8) {
            Spacer()
            Text("Up next").font(.system(size: 20, weight: .bold, design: .rounded)).padding(.horizontal, 44)
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 18) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, video in
                            VStack(alignment: .leading, spacing: 6) {
                                VideoThumbnailView(video: video, cornerRadius: 12)
                                Text(video.title).font(.system(size: 13, weight: .semibold, design: .rounded)).lineLimit(2)
                            }
                            .frame(width: 240)
                            .padding(6)
                            .overlay {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(index == self.playback.relatedIndex ? Color.accentColor : .clear, lineWidth: 3)
                            }
                            .scaleEffect(index == self.playback.relatedIndex ? 1.05 : 1)
                            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: self.playback.relatedIndex)
                            .id(video.id)
                            .onTapGesture { self.playback.open(video) }
                        }
                    }
                    .padding(.horizontal, 44).padding(.vertical, 12)
                }
                .onChange(of: self.playback.relatedIndex) { _, new in
                    guard items.indices.contains(new) else { return }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { reader.scrollTo(items[new].id, anchor: .center) }
                }
            }
        }
        .foregroundStyle(.white)
        .padding(.bottom, 24)
        .background(LinearGradient(colors: [.clear, .black.opacity(0.92)], startPoint: .top, endPoint: .bottom))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    static func clock(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds > 0 else { return "0:00" }
        let total = Int(seconds)
        let (h, m, s) = (total / 3600, total % 3600 / 60, total % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}

private struct WatchWebHost: NSViewRepresentable {
    let webView: WatchWebView

    func makeNSView(context _: Context) -> WatchWebView {
        self.webView
    }

    func updateNSView(_: WatchWebView, context _: Context) {}
}
