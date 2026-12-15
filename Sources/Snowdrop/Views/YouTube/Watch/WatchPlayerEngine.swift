import AppKit
import Foundation
import Observation
import WebKit

@MainActor
@Observable
final class WatchPlayerEngine {
    let webView: WatchWebView

    private(set) var progress: Double = 0
    private(set) var duration: Double = 0
    private(set) var isPlaying = false
    private(set) var hasVideo = false

    private var pollTask: Task<Void, Never>?
    private var videoId: String?

    private static let styleScript = """
    (function () {
      var s = document.createElement('style');
      s.textContent = 'html,body{background:#000!important;overflow:hidden!important}' +
        'video{position:fixed!important;inset:0!important;width:100vw!important;height:100vh!important;' +
        'object-fit:contain!important;z-index:2147483646!important;background:#000!important}' +
        '.ytp-chrome-top,.ytp-chrome-bottom,.ytp-gradient-top,.ytp-gradient-bottom,.ytp-pause-overlay,' +
        '.ytp-watermark,.ytp-endscreen-content,.ytp-ce-element,.ytp-large-play-button,.ytp-cued-thumbnail-overlay,' +
        'ytd-masthead,#masthead-container,#secondary,#below,#related,tp-yt-paper-dialog{display:none!important}';
      (document.head || document.documentElement).appendChild(s);
    })();
    """

    init(webKitManager: WebKitManager) {
        let configuration = webKitManager.createWebViewConfiguration()
        configuration.userContentController.addUserScript(
            WKUserScript(source: Self.styleScript, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        )
        let webView = WatchWebView(frame: .zero, configuration: configuration)
        webView.customUserAgent = WebKitManager.userAgent
        webView.setValue(false, forKey: "drawsBackground")
        self.webView = webView
    }

    func load(videoId: String) {
        self.reset()
        self.videoId = videoId
        guard let url = Self.watchURL(for: videoId) else { return }
        self.webView.load(URLRequest(url: url))
        self.startPolling()
    }

    func unload() {
        self.reset()
        self.videoId = nil
        self.webView.loadHTMLString("", baseURL: nil)
    }

    private func reset() {
        self.pollTask?.cancel()
        self.pollTask = nil
        self.progress = 0
        self.duration = 0
        self.isPlaying = false
        self.hasVideo = false
    }

    private static func watchURL(for videoId: String) -> URL? {
        guard Self.isPlausible(videoId: videoId) else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(videoId)")
    }

    private static func isPlausible(videoId: String) -> Bool {
        !videoId.isEmpty && videoId.count <= 32 && videoId.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }
    }

    func togglePlay() {
        let wantPlay = !self.isPlaying
        let script = """
        (function(){var p=document.getElementById('movie_player');var v=document.querySelector('video');
        if(\(wantPlay)){ if(p&&p.playVideo){p.playVideo()}else if(v){v.play()} }
        else { if(p&&p.pauseVideo){p.pauseVideo()}else if(v){v.pause()} }})();
        """
        self.run(script)
        self.isPlaying = wantPlay
    }

    func seek(by seconds: Double) {
        guard seconds.isFinite else { return }
        let target = max(self.progress + seconds, 0)
        let limited = self.duration > 0 ? min(target, self.duration) : target
        self.run("(function(){var p=document.getElementById('movie_player');var v=document.querySelector('video');if(p&&p.seekTo){p.seekTo(\(limited),true)}else if(v){v.currentTime=\(limited)}})();")
        self.progress = limited
    }

    private func run(_ script: String) {
        self.webView.evaluateJavaScript(script, completionHandler: nil)
    }

    private func startPolling() {
        self.pollTask?.cancel()
        self.pollTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(500))
                guard let self, !Task.isCancelled else { return }
                await self.poll()
            }
        }
    }

    private func poll() async {
        let script = "(function(){var v=document.querySelector('video');if(!v)return null;return JSON.stringify({t:v.currentTime,d:v.duration||0,p:!v.paused&&!v.ended});})()"
        guard let json = try? await self.webView.evaluateJavaScript(script) as? String,
              let data = json.data(using: .utf8),
              let state = try? JSONDecoder().decode(PageState.self, from: data)
        else {
            self.hasVideo = false
            return
        }
        self.hasVideo = true
        self.progress = state.t.isFinite ? state.t : 0
        self.duration = state.d.isFinite ? state.d : 0
        self.isPlaying = state.p
    }

    private struct PageState: Decodable {
        let t: Double
        let d: Double
        let p: Bool
    }
}

final class WatchWebView: WKWebView {
    override var acceptsFirstResponder: Bool {
        false
    }

    override func keyDown(with _: NSEvent) {}

    override func keyUp(with _: NSEvent) {}

    override func performKeyEquivalent(with _: NSEvent) -> Bool {
        false
    }
}
