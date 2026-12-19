#!/usr/bin/env bash
# Draw calls and triangles for three table states. Usage: tools/perf.sh
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
cp tools/perf.gd _perf.gd
printf '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://_perf.gd" id="1"]\n\n[node name="Perf" type="Node"]\nscript = ExtResource("1")\n' > _perf.tscn
timeout 180 xvfb-run -a -s "-screen 0 1080x1920x24" "$GODOT" --path . --rendering-driver opengl3 --resolution 1080x1920 res://_perf.tscn 2>&1 | grep -E "draws|ERROR" || true
rm -f _perf.gd _perf.tscn
