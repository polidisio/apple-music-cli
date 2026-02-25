#!/bin/bash
# Apple Music CLI for OpenClaw
# Controls Apple Music using AppleScript

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Timeout for AppleScript commands (in seconds)
TIMEOUT=3

# Helper function to run AppleScript with timeout
run_as() {
    timeout "$TIMEOUT" osascript -e "$1" 2>/dev/null || echo ""
}

# Get current track info
get_current_track() {
    track=$(run_as 'tell application "Music" to get name of current track')
    artist=$(run_as 'tell application "Music" to get artist of current track')
    album=$(run_as 'tell application "Music" to get album of current track')
    duration=$(run_as 'tell application "Music" to get duration of current track')
    
    # Convert duration to minutes:seconds
    if [ -n "$duration" ] && [ "$duration" != "" ]; then
        mins=$((duration / 60))
        secs=$((duration % 60))
        time="${mins}:$(printf "%02d" $secs)"
    else
        time="--:--"
    fi
    
    if [ -n "$track" ]; then
        echo "🎵 $track"
        echo "👤 $artist"
        echo "💿 $album"
        echo "⏱️ $time"
    else
        echo "❌ No hay canción reproduciéndose"
    fi
}

# Parse command
case "$1" in
    play)
        if [ -z "$2" ]; then
            # Just play
            run_as 'tell application "Music" to play'
            echo "▶️ Reproduciendo"
        else
            # Search and play
            query="$2"
            run_as "tell application \"Music\" to search for \"$query\""
            sleep 1
            run_as 'tell application "Music" to play first item of search results'
            echo "🔍 Reproduciendo: $query"
        fi
        ;;
    pause)
        run_as 'tell application "Music" to pause'
        echo "⏸️ Pausado"
        ;;
    toggle)
        state=$(run_as 'tell application "Music" to player state')
        if [ "$state" = "playing" ]; then
            run_as 'tell application "Music" to pause'
            echo "⏸️ Pausado"
        else
            run_as 'tell application "Music" to play'
            echo "▶️ Reproduciendo"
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
                echo "🔊 Volumen: $new%"
                ;;
            down)
                current=$(run_as 'output volume of (get volume settings)')
                new=$((current - 10))
                if [ $new -lt 0 ]; then new=0; fi
                run_as "set volume output volume $new"
                echo "🔉 Volumen: $new%"
                ;;
            [0-9]*)
                run_as "set volume output volume $2"
                echo "🔊 Volumen: $2%"
                ;;
            *)
                current=$(run_as 'output volume of (get volume settings)')
                echo "Volumen: $current%"
                ;;
        esac
        ;;
    playlist)
        if [ -n "$2" ]; then
            run_as "tell application \"Music\" to play user playlist \"$2\""
            echo "🎶 Reproduciendo playlist: $2"
        else
            echo "Usage: apple-music playlist <nombre>"
        fi
        ;;
    help|--help|-h)
        echo "🎵 Apple Music CLI"
        echo ""
        echo "Usage: apple-music <comando> [args]"
        echo ""
        echo "Comandos:"
        echo "  play [busqueda]   - Reproducir o buscar"
        echo "  pause             - Pausar"
        echo "  toggle            - Play/Pause"
        echo "  next              - Siguiente canción"
        echo "  prev|previous   - Canción anterior"
        echo "  status           - Info de canción actual"
        echo "  current          - Nombre de canción actual"
        echo "  artist           - Artista actual"
        echo "  volume [up|down|<0-100>] - Control volumen"
        echo "  playlist <nombre> - Reproducir playlist"
        ;;
    *)
        echo "🎵 Apple Music"
        echo "Usa 'apple-music help' para ver comandos"
        ;;
esac
