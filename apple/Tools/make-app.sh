#!/bin/zsh
# 배포용 Apis.app을 만든다: Release 빌드 → Node와 데몬 싣기 → 안쪽부터 서명 → (선택) 설치.
#
#   apple/Tools/make-app.sh [--install] [--dmg] [--notarize <keychain-profile>]
#
#   --dmg       build/release/Apis-<버전>.dmg를 만든다(앱과 /Applications 바로가기). --notarize와 함께면 DMG도 공증한다
#
# 환경 변수
#   APIS_SOURCE       node_modules와 빌드된 packages/*가 있는 레포 체크아웃(기본: 이 레포의 주 체크아웃)
#   APIS_NODE_SOURCE  실을 Node 실행 파일. 시스템 라이브러리 말고는 기대지 않는 공식 빌드여야 한다
#   APIS_SIGN_ID      서명 인증서(기본: Developer ID Application). 없으면 ad-hoc으로 서명한다
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
APPLE=$(cd "$HERE/.." && pwd)
SRC=${APIS_SOURCE:-$(git -C "$APPLE" worktree list | head -1 | awk '{print $1}')}
# 다른 라이브러리에 기대지 않는 Node: 지금 있는 Codex 런타임 세대 중 가장 최근 것(세대 폴더 이름은 업데이트마다 바뀐다).
# Homebrew의 node는 libuv 등 Homebrew 라이브러리에 기대므로 앱에 넣을 수 없다.
NODE=${APIS_NODE_SOURCE:-$(ls -td "$HOME/Library/Application Support/Codex/artifact-sessions/runtime-generations"/*/runtime/bin/node(N) 2>/dev/null | head -1)}
SIGN_ID=${APIS_SIGN_ID:-"Developer ID Application"}
INSTALL=0
NOTARY=""
DMG=0
while [[ $# -gt 0 ]]; do
  case $1 in
    --install) INSTALL=1 ;;
    --dmg) DMG=1 ;;
    --notarize) NOTARY=$2; shift ;;
  esac
  shift
done

[[ -x "$NODE" ]] || { echo "Node 실행 파일이 없다: ${NODE:-(Codex 런타임 없음)}. APIS_NODE_SOURCE로 다른 라이브러리에 기대지 않는 node를 지정한다"; exit 1; }
otool -L "$NODE" | tail -n +2 | grep -vqE "^\s+/(usr/lib|System)/" && { echo "Node가 시스템 밖의 라이브러리에 기댄다(Homebrew 빌드 등): $NODE"; exit 1; }
[[ -f "$SRC/packages/server/dist/scripts/supervisor-entrypoint.js" ]] || { echo "데몬이 빌드되어 있지 않다: $SRC (npm run build:server)"; exit 1; }

cd "$APPLE"
xcodegen generate >/dev/null
OUT="$APPLE/build/release"
xcodebuild -project Apis.xcodeproj -scheme Apis -configuration Release -destination 'platform=macOS' \
  -derivedDataPath "$OUT" -skipPackagePluginValidation CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=NO build | grep -E "error:|BUILD" || true
APP="$OUT/Build/Products/Release/Apis.app"
[[ -d "$APP" ]] || { echo "빌드 실패"; exit 1; }

echo "Node와 데몬 싣기"
RES="$APP/Contents/Resources"
rm -rf "$RES/runtime" "$RES/daemon"
mkdir -p "$RES/runtime"
cp "$NODE" "$RES/runtime/node"
chmod 755 "$RES/runtime/node"
# 디버그 기호를 걷는다(126MB → 97MB). 실행에는 쓰이지 않는다. 서명은 아래에서 다시 한다
strip -x "$RES/runtime/node" 2>/dev/null
node "$HERE/bundle-daemon.mjs" "$SRC" "$RES/daemon"
mkdir -p "$RES/licenses"
cp "$APPLE/../LICENSE" "$RES/licenses/Paseo-LICENSE.txt"
[[ -f "$APPLE/../NOTICE" ]] && cp "$APPLE/../NOTICE" "$RES/licenses/NOTICE.txt"
for f in /opt/homebrew/Cellar/node/*/LICENSE(N); do cp "$f" "$RES/licenses/Node-LICENSE.txt"; break; done

echo "서명"
ENT="$APPLE/ApisMac/Apis.entitlements"
if ! security find-identity -v -p codesigning | grep -q "$SIGN_ID"; then
  echo "인증서($SIGN_ID)가 없어 ad-hoc으로 서명한다"
  SIGN_ID="-"
fi
# 공증은 보안 타임스탬프를 요구한다. 로컬 설치만 할 때는 타임스탬프 서버를 기다리지 않는다
TS=--timestamp=none; [[ -n "$NOTARY" && "$SIGN_ID" != "-" ]] && TS=--timestamp
sign() { timeout 120 codesign --force --options runtime $TS --sign "$SIGN_ID" "$@" >/dev/null 2>&1 || { echo "서명 실패: $*"; return 1; } }
# 안쪽의 실행 파일과 네이티브 모듈부터
find "$RES/daemon" -type f \( -name "*.node" -o -name "*.dylib" -o -perm -u+x \) | while read -r f; do
  if file "$f" | grep -q "Mach-O"; then sign "$f"; fi
done
sign --entitlements "$ENT" "$RES/runtime/node"
sign --entitlements "$ENT" "$APP"
codesign --verify --deep --strict "$APP" && echo "서명 확인: $(codesign -dvv "$APP" 2>&1 | grep Authority | head -1)"

if [[ -n "$NOTARY" ]]; then
  echo "공증"
  ZIP="$OUT/Apis.zip"
  ditto -c -k --keepParent "$APP" "$ZIP"
  xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY" --wait
  xcrun stapler staple "$APP"
fi

du -sh "$APP"
if [[ $DMG == 1 ]]; then
  VER=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP/Contents/Info.plist" 2>/dev/null || echo 0)
  IMG="$OUT/Apis-$VER.dmg"
  STAGE="$OUT/dmg"
  rm -rf "$STAGE" "$IMG"
  mkdir -p "$STAGE"
  ditto "$APP" "$STAGE/Apis.app"
  ln -s /Applications "$STAGE/Applications"
  hdiutil create -quiet -volname "Apis" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$IMG"
  rm -rf "$STAGE"
  [[ "$SIGN_ID" != "-" ]] && codesign --force --timestamp --sign "$SIGN_ID" "$IMG" >/dev/null 2>&1
  if [[ -n "$NOTARY" ]]; then
    xcrun notarytool submit "$IMG" --keychain-profile "$NOTARY" --wait
    xcrun stapler staple "$IMG"
  fi
  echo "DMG: $IMG ($(du -h "$IMG" | cut -f1))"
fi
if [[ $INSTALL == 1 ]]; then
  DEST="$HOME/Applications/Apis.app"
  mkdir -p "$HOME/Applications"
  pkill -x Apis 2>/dev/null || true
  # 앞 설치본이 띄운 데몬은 지울 파일을 쓰고 있다. 내리고 새 앱이 다시 띄우게 한다(하던 에이전트는 멈춘다)
  PORT=$(defaults read kr.ai.projects.apis daemonPort 2>/dev/null || echo 6780)
  for pid in $(lsof -tnP -iTCP:$PORT -sTCP:LISTEN 2>/dev/null); do kill $pid 2>/dev/null || true; done
  pkill -f "$DEST/Contents/Resources/runtime/node" 2>/dev/null || true
  rm -rf "$DEST"
  ditto "$APP" "$DEST"
  echo "설치: $DEST"
fi
