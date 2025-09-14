#!/bin/bash

# Force test popup with exact dimensions
popup_width=115
popup_height=120
pos_x=1450
pos_y=900

echo "Testing with width=$popup_width"

# CSS for transparency and styling
css_file="/tmp/genmon_popup_test.css"
cat > "$css_file" << 'EOF'
window {
    background-color: rgba(45, 45, 45, 0.95);
    border-radius: 8px;
    border: 1px solid rgba(255, 255, 255, 0.1);
}
label {
    color: white;
    font-size: 13px;
}
button {
    background-color: rgba(70, 70, 70, 0.8);
    color: white;
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 4px;
    min-width: 40px;
    min-height: 22px;
    font-size: 12px;
    margin: 0 2px;
}
button:hover {
    background-color: rgba(90, 90, 90, 0.9);
}
EOF

formatted_text="<span size='medium'><b>Test Song</b></span>\n<span size='medium'><i>Test Artist</i></span>"

echo "Running yad with width=$popup_width height=$popup_height x=$pos_x y=$pos_y"

yad --title="" \
    --text="$formatted_text" \
    --image="/usr/share/icons/gnome/48x48/status/media-playback-start.png" \
    --image-on-top \
    --button="⏮:1" \
    --button="⏯:2" \
    --button="⏭:3" \
    --borders=5 \
    --width=$popup_width \
    --height=$popup_height \
    --posx=$pos_x \
    --posy=$pos_y \
    --on-top \
    --skip-taskbar \
    --undecorated \
    --close-on-unfocus \
    --css="$css_file"

rm -f "$css_file"