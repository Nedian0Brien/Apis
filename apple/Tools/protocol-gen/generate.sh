#!/bin/sh
# Zod 정의 → JSON Schema → Swift. packages/protocol을 먼저 빌드해 둔다(npm run build --workspace=@getpaseo/protocol).
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../.." && pwd)
DIST="${PROTOCOL_DIST:-$ROOT/packages/protocol/dist/messages.js}"
OUT="$ROOT/apple/Packages/ApisKit/Sources/ApisProtocol/Generated.swift"
node "$HERE/export.mjs" "$DIST" > "$HERE/schema.json"
python3 "$HERE/gen.py" "$HERE/schema.json" > "$OUT"
echo "wrote $OUT"
