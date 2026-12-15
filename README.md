<p align="center">
  <img src="Snowdrop-icon.png" alt="Snowdrop" width="128" height="128">
</p>

<h1 align="center">Snowdrop</h1>
<h2 align="center">A minimalistic custom YouTube Music and YouTube client for macOS</h2>

> [!CAUTION]
> This is an unofficial YouTube Music and YouTube client! Google does not support it.\
> **_YouTube and YouTube Music are trademarks of Google LLC. Snowdrop is not affiliated with, endorsed by or sponsored by Google._**

> [!NOTE]
> This project is forked from sozercan/kaset

<h3 align="center"><b>⭐️ Features</b></h3>

- **🎵 YouTube Music**: Recommendations are organized like in the original YT Music client, in a floating glass sidebar
- **▶️ YouTube**: Switch to regular YouTube with one button at the bottom of the sidebar. The home page follows the original: topic chips on top and a grid of video cards
- **📺 Channels & Search**: Channel pages with all tabs and a Subscribe button; search with your history, suggestions, and a YouTube-style grid
- **🙋 You**: A personal page with your history, Watch Later, liked videos and playlists, your favourite channels in a side bar, and recommendations below. Customize it from the pink button on your avatar
- **📱 Shorts**: A vertical Shorts player with like, dislike, share and next/previous buttons
- **💽 Floating Player**: Floating overlay that shows what is playing, a song or a YouTube video, and lets you control it
- **💬 Subtitles**: A YouTube-style CC button in the player bar. Click to toggle, right-click to pick a language
- **📺 Watch Mode**: A full-screen YouTube made for a controller or a remote, in its own window with its own player. Open it from the Window menu (⌥⌘T) or with `snowdrop://watch`
- **🎨 Themes**: Several color themes, adjustable window transparency and blur
- **🔧 Other**: Almost all features from Kaset: https://github.com/sozercan/kaset

<h3 align="center"><b>📟 Requirements</b></h3>

- **macOS Version**: macOS 15.4 or later (Apple Intelligence features need macOS 26)
- **Other**: Google Account (signed-in playback)

<h3 align="center"><b>🔧 Installation</b></h3>

- Download `Snowdrop-v1.6.0.dmg` from the [latest release](https://github.com/varla-am/snowdrop/releases/tag/release-v1.6.0)
- Open the `.dmg` file
- Drag Snowdrop down onto the Applications folder
- Gatekeeper will block the app from launching because it's not notarized, bypass it by clicking _Right Click -> Open_ or _System Settings -> Privacy & Security -> Open Anyway_

<h3 align="center"><b>✏️ Building</b></h3>

```zsh
git clone https://github.com/varla-am/kaset-snowdrop
cd kaset-snowdrop
xcodebuild -project Snowdrop.xcodeproj -scheme Snowdrop -configuration Release build
```

<h2 align="center"><b>⚙️ Credits</b></h2>

**Snowdrop** is a fork of [Kaset](https://github.com/sozercan/kaset) by sozercan, licensed under the MIT license. See [LICENSE](LICENSE).
