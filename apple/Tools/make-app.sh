#!/bin/zsh
# 배포용 Apis.app을 만든다: Release 빌드 → Node와 데몬 싣기 → 안쪽부터 서명 → (선택) 설치.
#
#   apple/Tools/make-app.sh [--install] [--dmg] [--notarize <keychain-profile>] [--feed <폴더>] [--release]
#
#   --dmg       build/release/Apis-<버전>.dmg를 만든다(앱과 /Applications 바로가기). --notarize와 함께면 DMG도 공증한다
#   --feed      앱 업데이트 묶음(Apis-<버전>-<빌드>.zip)과 latest.json을 그 폴더에 쓴다. latest.json의 주소는 file://(확인용)
#   --release   GitHub 릴리스(v<버전>-<빌드>)를 만들어 zip·latest.json(·DMG)을 올린다. 앱의 업데이트(Updater.swift)가 이것을 읽는다
#
# 버전은 project.yml의 MARKETING_VERSION, 빌드 번호는 이 브랜치의 커밋 수다. 업데이트는 빌드 번호로 견준다.
#
# 환경 변수
#   APIS_SOURCE       node_modules와 빌드된 packages/*가 있는 레포 체크아웃(기본: 이 레포의 주 체크아웃)
#   APIS_NODE_SOURCE  실을 Node 실행 파일. 시스템 라이브러리 말고는 기대지 않는 공식 빌드여야 한다
#   APIS_SIGN_ID      서명 인증서(기본: Developer ID Application). 없으면 ad-hoc으로 서명한다
#   APIS_BUILD        빌드 번호(기본: git rev-list --count HEAD)
#   APIS_RELEASE_REPO 릴리스를 올릴 레포(기본: Nedian0Brien/Apis, Updater.repo와 같아야 한다)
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
FEED=""
RELEASE=0
REPO=${APIS_RELEASE_REPO:-Nedian0Brien/Apis}
while [[ $# -gt 0 ]]; do
  case $1 in
    --install) INSTALL=1 ;;
    --dmg) DMG=1 ;;
    --feed) FEED=$2; shift ;;
    --release) RELEASE=1 ;;
    --notarize) NOTARY=$2; shift ;;
  esac
  shift
done

[[ -x "$NODE" ]] || { echo "Node 실행 파일이 없다: ${NODE:-(Codex 런타임 없음)}. APIS_NODE_SOURCE로 다른 라이브러리에 기대지 않는 node를 지정한다"; exit 1; }
otool -L "$NODE" | tail -n +2 | grep -vqE "^\s+/(usr/lib|System)/" && { echo "Node가 시스템 밖의 라이브러리에 기댄다(Homebrew 빌드 등): $NODE"; exit 1; }
[[ -f "$SRC/packages/server/dist/scripts/supervisor-entrypoint.js" ]] || { echo "데몬이 빌드되어 있지 않다: $SRC (npm run build:server)"; exit 1; }

cd "$APPLE"
BUILD=${APIS_BUILD:-$(git -C "$APPLE" rev-list --count HEAD)}
xcodegen generate >/dev/null
OUT="$APPLE/build/release"
xcodebuild -project Apis.xcodeproj -scheme Apis -configuration Release -destination 'platform=macOS' \
  -derivedDataPath "$OUT" -skipPackagePluginValidation CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=NO \
  CURRENT_PROJECT_VERSION="$BUILD" build | grep -E "error:|BUILD" || true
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
VER=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP/Contents/Info.plist")
if [[ -n "$FEED" || $RELEASE == 1 ]]; then
  [[ "$SIGN_ID" == "-" ]] && { echo "ad-hoc 서명 앱은 업데이트로 내보낼 수 없다(앱이 서명 팀을 확인한다)"; exit 1; }
  [[ -z "$NOTARY" ]] && echo "주의: 공증하지 않은 앱이다. 업데이트로는 설치되지만, 브라우저로 받은 DMG는 Gatekeeper가 막는다"
  TAG="v$VER-$BUILD"
  PKG="Apis-$VER-$BUILD.zip"
  STAGE="$OUT/update"
  rm -rf "$STAGE"; mkdir -p "$STAGE"
  ditto -c -k --keepParent "$APP" "$STAGE/$PKG"
  SUM=$(shasum -a 256 "$STAGE/$PKG" | cut -d' ' -f1)
  NOTES=$(git -C "$APPLE" log -1 --format=%s)
  latest() {
    node -e 'process.stdout.write(JSON.stringify({version: process.argv[1], build: Number(process.argv[2]), url: process.argv[3], sha256: process.argv[4], notes: process.argv[5]}, null, 2) + "\n")' \
      "$VER" "$BUILD" "$1" "$SUM" "$NOTES"
  }
  if [[ -n "$FEED" ]]; then
    mkdir -p "$FEED"; FEED=$(cd "$FEED" && pwd)
    cp "$STAGE/$PKG" "$FEED/$PKG"
    latest "file://$FEED/$PKG" > "$FEED/latest.json"
    echo "피드: $FEED/latest.json (빌드 $BUILD)"
  fi
  if [[ $RELEASE == 1 ]]; then
    latest "https://github.com/$REPO/releases/download/$TAG/$PKG" > "$STAGE/latest.json"
    ASSETS=("$STAGE/$PKG" "$STAGE/latest.json")
    [[ -n "${IMG:-}" && -f "$IMG" ]] && ASSETS+=("$IMG")
    gh release create "$TAG" "${ASSETS[@]}" --repo "$REPO" --title "Apis $VER ($BUILD)" --notes "$NOTES"
    echo "릴리스: https://github.com/$REPO/releases/tag/$TAG"
  fi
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
  # Dock은 번들 ID로 LaunchServices가 가리키는 앱에서 아이콘을 읽는다. 워크트리 빌드가 등록된 채 지워지면
  # 빈 기본 아이콘이 뜨므로, 설치본 밖의 Apis 등록을 걷고 설치본을 다시 등록한다(intent_panes-drag)
  LSR=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
  "$LSR" -dump 2>/dev/null | sed -nE 's/^path: +(.*\/Apis[^/]*\.app) \(0x[0-9a-f]+\)$/\1/p' | sort -u | while read -r p; do
    [[ "$p" != "$DEST" ]] && "$LSR" -u "$p" 2>/dev/null || true
  done
  "$LSR" -f "$DEST"
  echo "설치: $DEST"
fi
