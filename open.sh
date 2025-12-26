#!/bin/bash
# Author: xjf_255
# Purpose: Keep Teams status active by simulating mouse movement

echo "Initializing Teams Status Keeper: $0"

# Check OS
if [ "$(uname)" != "Linux" ]; then
    echo "Error: This script only works on Linux"
    exit 1
fi

# Check xdotool installation
if ! command -v xdotool &> /dev/null; then
    echo "xdotool is not installed."
    echo "Install it with: sudo apt install xdotool"
    exit 1
fi

# Configuration
TEAMS_WINDOW_NAME="Teams"
INTERVAL=60  # seconds between movements
DURATION=3600  # total duration in seconds (1 hour)


echo "Searching for Teams window..."
TEAMS_WID=$(xdotool search --name "$TEAMS_WINDOW_NAME" | head -1)
echo $TEAMS_WID

if [ -z "$TEAMS_WID" ]; then
    echo "Error: Teams window not found!"
    echo "Make sure Ferdium with Teams is open."
    echo ""
    echo "Available windows:"
    xdotool search --onlyvisible --name "." getwindowname 2>/dev/null | grep -v "^$"
    exit 1
fi

echo "Found Teams window (ID: $TEAMS_WID)"
echo "Window name: $(xdotool getwindowname $TEAMS_WID)"
echo ""
echo "Starting automation..."
echo "Duration: $DURATION seconds ($((DURATION/60)) minutes)"
echo "Interval: $INTERVAL seconds"
echo "Press Ctrl+C to stop"
echo ""

# Save current mouse position
eval $(xdotool getmouselocation --shell)
ORIGINAL_X=$X
ORIGINAL_Y=$Y

# Main loop
START_TIME=$(date +%s)
ITERATION=0

while true; do
    CURRENT_TIME=$(date +%s)
    ELAPSED=$((CURRENT_TIME - START_TIME))
    
    if [ $ELAPSED -ge $DURATION ]; then
        echo "Duration reached. Stopping."
        break
    fi
    
    ITERATION=$((ITERATION + 1))
    REMAINING=$((DURATION - ELAPSED))
    
    echo "[$(date '+%H:%M:%S')] Iteration $ITERATION - Remaining: $((REMAINING/60))m ${REMAINING}s"
    
    # Activate Teams window
    xdotool windowactivate --sync $TEAMS_WID
    sleep 0.5
    
    # Get window geometry to move mouse inside it
    eval $(xdotool getwindowgeometry --shell $TEAMS_WID)
    
    # Move mouse to center of Teams window
    CENTER_X=$((X + WIDTH / 2))
    CENTER_Y=$((Y + HEIGHT / 2))
    
    xdotool mousemove --window $TEAMS_WID $((WIDTH / 2)) $((HEIGHT / 2))
    sleep 0.2
    
    # Small mouse movement to simulate activity
    xdotool mousemove_relative -- 5 5
    sleep 0.2
    xdotool mousemove_relative -- -5 -5
    
    # Optional: simulate a key press (less intrusive than clicking)
    # xdotool key --window $TEAMS_WID shift
    
    sleep $INTERVAL
done

# Restore mouse position
echo "Restoring mouse position..."
xdotool mousemove $ORIGINAL_X $ORIGINAL_Y

echo "Automation completed."