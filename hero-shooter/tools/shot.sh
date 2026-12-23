#!/bin/bash
# shot.sh OUT JOBS
cd /home/user/temple-keeper/hero-shooter; rm -rf $1
AGON_SHOT="$2" AGON_OUT=$1 timeout ${T:-110} xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --resolution 1600x900 2>&1 | head -c 2000000 | awk '!s[$0]++' | grep -vE "^Godot|^OpenGL|^$|xkbcomp|Plugin" | head -40 | cut -c1-220; ls $1
