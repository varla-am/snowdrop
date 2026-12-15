# 0045: Watch mode in its own window with its own player

Date: 2026-12-15

## Context

Watch is a living-room layout of YouTube for a controller or remote. A first version swapped the main window's
content and reused the shared YouTube player surface. The two layouts fought over the single docked web view,
navigation stack and player bar, which produced crashes (a missing environment object on pushed pages),
double pause toggles and lag.

## Decision

Watch opens through `WatchModeController` as a separate full-screen window and shares only the signed-in
WebKit data store and the `YouTubeClient`. It has its own `YouTubeViewModelStore`, its own `WatchPlayback`
state and its own `WatchPlayerEngine`, a web view that loads the regular watch page (the embeddable player
answers many videos with errors 152 and 153) and is steered through the page's player API. The web view does
not take keyboard focus, so `WatchInputHub` is the only receiver of keys and game controller input. Opening
Watch pauses Snowdrop's own music and video; closing the window stops Watch's playback.

Entry points are Window > Enter Watch Mode and `snowdrop://watch`.

## Consequences

- Nothing done in Watch moves anything in the normal window, and the other way round.
- Playback in Watch relies on YouTube's page structure (`movie_player`, the `video` element), so a page change
  can break it without a compiler error.
- Watch has no comments, chapters or channel pages; related videos are reached from the player.
