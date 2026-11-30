#!/bin/zsh
# 대화 줄 대조: 시안(design works/2026-11-apis-logo)과 앱의 줄 자리를 폭·확대 단계·예시마다 견준다.
# 실행: apple/parity/sweep.sh <참조를 둘 폴더>  (Chrome과 design 레포가 있어야 한다)
HERE=$(cd "$(dirname "$0")" && pwd)
cd "$HERE/capture"
APP="$HERE/../build/Build/Products/Debug/Apis.app/Contents/MacOS/Apis"
S=$1
for w in 420 480 560 580 738; do for f in scenario tools live; do for l in 1 2 3; do n=$f$l-$w
  [[ -f $S/r-$n.json ]] || { python3 chatref.py ~/design/works/2026-11-apis-logo $S/r-$n.html $f $l $w light; WS=$((w+160)),2400 node cdp2.mjs file://$S/r-$n.html 600 "$(python3 chatref.py --dump)" > $S/r-$n.json; }
  $APP -chatdump $S/s-$n.json -chatfixture $f -chatlevel $l -chatwidth $w -theme light
  echo "$n $(python3 chatcmp.py $S/r-$n.json $S/s-$n.json 0.5 | tail -1)"
done; done; done
