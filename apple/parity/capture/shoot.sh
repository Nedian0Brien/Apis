#!/bin/zsh
# shoot.sh <원본> <폴더> [이름 거르기]
cd "$(dirname "$0")"
python3 gen.py "$1" "$2" | while read name w h; do
  if [[ -n "$3" && "$name" != ${~3} ]]; then continue; fi
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --window-size=$w,$h --virtual-time-budget=4000 --screenshot="$2/$name.png" "file://$PWD/$2/$name.html" >/dev/null 2>&1
  t=$("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --window-size=$w,$h --virtual-time-budget=4000 --dump-dom "file://$PWD/$2/$name.html" 2>/dev/null | grep -o "<title>[^<]*</title>" | head -1)
  echo "$name $t"
done
