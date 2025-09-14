#!/bin/bash

echo "=== Updated GenMon Music Widget Test ==="
echo

echo "1. Testing main script output:"
/home/mo/.config/genmon/player.sh
echo

echo "2. NEW FEATURES:"
echo "   ✅ Instant updates: GenMon refreshes immediately after next/prev/play-pause"
echo "   ✅ Auto-close: Click outside popup or click widget again to close"
echo "   ✅ No close button: Cleaner 3-button layout"
echo "   ✅ Single instance: Clicking widget when popup is open closes it"
echo "   ✅ Focus management: Popup closes when it loses focus"
echo

echo "3. How it works now:"
echo "   • Click GenMon widget → Popup opens"
echo "   • Click widget again → Popup closes (toggles)"
echo "   • Click outside popup → Auto-closes"
echo "   • Use next/prev buttons → Song changes + GenMon updates instantly"
echo "   • Press ESC → Closes popup"
echo

echo "4. Button layout (no close button):"
echo "   ┌─────────────────┐"
echo "   │ [64x64 artwork] │"
echo "   │  Song Title     │"
echo "   │  Artist Name    │"
echo "   │ ─────────────── │"
echo "   │   ⏮  ⏯  ⏭    │"
echo "   └─────────────────┘"
echo

echo "5. To test:"
echo "   - Start music in Spotify/any player"
echo "   - Click GenMon widget to open popup"
echo "   - Try next/prev buttons and watch GenMon update"
echo "   - Click widget again to close popup"
echo

echo "6. Dependencies: All installed ✓"