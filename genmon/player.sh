#!/bin/bash

# Get the currently playing player
player=$(playerctl -a -f '{{playerName}} {{status}}' status 2>/dev/null | grep Playing | head -n1 | cut -d ' ' -f1)

# If no player is playing, check for paused players
if [ -z "$player" ]; then
    player=$(playerctl -a -f '{{playerName}} {{status}}' status 2>/dev/null | grep Paused | head -n1 | cut -d ' ' -f1)
fi

# If still no player, exit
[ -z "$player" ] && echo "<txt>♪ No music</txt>" && exit

# Get player status and metadata
status=$(playerctl -p "$player" status 2>/dev/null)
title=$(playerctl -p "$player" metadata title 2>/dev/null)
artist=$(playerctl -p "$player" metadata artist 2>/dev/null)

# Choose status icon
case "$status" in
    "Playing") icon="▶" ;;
    "Paused") icon="⏸" ;;
    *) icon="♪" ;;
esac

# Format text with better truncation
if [ -n "$artist" ] && [ -n "$title" ]; then
    text="$artist - $title"
else
    text="${title:-Unknown Track}"
fi

# Smart truncation - prefer keeping artist name
if [ ${#text} -gt 35 ]; then
    if [ -n "$artist" ] && [ ${#artist} -lt 20 ]; then
        # Keep full artist, truncate title
        max_title=$((32 - ${#artist}))
        truncated_title="${title:0:$max_title}…"
        text="$artist - $truncated_title"
    else
        # Truncate the whole thing
        text="${text:0:32}…"
    fi
fi

# Format final output with status icon and proper XML escaping
display_text="$icon $text"

# Escape XML special characters
display_text="${display_text//&/&amp;}"
display_text="${display_text//</&lt;}"
display_text="${display_text//>/&gt;}"

# Output for GenMon with tooltip
echo "<txt>$display_text</txt>"
echo "<tool>$player: $status</tool>"
echo "<txtclick>/home/mo/.config/genmon/popup.sh</txtclick>"
