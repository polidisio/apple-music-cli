---
name: apple-music
description: Control Apple Music playback on Mac using AppleScript. Play, pause, next, previous, get current track info, and search.
metadata:
  {
    openclaw:
      { emoji: "🎵", requires: { os: "darwin" } },
  }
  platform: darwin
---

# apple-music

Control Apple Music on your Mac using AppleScript. No additional installation required - uses native macOS commands.

## Setup

No installation needed. Works out of the box on macOS with Apple Music app.

## Commands

### Playback Control

```bash
# Play
apple-music play

# Pause
apple-music pause

# Toggle play/pause
apple-music toggle

# Next track
apple-music next

# Previous track
apple-music previous
```

### Current Track Info

```bash
# Get current track info (artist, album, duration)
apple-music status

# Get current track name only
apple-music current

# Get current artist
apple-music artist
```

### Volume Control

```bash
# Volume up (+10%)
apple-music volume up

# Volume down (-10%)
apple-music volume down

# Set specific volume (0-100)
apple-music volume 50
```

### Search & Play

```bash
# Search and play a song
apple-music play "song name"

# Search and play from specific artist
apple-music play "song name" artist "artist name"
```

### Playlist

```bash
# Play a playlist by name
apple-music playlist "My Playlist"
```

## Usage Examples

```
apple-music status
# Output: "Song Name - Artist (Album) [3:45]"

apple-music play "Dark soundtrack"
# Searches for "Dark soundtrack" and plays first result

apple-music volume up
# Increases volume by 10%
```

## Notes

- Requires Apple Music app installed on macOS
- Uses native AppleScript for control
- Works with Apple Music subscription
