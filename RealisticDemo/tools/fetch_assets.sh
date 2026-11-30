#!/usr/bin/env bash
# Downloads free CC0 PBR textures (Poly Haven) into assets/textures.
# Runs automatically on GitHub; failures are fine, the game has built-in fallbacks.
mkdir -p assets/textures
BASE="https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k"
get() {
  wget -q -O "$2" "$1" || curl -sfL -o "$2" "$1" || true
  if [ ! -s "$2" ]; then rm -f "$2"; echo "skip $2"; else echo "ok   $2"; fi
}
tex() {
  get "$BASE/$1/$1_diff_1k.jpg"   "assets/textures/$2_diff.jpg"
  get "$BASE/$1/$1_nor_gl_1k.jpg" "assets/textures/$2_nor.jpg"
  get "$BASE/$1/$1_rough_1k.jpg"  "assets/textures/$2_rough.jpg"
}
tex forrest_ground_01 ground
tex asphalt_02 road
