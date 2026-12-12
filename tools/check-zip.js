// Checks a release zip before it's uploaded (dev-routine's verifyPackage stage, and the Release workflow):
//   node tools/check-zip.js dist/StandingOrders-1.2.0.zip [--version 1.2.0]
// One top-level StandingOrders/ folder, the .toc's version filled in (not @project-version@), every file the .toc
// lists and every file in the repo's addon folder, LICENSE.txt, and no dev files (DemoShots.lua included). Exits 0 when the zip is good. Same checks as Waterboy's.
const { execFileSync } = require("child_process");
const fs = require("fs"), os = require("os"), path = require("path");

const ADDON = require("./addon.json").folder;
const args = process.argv.slice(2);
const zip = args.find((a) => !a.startsWith("--") && args[args.indexOf(a) - 1] !== "--version");
const want = args.includes("--version") ? args[args.indexOf("--version") + 1] : null;
if (!zip || !fs.existsSync(zip)) { console.log("usage: node tools/check-zip.js <zip> [--version x.y.z]"); process.exit(2); }

const dir = fs.mkdtempSync(path.join(os.tmpdir(), "so-zip-"));
const problems = [];
let version, all = [];
try {
  // Windows' own tar.exe (bsdtar) reads zip files; GNU tar (Git Bash, Linux CI) doesn't, so elsewhere use unzip.
  if (process.platform === "win32") {
    execFileSync(path.join(process.env.SystemRoot || "C:\\Windows", "System32", "tar.exe"), ["-xf", path.resolve(zip), "-C", dir]);
  } else execFileSync("unzip", ["-q", path.resolve(zip), "-d", dir]);
  const top = fs.readdirSync(dir);
  if (top.length !== 1 || top[0] !== ADDON) problems.push(`top level is [${top.join(", ")}], not just ${ADDON}/`);
  const addon = path.join(dir, ADDON);
  const tocPath = path.join(addon, ADDON + ".toc");
  if (!fs.existsSync(tocPath)) throw new Error(`no ${ADDON}/${ADDON}.toc`);
  const toc = fs.readFileSync(tocPath, "utf8");
  version = (toc.match(/^## Version:\s*(.+)$/m) || [])[1]?.trim();
  if (!version || version.includes("@project-version@")) problems.push("the .toc's version wasn't filled in: " + version);
  else if (want && version.replace(/^v/, "") !== want) problems.push(`.toc version ${version}, expected ${want}`);
  const listed = toc.split(/\r?\n/).filter((l) => l.trim() && !l.startsWith("#")).map((l) => l.trim());
  // Every file the .toc lists, plus every file in the repo's addon folder (Bindings.xml, LICENSE.txt, Icon.tga...).
  const srcDir = path.join(__dirname, "..", ADDON);
  const DEV_ONLY = ["DemoShots.lua"]; // the dev-only screenshot mode (the .toc's #@do-not-package@ block)
  const inRepo = fs.existsSync(srcDir) ? fs.readdirSync(srcDir).filter((f) => fs.statSync(path.join(srcDir, f)).isFile() && !DEV_ONLY.includes(f)) : [];
  for (const f of new Set([...listed, ...inRepo, "LICENSE.txt"])) {
    if (!fs.existsSync(path.join(addon, f))) problems.push("missing " + f);
  }
  const walk = (d, rel) => fs.readdirSync(d, { withFileTypes: true }).forEach((e) =>
    e.isDirectory() ? walk(path.join(d, e.name), rel + e.name + "/") : all.push(rel + e.name));
  walk(addon, "");
  const dev = all.filter((f) => /^(tools|docs|dist|Tests|\.devroutine)\//.test(f) || /\.(ps1|md|js|json)$/i.test(f) || /^\./.test(f));
  if (dev.length) problems.push("dev files: " + dev.join(", "));
  if (all.some((f) => DEV_ONLY.includes(f)) || /do-not-package|DemoShots/.test(toc)) problems.push("the dev-only screenshot mode (DemoShots.lua) ships");
  console.log(`${zip}: ${all.length} files, version ${version}`);
} catch (e) {
  problems.push(e.message);
} finally {
  fs.rmSync(dir, { recursive: true, force: true });
}
for (const p of problems) console.log("FAIL  " + p);
console.log(problems.length ? "RED: the zip isn't ready" : "GREEN: the zip is ready to upload");
process.exit(problems.length ? 1 : 0);
