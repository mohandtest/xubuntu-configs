#!/bin/bash

echo "=== Screen Detection Test ==="

# Test screen detection methods
echo "1. Using xdpyinfo:"
screen_width=$(xdpyinfo | grep dimensions | awk '{print $2}' | cut -d'x' -f1)
screen_height=$(xdpyinfo | grep dimensions | awk '{print $2}' | cut -d'x' -f2)
echo "   Resolution: ${screen_width}x${screen_height}"

echo
echo "2. Using xrandr:"
xrandr_res=$(xrandr --current | grep '*' | head -1 | awk '{print $1}')
echo "   Resolution: $xrandr_res"

echo
echo "3. Popup positioning calculation:"
popup_width=200
popup_height=140
margin=20
panel_height=40
pos_x=$((screen_width - popup_width - margin))
pos_y=$((screen_height - popup_height - panel_height - margin))

echo "   Popup size: ${popup_width}x${popup_height}"
echo "   Position: x=$pos_x, y=$pos_y"
echo "   Bottom-right corner position should be safe"

echo
echo "4. Testing small popup (will auto-close in 3 seconds):"
yad --text="Test popup\nPosition check" \
    --button="OK:0" \
    --width=200 \
    --height=100 \
    --posx=$pos_x \
    --posy=$pos_y \
    --timeout=3 \
    --center \
    --on-top \
    --undecorated