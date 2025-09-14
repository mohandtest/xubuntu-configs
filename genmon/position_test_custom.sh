#!/bin/bash

echo "=== Custom Positioning Test ==="
echo

echo "1. Your specified coordinates:"
echo "   Top-left:     x=1450, y=900"
echo "   Bottom-right: x=1615, y=1020"
echo "   Size:         165×120 pixels"
echo

echo "2. Testing positioning with a temporary popup..."

# Show a test popup at the exact coordinates
yad --text="Position Test\n165×120 at (1450,900)" \
    --button="OK:0" \
    --width=165 \
    --height=120 \
    --posx=1450 \
    --posy=900 \
    --timeout=3 \
    --on-top \
    --undecorated \
    --center &

echo "   → Test popup should appear at your exact coordinates"
echo "   → Will auto-close in 3 seconds"
echo

wait

echo "3. Updated popup features:"
echo "   ✓ Exact position: x=1450, y=900"
echo "   ✓ Exact size: 165×120 pixels"
echo "   ✓ Smaller artwork: 48×48 pixels"
echo "   ✓ Smaller text and buttons to fit"
echo "   ✓ Reduced borders for more space"
echo

echo "4. Compact layout for 165×120:"
echo "   ┌─────────────────────┐"
echo "   │   [48×48 image]     │"
echo "   │   Song Title        │"
echo "   │   Artist            │"
echo "   │  ⏮   ⏯   ⏭      │"
echo "   └─────────────────────┘"
echo

echo "Ready to test with music!"