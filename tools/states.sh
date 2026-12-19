#!/usr/bin/env bash
# Screenshots of set states under xvfb. Usage: tools/states.sh <outdir> <state>...
set -euo pipefail
outdir=$(realpath -m "$1"); shift
mkdir -p "$outdir"
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
cp tools/states.gd _states.gd
printf '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://_states.gd" id="1"]\n\n[node name="States" type="Node"]\nscript = ExtResource("1")\n' > _states.tscn
for s in "$@"; do
  timeout 120 xvfb-run -a -s "-screen 0 1080x1920x24" "$GODOT" --path . --rendering-driver opengl3 --resolution ${RES:-540x960} res://_states.tscn -- "$outdir/$s.png" "$s" 2>&1 | grep -E "ERROR|WARN" | grep -v -E "V-Sync|audio drivers|status < 0" || true
done
rm -f _states.gd _states.tscn
