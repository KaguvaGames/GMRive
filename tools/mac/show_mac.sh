#!/bin/bash
# Makes the film of the cockpit on the Mac (show_mac.sh [work folder] [1 | quick | dragon | dragonquick]), after rv_mac_run.sh has built the demo: pictures
# (show/0000.png ...) in the runner's save folder.
D="${1:-/tmp/gmrive_mac_run}/bin/game.ios"; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/show"; rm -rf "$S"; L=/tmp/gmrive_show.log; rm -f $L
open -n -a "$RT/mac/YoYo Runner.app" --env GMRIVE_FILM="${2:-1}" --stdout $L --stderr $L --args -game "$D"
for i in $(seq 60); do pgrep -f "game $D" >/dev/null && break; sleep 1; done; sleep 2
for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; grep -q "###game_end\|RESULT=FAIL\|not set before\|ERROR in" $L && break; sleep 1; done
sleep 1; pkill -f "game $D"; grep -a "rror\|RESULT" -A6 $L | grep -v "^Extensions\|surface formats" | head -24; ls "$S" | wc -l; echo "film done"
