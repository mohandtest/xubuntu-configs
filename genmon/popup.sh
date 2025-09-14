#!/bin/bash

# Prevent multiple instances
lockfile="/tmp/genmon_popup.lock"
if [ -f "$lockfile" ]; then
    # If popup is already open, close it instead
    pkill -f "yad.*genmon_popup.css"
    rm -f "$lockfile"
    exit 0
fi

# Create lock file
echo $$ > "$lockfile"

# Clean up lock file on exit
trap 'rm -f "$lockfile"' EXIT

player=$(playerctl -a -f '{{playerName}} {{status}}' status 2>/dev/null | grep Playing | head -n1 | cut -d ' ' -f1)

# If no playing music, check for paused players
if [ -z "$player" ]; then
    player=$(playerctl -a -f '{{playerName}} {{status}}' status 2>/dev/null | grep Paused | head -n1 | cut -d ' ' -f1)
fi

# If still no player, check for any available player
if [ -z "$player" ]; then
    player=$(playerctl -a -f '{{playerName}} {{status}}' status 2>/dev/null | head -n1 | cut -d ' ' -f1)
fi

# If absolutely no player available, exit
[ -z "$player" ] && exit

title=$(playerctl -p "$player" metadata title 2>/dev/null)
artist=$(playerctl -p "$player" metadata artist 2>/dev/null)
art=$(playerctl -p "$player" metadata mpris:artUrl 2>/dev/null | sed 's/^file:\/\///')

# Handle different artwork sources and resize
artwork_file=""
temp_artwork=""
if [ -n "$art" ]; then
    if [[ "$art" =~ ^https?:// ]]; then
        # Download Spotify/web artwork to temp file
        temp_artwork="/tmp/genmon_artwork_$(date +%s).jpg"
        curl -s "$art" -o "$temp_artwork" 2>/dev/null
        if [ -s "$temp_artwork" ]; then
            # Resize to smaller thumbnail (48x48 for compact window)
            artwork_file="/tmp/genmon_artwork_resized_$(date +%s).jpg"
            convert "$temp_artwork" -resize 48x48^ -gravity center -extent 48x48 "$artwork_file" 2>/dev/null
            [ ! -s "$artwork_file" ] && artwork_file="$temp_artwork"
        fi
    elif [[ "$art" =~ ^file:// ]]; then
        original_file="${art#file://}"
        if [ -f "$original_file" ]; then
            artwork_file="/tmp/genmon_artwork_resized_$(date +%s).jpg"
            convert "$original_file" -resize 48x48^ -gravity center -extent 48x48 "$artwork_file" 2>/dev/null
            [ ! -s "$artwork_file" ] && artwork_file="$original_file"
        fi
    elif [ -f "$art" ]; then
        artwork_file="/tmp/genmon_artwork_resized_$(date +%s).jpg"
        convert "$art" -resize 48x48^ -gravity center -extent 48x48 "$artwork_file" 2>/dev/null
        [ ! -s "$artwork_file" ] && artwork_file="$art"
    fi
fi

# Fallback to small default icon if no artwork
[ -z "$artwork_file" ] && artwork_file="/usr/share/icons/gnome/48x48/status/media-playback-start.png"

# Dynamic positioning based on mouse cursor
popup_width=150   # Restored to reasonable width
popup_height=120  

# Get screen dimensions
screen_width=$(xdpyinfo | grep dimensions | awk '{print $2}' | cut -d'x' -f1)
screen_height=$(xdpyinfo | grep dimensions | awk '{print $2}' | cut -d'x' -f2)
[ -z "$screen_width" ] && screen_width=1920
[ -z "$screen_height" ] && screen_height=1080

# Get mouse cursor position
eval $(xdotool getmouselocation --shell)
mouse_x=$X
mouse_y=$Y

# Calculate popup position centered on mouse with 20px offset
if [ $mouse_y -lt $((screen_height / 2)) ]; then
    # Mouse in upper half - position below cursor
    pos_y=$((mouse_y + 20))
else
    # Mouse in lower half - position above cursor
    pos_y=$((mouse_y - popup_height - 20))
fi

# Center horizontally on mouse
pos_x=$((mouse_x - popup_width / 2))

# Keep popup within screen boundaries
[ $pos_x -lt 10 ] && pos_x=10
[ $pos_y -lt 10 ] && pos_y=10
[ $((pos_x + popup_width)) -gt $((screen_width - 10)) ] && pos_x=$((screen_width - popup_width - 10))
[ $((pos_y + popup_height)) -gt $((screen_height - 10)) ] && pos_y=$((screen_height - popup_height - 10))

# Debug output
echo "DEBUG: mouse at ($mouse_x,$mouse_y), popup at ($pos_x,$pos_y), size ${popup_width}x${popup_height}" >&2

# Format text with line breaks for compact layout
formatted_text="<span size='medium'><b>${title:-Unknown}</b></span>\n<span size='medium'><i>${artist:-Unknown Artist}</i></span>"

# CSS for transparency and styling
css_file="/tmp/genmon_popup.css"
cat > "$css_file" << 'EOF'
window {
    background-color: rgba(45, 45, 45, 0.95);
    border-radius: 12px;
    border: 1px solid rgba(255, 255, 255, 0.1);
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
}
label {
    color: white;
    font-size: 13px;
    margin: 5px;
}
button {
    background-color: rgba(70, 70, 70, 0.8);
    color: white;
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 8px;
    min-width: 20px;
    max-width: 30px;
    min-height: 20px;
    font-size: 10px;
    margin: 0;
    padding: 2px;
    transition: all 0.2s ease;
}
button:hover {
    background-color: rgba(90, 90, 90, 0.9);
    border: 1px solid rgba(255, 255, 255, 0.3);
    transform: scale(1.05);
}
EOF

# Function to refresh GenMon widget
refresh_genmon() {
    # Try multiple methods to refresh GenMon
    pkill -USR1 genmon 2>/dev/null || \
    xfce4-panel --plugin-event=genmon-1:refresh 2>/dev/null || \
    dbus-send --session --type=method_call --dest=org.xfce.Panel /org/xfce/Panel org.xfce.Panel.UpdatePlugin string:"genmon-1" 2>/dev/null || \
    true  # Don't fail if refresh doesn't work
}

# Main popup loop - keeps reopening after button presses
while true; do
    yad --title="" \
        --text="$formatted_text" \
        --image="$artwork_file" \
        --image-on-top \
        --button="⏮:1" \
        --button="⏯:2" \
        --button="⏭:3" \
        --borders=3 \
        --width=$popup_width \
        --height=$popup_height \
        --posx=$pos_x \
        --posy=$pos_y \
        --on-top \
        --skip-taskbar \
        --undecorated \
        --close-on-unfocus \
        --sticky \
        --no-focus \
        --window-icon="" \
        --css="$css_file"

    ret=$?

    case $ret in
        1) 
            playerctl -p "$player" previous
            sleep 0.5  # Brief delay for metadata update
            refresh_genmon
            
            # Update metadata for next popup
            title=$(playerctl -p "$player" metadata title 2>/dev/null)
            artist=$(playerctl -p "$player" metadata artist 2>/dev/null)
            formatted_text="<span size='medium'><b>${title:-Unknown}</b></span>\n<span size='medium'><i>${artist:-Unknown Artist}</i></span>"
            ;;
        2) 
            playerctl -p "$player" play-pause
            sleep 0.3  # Brief delay for status update
            refresh_genmon
            ;;
        3) 
            playerctl -p "$player" next
            sleep 0.5  # Brief delay for metadata update
            refresh_genmon
            
            # Update metadata for next popup
            title=$(playerctl -p "$player" metadata title 2>/dev/null)
            artist=$(playerctl -p "$player" metadata artist 2>/dev/null)
            formatted_text="<span size='medium'><b>${title:-Unknown}</b></span>\n<span size='medium'><i>${artist:-Unknown Artist}</i></span>"
            ;;
        252|*) 
            # Clean up and exit (focus lost/ESC/close)
            [[ "$temp_artwork" =~ ^/tmp/genmon_artwork_ ]] && rm -f "$temp_artwork"
            [[ "$artwork_file" =~ ^/tmp/genmon_artwork_ ]] && rm -f "$artwork_file"
            rm -f "$css_file"
            exit 0
            ;;
    esac
done
