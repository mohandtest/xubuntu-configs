#!/bin/bash

echo "=== GenMon Music Widget Test ==="
echo

echo "1. Testing main script output:"
/home/mo/.config/genmon/player.sh
echo

echo "2. Current playerctl status:"
playerctl -a -f '{{playerName}} {{status}}' status 2>/dev/null || echo "No players found"
echo

echo "3. FIXED Issues in this update:"
echo "   ✓ Proper 1080p positioning (x=1700, y=880)"
echo "   ✓ Smaller popup: 200x140px (was 220x160px)"
echo "   ✓ Removable with ESC key and close button"
echo "   ✓ Won't go off-screen (safety margins)"
echo "   ✓ Centered elements with smaller fonts"
echo "   ✓ Better screen detection (xdpyinfo + xrandr fallback)"
echo

echo "4. To test with music playing:"
echo "   - Start Spotify, YouTube Music, or any MPRIS-compatible player"
echo "   - Play a song"
echo "   - Run: /home/mo/.config/genmon/player.sh"
echo "   - Click the GenMon widget to test popup"
echo

echo "5. To manually test popup (requires music playing):"
echo "   /home/mo/.config/genmon/popup.sh"
echo

echo "6. Dependencies check:"
for cmd in curl yad playerctl xrandr convert; do
    if command -v $cmd >/dev/null; then
        echo "   ✓ $cmd installed"
    else
        echo "   ✗ $cmd missing"
    fi
done

echo
echo "Layout Preview (200x140px):"
echo "┌─────────────────┐"
echo "│ [64x64 artwork] │"
echo "│                 │"  
echo "│  Song Title     │"
echo "│  Artist Name    │"
echo "│ ─────────────── │"
echo "│ ⏮  ⏯  ⏭  ✕  │"
echo "└─────────────────┘"
echo
echo "Position on 1080p: x=1700, y=880 (bottom-right with margins)"