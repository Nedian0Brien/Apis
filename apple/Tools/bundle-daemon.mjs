// 데몬(packages/server)과 실행에 필요한 패키지만 골라 앱 번들에 실을 폴더로 복사한다.
// 레포의 폴더 모양(node_modules, packages/*)을 그대로 따라 복사해 Node의 모듈 찾기가 레포에서와 같게 된다.
// 실행: node apple/Tools/bundle-daemon.mjs <레포 루트> <출력 폴더>
import fs from "node:fs";
import path from "node:path";

const root = path.resolve(process.argv[2]);
const out = path.resolve(process.argv[3]);
// 받아쓰기(음성)는 끄고 싣는다. 72MB의 음성 런타임은 빼고, 데몬은 쓸 때만 불러온다.
// Claude Code는 사용자가 설치한 claude를 찾아 쓰므로(resolveInstalledClaude) SDK가 함께 받는 플랫폼 바이너리(350MB)도 뺀다.
const SKIP = new Set(["sherpa-onnx-node", "sherpa-onnx-darwin-arm64", "sherpa-onnx-darwin-x64"]);
const SKIP_PATTERN = /^@anthropic-ai\/claude-agent-sdk-(darwin|linux|win32)/;

// 싣지 않는 파일: 타입 선언, 테스트, 소스맵. 이 Mac(arm64) 말고 다른 플랫폼의 미리 빌드한 바이너리와 그 소스.
const TYPES = /\.d\.(ts|mts|cts)$/;
const TESTS = /\.(test|spec|e2e\.test)\.(js|mjs|cjs)$/;
const PREBUILD = /[\\/]prebuilds[\\/](?!darwin-arm64)[^\\/]+$/;
const NATIVE_SOURCE = /[\\/]node-pty[\\/](third_party|src)$/;
const shipped = (p) => !p.endsWith(".map") && !TYPES.test(p) && !TESTS.test(p) && !PREBUILD.test(p) && !NATIVE_SOURCE.test(p);

const seen = new Set();
const copiedDirs = new Set();

function readPkg(dir) {
  try {
    return JSON.parse(fs.readFileSync(path.join(dir, "package.json"), "utf8"));
  } catch {
    return null;
  }
}

/** Node처럼 dir에서 위로 올라가며 node_modules/name을 찾는다. 심볼릭 링크는 실제 자리로 푼다. */
function resolvePkg(name, fromDir) {
  let dir = fromDir;
  while (true) {
    const candidate = path.join(dir, "node_modules", name);
    if (fs.existsSync(path.join(candidate, "package.json"))) return { link: candidate, real: fs.realpathSync(candidate) };
    const parent = path.dirname(dir);
    if (parent === dir || !dir.startsWith(root)) return null;
    dir = parent;
  }
}

function rel(p) {
  return path.relative(root, p);
}

function copyTree(src, dst, filter) {
  const st = fs.lstatSync(src);
  if (st.isSymbolicLink()) {
    const target = fs.readlinkSync(src);
    fs.mkdirSync(path.dirname(dst), { recursive: true });
    if (!fs.existsSync(dst)) fs.symlinkSync(target, dst);
    return;
  }
  if (st.isDirectory()) {
    fs.mkdirSync(dst, { recursive: true });
    for (const e of fs.readdirSync(src)) {
      const s = path.join(src, e);
      if (filter && !filter(s)) continue;
      copyTree(s, path.join(dst, e), filter);
    }
    return;
  }
  fs.mkdirSync(path.dirname(dst), { recursive: true });
  fs.copyFileSync(src, dst);
}

const isWorkspace = (real) => rel(real).startsWith("packages" + path.sep) && !rel(real).includes("node_modules");

function copyPackage(real) {
  if (copiedDirs.has(real)) return;
  copiedDirs.add(real);
  const dst = path.join(out, rel(real));
  if (isWorkspace(real)) {
    // 작업공간 패키지: 빌드 결과와 package.json만
    const pkg = readPkg(real);
    fs.mkdirSync(dst, { recursive: true });
    fs.copyFileSync(path.join(real, "package.json"), path.join(dst, "package.json"));
    for (const f of ["dist", "bin", "assets", ...(pkg.files || [])]) {
      const s = path.join(real, f.replace(/\/\*\*.*$/, ""));
      if (fs.existsSync(s) && !fs.existsSync(path.join(dst, f))) copyTree(s, path.join(dst, path.basename(s)), shipped);
    }
  } else {
    // 받은 패키지: 안의 node_modules는 필요한 것만 따로 따라간다
    // 라이선스 고지(LICENSE.md 등)는 남기고, 그 밖의 문서·타입 선언·소스맵은 뺀다
    const keep = (p) => /^(licen[cs]e|notice|copying)/i.test(path.basename(p));
    copyTree(real, dst, (p) => path.basename(p) !== "node_modules" && (keep(p) || (shipped(p) && !p.endsWith(".md"))));
  }
}

function linkFor(link, real) {
  // node_modules/x가 다른 자리를 가리키는 링크(작업공간)면 그 링크도 같은 모양으로 만든다
  if (link === real) return;
  const dst = path.join(out, rel(link));
  if (fs.existsSync(dst)) return;
  fs.mkdirSync(path.dirname(dst), { recursive: true });
  fs.symlinkSync(path.relative(path.dirname(dst), path.join(out, rel(real))), dst);
}

function visit(dir) {
  if (seen.has(dir)) return;
  seen.add(dir);
  const pkg = readPkg(dir);
  if (!pkg) return;
  copyPackage(dir);
  const deps = { ...(pkg.dependencies || {}), ...(pkg.optionalDependencies || {}) };
  for (const name of Object.keys(deps)) {
    if (SKIP.has(name) || SKIP_PATTERN.test(name)) continue;
    const r = resolvePkg(name, dir);
    if (!r) continue;
    linkFor(r.link, r.real);
    visit(r.real);
  }
}

fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });
fs.copyFileSync(path.join(root, "package.json"), path.join(out, "package.json"));
visit(path.join(root, "packages", "server"));
// 명령줄 도구(apis → paseo CLI)도 같은 모양으로 싣는다
visit(path.join(root, "packages", "cli"));
console.log(`packages: ${copiedDirs.size}`);
