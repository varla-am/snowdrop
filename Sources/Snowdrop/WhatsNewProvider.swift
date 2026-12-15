import Foundation

// MARK: - WhatsNewProvider

/// Provides "What's New" entries from GitHub release notes, with a static fallback.
enum WhatsNewProvider {
    /// GitHub repo for fetching release notes.
    private static let owner = "varla-am"
    private static let repo = "kaset-snowdrop"

    /// Static fallback entries used when the network is unavailable.
    static let fallbackCollection: [WhatsNew] = [
        WhatsNew(
            version: "1.6.0",
            title: "What's New in Snowdrop 1.6.0",
            features: [
                .init(
                    icon: "tv",
                    title: "Watch Mode",
                    subtitle: "A full-screen YouTube made for a controller or a remote, in its own window with its own player"
                ),
                .init(
                    icon: "gamecontroller",
                    title: "Controller and Keyboard",
                    subtitle: "D-pad, stick and buttons, or the arrow keys, Return, Space and Esc"
                ),
                .init(
                    icon: "command",
                    title: "Enter Watch Mode",
                    subtitle: "Window menu or Option-Command-T; snowdrop://watch opens it from anywhere"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.5.2",
            title: "What's New in Snowdrop 1.5.2",
            features: [
                .init(
                    icon: "captions.bubble",
                    title: "Subtitles Show Up Again",
                    subtitle: "Snowdrop's subtitle bubble was drawn but hidden; now you can see it"
                ),
                .init(
                    icon: "textformat.size.smaller",
                    title: "Extra Small Subtitles",
                    subtitle: "A slim strip low on the video, for when you barely want them"
                ),
                .init(
                    icon: "rectangle.bottomthird.inset.filled",
                    title: "Controls Fade in Full Screen",
                    subtitle: "The player bar and cursor hide after a few still seconds while the video plays"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.5.1",
            title: "What's New in Snowdrop 1.5.1",
            features: [
                .init(
                    icon: "bubble.left.and.bubble.right",
                    title: "Live Chat Window",
                    subtitle: "On streams, open YouTube's live chat in its own window, in Snowdrop's theme"
                ),
                .init(
                    icon: "captions.bubble",
                    title: "Better Subtitles",
                    subtitle: "Japanese in Latin letters, plus subtitle size and how many lines show"
                ),
                .init(
                    icon: "slider.horizontal.below.rectangle",
                    title: "Player Bar Fixes",
                    subtitle: "Menus open again, buttons have more room and stay inside the bar"
                ),
                .init(
                    icon: "arrow.down.circle",
                    title: "Updates",
                    subtitle: "The updater understands nightly release tags"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.5.0",
            title: "What's New in Snowdrop 1.5",
            features: [
                .init(
                    icon: "person.crop.circle",
                    title: "Your You Page",
                    subtitle: "History, Watch Later, Liked and your saved collections as tiles, your latest videos in a row you can scroll sideways, and a bar with your favourite channels"
                ),
                .init(
                    icon: "slider.horizontal.3",
                    title: "Personalize You",
                    subtitle: "Pick channels (search all of YouTube), collections and what the video row switches between"
                ),
                .init(
                    icon: "sparkles",
                    title: "Recommended",
                    subtitle: "Recommendations under your videos, scrolling on their own while the rest of the page stays put"
                ),
                .init(
                    icon: "opticaldisc",
                    title: "New Icon",
                    subtitle: "A light blue record with a snowflake"
                ),
                .init(
                    icon: "arrow.down.circle",
                    title: "Updates That Work",
                    subtitle: "The update dialog now opens the download when the app can't replace itself"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.4.0",
            title: "What's New in Snowdrop 1.4",
            features: [
                .init(
                    icon: "person.crop.rectangle",
                    title: "Real Channel Pages",
                    subtitle: "Videos, Shorts, Live and Podcasts tabs plus channel collections, a banner, and a Subscribe button that follows your YouTube account"
                ),
                .init(
                    icon: "magnifyingglass",
                    title: "Search Like YouTube",
                    subtitle: "Your YouTube search history when the box is empty, live suggestions while you type, and a grid with big videos, Shorts and channel cards"
                ),
                .init(
                    icon: "person.crop.circle",
                    title: "Account in the Corner",
                    subtitle: "Your avatar sits in the top-right corner of YouTube for quick account switching"
                ),
                .init(
                    icon: "sparkles",
                    title: "Cleaner Look",
                    subtitle: "Music pages blend into the window instead of a dark slab, the sidebar keeps working while a video plays, and the player bar adapts to narrow windows"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.3",
            title: "What's New in Snowdrop 1.3",
            features: [
                .init(
                    icon: "opticaldisc",
                    title: "Vinyl Desktop Wallpaper",
                    subtitle: "A turntable on your desktop: your cover spins on the record, the tonearm swings in and out, and it keeps running with the window hidden"
                ),
                .init(
                    icon: "moon.stars",
                    title: "Day and Night",
                    subtitle: "The desk fades from day into night on a schedule you set in Appearance, or you can pin it to day or night"
                ),
                .init(
                    icon: "bolt.fill",
                    title: "Light on Battery",
                    subtitle: "Drawn live and only while something moves, so an idle wallpaper uses no GPU"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.2.1",
            title: "What's New in Snowdrop 1.2.1",
            features: [
                .init(
                    icon: "forward.end.fill",
                    title: "YouTube Autoplay",
                    subtitle: "When a video ends, the next one starts on its own and the page follows it"
                ),
                .init(
                    icon: "keyboard",
                    title: "Media Keys for Video",
                    subtitle: "F7 and F9 now work while a YouTube video is playing"
                ),
                .init(
                    icon: "lock.shield",
                    title: "Safer Web Views",
                    subtitle: "Popups are blocked, the sign-in sheet stays on Google pages, and extension pages no longer reload by themselves"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.2.0",
            title: "What's New in Snowdrop 1.2",
            features: [
                .init(
                    icon: "keyboard",
                    title: "YouTube Keys",
                    subtitle: "K pauses, J and L jump 10 seconds, C toggles subtitles, F goes fullscreen"
                ),
                .init(
                    icon: "person.crop.circle",
                    title: "Channel Avatars",
                    subtitle: "Video cards show the channel picture instead of a letter"
                ),
                .init(
                    icon: "arrow.up.left.and.arrow.down.right",
                    title: "One Fullscreen",
                    subtitle: "Double click, F or the player bar button open the same video window"
                ),
                .init(
                    icon: "sparkles",
                    title: "Polish",
                    subtitle: "Queue and lyrics sit below the top bar, handles show with @, release notes come from the Snowdrop repository"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
        WhatsNew(
            version: "1.0.0",
            title: "What's New in Snowdrop",
            features: [
                .init(
                    icon: "play.circle.fill",
                    title: "Background Playback",
                    subtitle: "Keep listening even when the window is closed"
                ),
                .init(
                    icon: "rectangle.grid.2x2.fill",
                    title: "Native Interface",
                    subtitle: "Built with SwiftUI for a true macOS experience"
                ),
                .init(
                    icon: "keyboard.fill",
                    title: "Media Keys",
                    subtitle: "Control playback with your keyboard"
                ),
                .init(
                    icon: "person.crop.circle.badge.checkmark",
                    title: "Guest Browsing",
                    subtitle: "Browse public music and videos without signing in"
                ),
            ],
            learnMoreURL: URL(string: "https://github.com/varla-am/kaset-snowdrop/releases")
        ),
    ]

    // MARK: - Fetch from GitHub

    /// Fetches release notes pinned to the current app version from GitHub.
    /// Falls back only to a static entry for that exact version.
    static func fetchWhatsNew(
        for currentVersion: WhatsNew.Version = .current(),
        store: WhatsNewVersionStore = WhatsNewVersionStore(),
        respectingPresentedVersions: Bool = true,
        session: URLSession = .shared
    ) async -> WhatsNew? {
        if respectingPresentedVersions, store.hasPresented(currentVersion) {
            return nil
        }

        // Try fetching from GitHub releases
        if let dynamic = await fetchFromGitHub(for: currentVersion, session: session) {
            return dynamic
        }

        // Fall back to static collection
        return Self.staticWhatsNew(
            for: currentVersion,
            store: store,
            respectingPresentedVersions: respectingPresentedVersions
        )
    }

    /// Version-gating against the static fallback collection (synchronous).
    static func staticWhatsNew(
        for currentVersion: WhatsNew.Version = .current(),
        store: WhatsNewVersionStore = WhatsNewVersionStore(),
        respectingPresentedVersions: Bool = true
    ) -> WhatsNew? {
        if respectingPresentedVersions, store.hasPresented(currentVersion) {
            return nil
        }

        return self.fallbackCollection.first { $0.version == currentVersion }
    }

    // MARK: - GitHub API

    private static func fetchFromGitHub(
        for version: WhatsNew.Version,
        session: URLSession = .shared
    ) async -> WhatsNew? {
        for tag in self.releaseTags(for: version) {
            guard let whatsNew = await fetchRelease(tag: tag, session: session) else {
                continue
            }

            guard whatsNew.version == version else {
                DiagnosticsLogger.app.debug(
                    "Ignoring release notes for \(whatsNew.version.description); expected \(version.description)"
                )
                continue
            }

            return whatsNew
        }

        return nil
    }

    /// Returns semantically equivalent tag spellings without considering another app version.
    private static func releaseTags(for version: WhatsNew.Version) -> [String] {
        let canonicalCore = "\(version.major).\(version.minor).\(version.patch)"
        let suffix = version.description.dropFirst(canonicalCore.count)
        var tags = ["v\(version.description)"]

        if version.patch == 0 {
            tags.append("v\(version.major).\(version.minor)\(suffix)")
            if version.minor == 0 {
                tags.append("v\(version.major)\(suffix)")
            }
        }

        // Snowdrop releases are tagged `release-vX.Y`; plain `vX.Y` stays as a fallback.
        return tags.map { "release-\($0)" } + tags
    }

    /// Fetches a release by tag — useful for testing a specific version.
    static func fetchForTag(_ tag: String, session: URLSession = .shared) async -> WhatsNew? {
        let urlString = "https://api.github.com/repos/\(Self.owner)/\(Self.repo)/releases/tags/\(tag)"
        guard let url = URL(string: urlString) else { return nil }
        return await Self.performRequest(url: url, session: session)
    }

    private static func fetchRelease(tag: String, session: URLSession = .shared) async -> WhatsNew? {
        await self.fetchForTag(tag, session: session)
    }

    private static func performRequest(url: URL, session: URLSession = .shared) async -> WhatsNew? {
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 10

        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200
            else {
                return nil
            }
            return Self.parseRelease(data: data)
        } catch {
            DiagnosticsLogger.app.debug("Failed to fetch release notes: \(error.localizedDescription)")
            return nil
        }
    }

    private static func parseRelease(data: Data) -> WhatsNew? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let tagName = json["tag_name"] as? String,
              let body = json["body"] as? String,
              let htmlURL = json["html_url"] as? String
        else {
            return nil
        }

        let bareTag = tagName.hasPrefix("release-") ? String(tagName.dropFirst("release-".count)) : tagName
        let versionString = bareTag.hasPrefix("v") ? String(bareTag.dropFirst()) : bareTag
        let version = WhatsNew.Version(stringLiteral: versionString)
        let name = json["name"] as? String
        let title = name ?? "What's New in Snowdrop \(versionString)"

        return WhatsNew(
            version: version,
            title: title,
            releaseNotes: Self.cleanReleaseBody(body),
            learnMoreURL: URL(string: htmlURL)
        )
    }

    /// Cleans up GitHub release body by extracting the preferred changelog section
    /// when present, while stripping wrapper sections that the sheet UI doesn't need.
    private static func cleanReleaseBody(_ body: String) -> String {
        let hiddenHeadings: Set = [
            "whats new",
            "whats changed",
            "installation",
            "verification",
            "new contributors",
            "full changelog",
        ]
        let preferredHeadings: Set = [
            "whats new",
            "whats changed",
        ]

        let normalizedBody = body
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        let lines = normalizedBody.components(separatedBy: "\n")
        let relevantLines = Self.extractSection(from: lines, preferredHeadings: preferredHeadings) ?? lines
        let result = Self.removingHiddenSections(from: relevantLines, hiddenHeadings: hiddenHeadings)
        let collapsedResult = Self.collapsingBlankLines(in: result)

        return collapsedResult.joined(separator: "\n")
    }

    private static func extractSection(from lines: [String], preferredHeadings: Set<String>) -> [String]? {
        guard let startIndex = lines.firstIndex(where: { line in
            guard let heading = Self.markdownHeading(in: line) else {
                return false
            }
            return preferredHeadings.contains(heading.text)
        }),
            let startHeading = markdownHeading(in: lines[startIndex])
        else {
            return nil
        }

        var result: [String] = []
        var index = startIndex + 1

        while index < lines.count {
            if let heading = Self.markdownHeading(in: lines[index]), heading.level <= startHeading.level {
                break
            }

            result.append(lines[index])
            index += 1
        }

        return result
    }

    private static func removingHiddenSections(from lines: [String], hiddenHeadings: Set<String>) -> [String] {
        var result: [String] = []
        var hiddenSectionLevel: Int?
        var index = 0

        while index < lines.count {
            let line = lines[index]
            let heading = Self.markdownHeading(in: line)

            if let hiddenSectionLevel {
                if let heading, heading.level <= hiddenSectionLevel {
                    // Resume at the next sibling heading and evaluate it normally.
                } else {
                    index += 1
                    continue
                }
            }

            if let heading, hiddenHeadings.contains(heading.text) {
                hiddenSectionLevel = heading.level
                index += 1
                continue
            }

            hiddenSectionLevel = nil
            result.append(line)
            index += 1
        }

        return result
    }

    private static func collapsingBlankLines(in lines: [String]) -> [String] {
        var collapsedResult: [String] = []
        var previousWasBlank = false

        for line in lines {
            let isBlank = line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            if isBlank, previousWasBlank {
                continue
            }

            collapsedResult.append(line)
            previousWasBlank = isBlank
        }

        // Trim leading/trailing blank lines
        while collapsedResult.first?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
            collapsedResult.removeFirst()
        }
        while collapsedResult.last?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
            collapsedResult.removeLast()
        }

        return collapsedResult
    }

    private static func markdownHeading(in line: String) -> (level: Int, text: String)? {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.first == "#" else {
            return nil
        }

        let level = trimmed.prefix(while: { $0 == "#" }).count
        guard (1 ... 6).contains(level) else {
            return nil
        }

        let remainder = String(trimmed.dropFirst(level))
        guard remainder.first == " " else {
            return nil
        }

        var text = remainder.trimmingCharacters(in: .whitespacesAndNewlines)
        if let trailingHashes = text.range(of: #"\s+#+$"#, options: .regularExpression) {
            text.removeSubrange(trailingHashes)
        }

        return (level, Self.normalizedHeadingText(text))
    }

    private static func normalizedHeadingText(_ text: String) -> String {
        text
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
    }
}
