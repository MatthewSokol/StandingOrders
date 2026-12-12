// Standing Orders' offline checks.
//   node tools/run.js           everything; ends with GREEN or RED
//   node tools/run.js check     block/bracket balance of every Lua file (tools/check.js)
//   node tools/run.js smoke     loads the addon in a Lua VM with stubbed WoW API and drives it (tools/smoke.lua)
// Setup once: (cd tools && npm install)
const fs = require("fs"), path = require("path"), { execFileSync } = require("child_process");
const ROOT = path.join(__dirname, ".."), ADDON = path.join(ROOT, "StandingOrders");
const what = process.argv[2] || "all";

function check() {
  let ok = true;
  const files = [...fs.readdirSync(ADDON).filter((f) => f.endsWith(".lua")).map((f) => path.join(ADDON, f)),
    path.join(__dirname, "smoke.lua")];
  for (const f of files) {
    try { execFileSync("node", [path.join(__dirname, "check.js"), f], { stdio: "pipe" }); }
    catch (e) { ok = false; console.log("FAIL  " + path.relative(ROOT, f) + "\n" + e.stdout); }
  }
  // Every .lua file must be in the TOC, or the game never loads it.
  const toc = tocFiles();
  for (const f of fs.readdirSync(ADDON).filter((f) => f.endsWith(".lua"))) {
    if (!toc.includes(f)) { ok = false; console.log("FAIL  " + f + " isn't listed in the .toc"); }
  }
  console.log(ok ? "check: Lua files balance, all listed in the .toc" : "check: FAILED");
  return ok;
}

function tocFiles() {
  return fs.readFileSync(path.join(ADDON, "StandingOrders.toc"), "utf8").split(/\r?\n/)
    .map((l) => l.trim()).filter((l) => l && !l.startsWith("#"));
}

function smoke() {
  let fengari;
  try { fengari = require("fengari"); } catch (e) { console.log("fengari missing: run (cd tools && npm install)"); return false; }
  const { lua, lauxlib, lualib, to_luastring } = fengari;
  const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
  const set = (name, value) => { lua.lua_pushstring(L, to_luastring(value)); lua.lua_setglobal(L, to_luastring(name)); };
  lua.lua_newtable(L); lua.lua_setglobal(L, to_luastring("FILES"));
  tocFiles().forEach((f, i) => {
    set("__N", f); set("__S", fs.readFileSync(path.join(ADDON, f), "utf8"));
    lauxlib.luaL_dostring(L, to_luastring(`FILES[${i + 1}] = { __N, __S }`));
  });
  const src = fs.readFileSync(path.join(__dirname, "smoke.lua"), "utf8");
  if (lauxlib.luaL_loadbuffer(L, to_luastring(src), null, to_luastring("@smoke.lua")) !== 0 || lua.lua_pcall(L, 0, 0, 0) !== 0) {
    console.log("smoke: error: " + lua.lua_tojsstring(L, -1)); return false;
  }
  const get = (name) => { lua.lua_getglobal(L, to_luastring(name)); const v = lua.lua_tojsstring(L, -1); lua.lua_pop(L, 1); return v; };
  console.log(get("RESULT"));
  const failed = Number(get("FAILURES"));
  console.log(failed ? `smoke: ${failed} failed` : "smoke: all passed");
  return failed === 0;
}

// WhatsNew.lua's versions each have a CHANGELOG.md entry; the newest may wait for its candidate while
// [Unreleased] has notes.
function whatsNew() {
  const wn = fs.readFileSync(path.join(ADDON, "WhatsNew.lua"), "utf8");
  const log = fs.readFileSync(path.join(ROOT, "CHANGELOG.md"), "utf8");
  const versions = [...wn.matchAll(/\bv = "([^"]+)"/g)].map((m) => m[1]);
  const unreleased = (log.match(/^## \[Unreleased\]\s*\n([\s\S]*?)^## \[/m) || [])[1] || "";
  let ok = versions.length > 0;
  versions.forEach((v, i) => {
    if (log.includes("## [" + v + "]")) return;
    if (i === 0 && unreleased.trim()) return;
    ok = false; console.log("FAIL  WhatsNew " + v + " has no CHANGELOG.md entry");
  });
  console.log(ok ? "whatsnew: every highlighted version is in CHANGELOG.md" : "whatsnew: FAILED");
  return ok;
}

const results = [];
if (what === "all" || what === "check") results.push(check(), whatsNew());
if (what === "all" || what === "smoke") results.push(smoke());
const green = results.length > 0 && results.every(Boolean);
console.log(green ? "GREEN" : "RED");
process.exit(green ? 0 : 1);
