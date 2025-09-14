#!/bin/bash

echo "Testing width change..."

# Test with old width (165px)
echo "1. Testing old width (165px):"
yad --text="OLD WIDTH\n165 pixels" \
    --width=165 \
    --height=120 \
    --posx=1450 \
    --posy=900 \
    --timeout=3 \
    --undecorated \
    --on-top &

sleep 3.5

# Test with new width (115px)
echo "2. Testing new width (115px):"
yad --text="NEW WIDTH\n115 pixels" \
    --width=115 \
    --height=120 \
    --posx=1450 \
    --posy=900 \
    --timeout=3 \
    --undecorated \
    --on-top &

sleep 3.5

echo "3. Width difference should be visible - new popup is 50px narrower"
echo "4. Testing actual popup script..."

# Test the actual script if music is playing
playerctl status >/dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "Music detected - testing actual popup:"
    /home/mo/.config/genmon/popup.sh &
    sleep 2
    pkill -f "yad.*genmon_popup.css"
else
    echo "No music playing - start a song to test the actual popup"
fi