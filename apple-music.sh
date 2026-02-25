#!/bin/bash
# Apple Music CLI for OpenClaw
# Controls Apple Music using AppleScript

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper function to run AppleScript
run_as() {
    osascript -e "$1" 2>/dev/null
}

# Get current track info
get_current_track() {
    track=$(run_as 'tell application "Music" to get name of current track')
    artist=$(run_as 'tell application "Music" to get artist of current track')
    album=$(run_as 'tell application "Music" to get album of current track')
    duration=$(run_as 'tell application "Music" to get duration of current track')
    
    # Convert duration to minutes:seconds
    if [ -n "$duration" ]; then
        mins=$((duration / 60))
        secs=$((duration % 60))
        time="${mins}:$(printf "%02d" $secs)"
    else
        time="--:--"
    fi
    
    echo "🎵 $track"
    echo "👤 $artist"
    echo "💿 $album"
    echo "⏱️ $time"
}

# Parse command
case "$1" in
    play)
        if [ -z "$2" ]; then
            # Just play
            run_as 'tell application "Music" to play'
            echo "▶️ Playing"
        else
            # Search and play
            query="$2"
            run_as "tell application \"Music\" to search for \"$query\""
            sleep 1
            run_as 'tell application "Music" to play first item of search results'
            echo "🔍 Playing: $query"
        fi
        ;;
    pause)
        run_as 'tell application "Music" to pause'
        echo "⏸️ Paused"
        ;;
    toggle)
        state=$(run_as 'tell application "Music" to player state')
        if [ "$state" = "playing" ]; then
            run_as 'tell application "Music" to pause'
            echo "⏸️ Paused"
        else
            run_as 'tell application "Music" to play'
            echo "▶️ Playing"
        fi
        ;;
    next)
        run_as 'tell application "Music" to next track'
        sleep 1
        get_current_track
        ;;
    prev|previous)
        run_as 'tell application "Music" to previous track'
        sleep 1
        get_current_track
        ;;
    status)
        get_current_track
        ;;
    current)
        run_as 'tell application "Music" to get name of current track'
        ;;
    artist)
        run_as 'tell application "Music" to get artist of current track'
        ;;
    volume)
        case "$2" in
            up)
                current=$(run_as 'output volume of (get volume settings)')
                new=$((current + 10))
                if [ $new -gt 100 ]; then new=100; fi
                run_as "set volume output volume $new"
                echo "🔊 Volume: $new%"
                ;;
            down)
                current=$(run_as 'output volume of (get volume settings)')
                new=$((current - 10))
                if [ $new -lt 0 ]; then new=0; fi
                run_as "set volume output volume $new"
                echo "🔉 Volume: $new%"
                ;;
            [0-9]*)
                run_as "set volume output volume $2"
                echo "🔊 Volume: $2%"
                ;;
            *)
                current=$(run_as 'output volume of (get volume settings)')
                echo "Volume: $current%"
                ;;
        esac
        ;;
    playlist)
        if [ -n "$2" ]; then
            run_as "tell application \"Music\" to play user playlist \"$2\""
            echo "🎶 Playing playlist: $2"
        else
            echo "Usage: apple-music playlist <playlist-name>"
        fi
        ;;
    help|--help|-h)
        echo "🎵 Apple Music CLI"
        echo ""
        echo "Usage: apple-music <command> [args]"
        echo ""
        echo "Commands:"
        echo "  play [query]     - Play or search and play"
        echo "  pause            - Pause playback"
        echo "  toggle           - Toggle play/pause"
        echo "  next             - Next track"
        echo "  prev|previous   - Previous track"
        echo "  status           - Show current track info"
        echo "  current          - Show current track name"
        echo "  artist           - Show current artist"
        echo "  volume [up|down|<0-100>] - Control volume"
        echo "  playlist <name>  - Play playlist"
        ;;
    *)
        echo "🎵 Apple Music"
        echo "Use 'apple-music help' for usage information"
        ;;
esac
