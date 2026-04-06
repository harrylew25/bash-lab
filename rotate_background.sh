#!/bin/bash

# Usage: ./rotate_background.sh /path/to/images [INTERVAL_IN_SECONDS]
# 600 seconds = 10 minutes

PID=$(pgrep -u $USER gnome-session | head -n 1)
export DBUS_SESSION_BUS_ADDRESS=$(grep -z DBUS_SESSION_BUS_ADDRESS /proc/$PID/environ | cut -d= -f2- | tr -d '\0')


DIR=$1
INTERVAL=${2:-600} # default to 600 seconds if not provided
EXTENSIONS=("jpg" "jpeg" "png" "webp")

# check if directory exists
if [[ ! -d "$DIR" ]]; then
  echo "Directory $DIR does not exist."
  exit 1
fi

# Build the find arguments from the array
# This creates: - name *.jpg -o - name *.jpg...
FIND_ARGS=()
for ext in "${EXTENSIONS[@]}"; do
    [[ ${#FIND_ARGS[@]} -gt 0 ]] && FIND_ARGS+=(-o)
    FIND_ARGS+=(-name "*.$ext")
done

# Initial setttings once (Unzoomed/scaled with background color)
gsettings set org.gnome.desktop.background picture-options "scaled"
gsettings set org.gnome.desktop.background primary-color '#F3B7CD'

while true; do 
    # Pick a random image
    # -print0 and shuf -z to handle filenames with spaces
    PIC=$(find "$DIR" -type f \( "${FIND_ARGS[@]}" \) -print0 | shuf -z -n 1 | tr -d '\0')

    if [[ -n "$PIC" ]]; then
        # Apply to GNOME
        gsettings set org.gnome.desktop.background picture-uri "file://$PIC"
        gsettings set org.gnome.desktop.background picture-uri-dark "file://$PIC"
    fi    

    sleep "$INTERVAL"
done