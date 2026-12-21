-- Standing Orders: one window for the whole suite. An Overview tab lists every Standing Orders addon
-- (installed or not, loaded or not, version, when its version last changed), and each loaded addon gets
-- a tab showing its own settings page. The hub never changes the other addons: it borrows each one's
-- Options page while its tab is open and hands it back afterwards (UI.lua).
local ADDON, ns = ...
local SO = {}
_G.StandingOrders = SO
ns.SO = SO

ns.NAME, ns.PREFIX = "Standing Orders", "Standing Orders: "
local PREFIX = ns.PREFIX

-- The known suite members: folders and API globals, the current name first and the old one after it,
-- so an install with either works. Any other installed addon titled "Standing Orders: X" is picked up too.
local KNOWN = {
  { short = "Custodian", folders = { "StandingOrders_Custodian", "StandingOrders_Quartermaster", "Faves" },
    globals = { "StandingOrdersCustodian", "StandingOrdersQuartermaster", "Faves" }, method = "OpenSettings", cmd = "/soc" },
  { short = "Vendor", folders = { "StandingOrders_Vendor", "SellAll" },
    globals = { "StandingOrdersVendor", "SellAll" }, method = "OpenSettings", cmd = "/sov" },
  { short = "Mail", folders = { "StandingOrders_Mail", "MailAll" },
    globals = { "StandingOrdersMail", "MailAll" }, method = "ShowSettings", cmd = "/som" },
}

-- Opens a known addon's own settings through the first of its API globals that has the method.
local function Opener(k)
  return function()
    if ns.Refused("opening another addon's settings") then return end -- the demo guard (UI.lua)
    for _, name in ipairs(k.globals) do
      local api = _G[name]
      if type(api) == "table" and type(api[k.method]) == "function" then return api[k.method](api) end
    end
  end
end

local A = C_AddOns or {}
local GetNumAddOns = A.GetNumAddOns or GetNumAddOns
local GetAddOnInfo = A.GetAddOnInfo or GetAddOnInfo
local GetMeta = A.GetAddOnMetadata or GetAddOnMetadata
local IsLoaded = A.IsAddOnLoaded or IsAddOnLoaded

local db -- StandingOrdersDB, set at ADDON_LOADED
-- The settings everything reads and writes. While the demo tour runs (Demo.lua) this is its in-memory copy,
-- so nothing the tour shows or the player changes there reaches SavedVariables.
function ns.DB() return ns.demo and ns.demo.db or db end
function ns.RealDB() return db end

function ns.Print(fmt, ...)
  print("|cff33bbffStanding Orders|r: " .. (select("#", ...) > 0 and fmt:format(...) or fmt))
end

-- Chat logging (wow-mod-dev ui.md §5): off, basic or verbose. ns.Log is for routine lines (basic) and
-- debugging detail (verbose); command replies and warnings use ns.Print and always show. Off unless the
-- player chose a level (db.chatLog); a saved choice is never reset or overwritten.
ns.LEVELS = { "off", "basic", "verbose" }
local LEVEL = { off = 0, basic = 1, verbose = 2 }
function ns.IsDevBuild()
  if GetMeta and GetMeta(ADDON, "X-Dev-Build") then return true end -- stamped by an install script; never in release zips
  local v = GetMeta and GetMeta(ADDON, "Version") or ""
  -- Only a clean release tag is a release: 1.2.0, v1.2.0, or a published test tag v1.2.0-beta1 (alpha, beta, rc).
  -- Describe output, a bare hash, candidate/..., dev, "" and the unfilled @project-version@ are all dev builds.
  local core, pre = v:match("^v?(%d+%.%d+%.%d+)(.*)$")
  if not core then return true end
  return not (pre == "" or pre:match("^%-alpha%d*$") or pre:match("^%-beta%d*$") or pre:match("^%-rc%d*$"))
end
-- Once, at ADDON_LOADED: a dev install that already had saved data and no saved choice keeps the basic it
-- showed under the old default. A fresh install (no saved data yet) stays at off.
function ns.MigrateChatLevel(hadData)
  if db.chatLogMigrated then return end
  if hadData and db.chatLog == nil and ns.IsDevBuild() then db.chatLog = "basic" end
  db.chatLogMigrated = true
end
function ns.ChatLevel()
  local d = ns.DB()
  return d and LEVEL[d.chatLog or ""] and d.chatLog or "off"
end
-- The levels the dropdown offers: Verbose only on dev builds, or once chosen.
function ns.ChatLevelsOffered()
  if ns.IsDevBuild() or ns.ChatLevel() == "verbose" then return ns.LEVELS end
  return { "off", "basic" }
end
function ns.SetChatLevel(level)
  if not LEVEL[level] then return false end
  ns.DB().chatLog = level
  return true
end
function ns.Log(level, fmt, ...)
  if LEVEL[ns.ChatLevel()] >= LEVEL[level] then ns.Print(fmt, ...) end
end

local function StripColors(s)
  return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

---------------------------------------------------------------------------------------------------
-- Borrowing the addons' Options pages. Each one registers its page at PLAYER_LOGIN; these post-hooks
-- (no taint: nothing is replaced) note the frame of every page named "Standing Orders: X".

local pages = {} -- [title] = frame
ns.pages = pages

local function Capture(frame, name)
  name = type(name) == "string" and name or (type(frame) == "table" and frame.name)
  if type(frame) == "table" and type(name) == "string" and name:sub(1, #PREFIX) == PREFIX then
    pages[name] = frame
    ns.Log("verbose", "found the Options page of %s, for its tab.", name)
  end
end
if Settings and Settings.RegisterCanvasLayoutCategory then
  hooksecurefunc(Settings, "RegisterCanvasLayoutCategory", Capture)
end
if InterfaceOptions_AddCategory then
  hooksecurefunc("InterfaceOptions_AddCategory", function(frame) Capture(frame) end)
end

---------------------------------------------------------------------------------------------------
-- The suite: who is installed, loaded, which version.

local function Info(folder)
  local ok, name, title, _, loadable, reason = pcall(GetAddOnInfo, folder)
  if not ok or not name or reason == "MISSING" then return nil end
  return StripColors(title or name), loadable, reason
end

-- A version as players read it: "1.2.0", "0.1.0-beta1", "1.2.0 dev" for a build after (or between) tags,
-- and "dev" before the first tag. The raw string (git describe, candidate tags) stays in /so status.
function ns.ShortVersion(v)
  if not v then return nil end
  local core, rest = v:gsub("^candidate/", ""):match("^v?(%d+%.%d+%.%d+)(.*)$")
  if not core then return "dev" end
  local pre = rest:gsub("%-%d+%-g%x+", ""):gsub("%-dirty$", "")
  local dev = pre ~= rest or v:find("^candidate/") ~= nil
  if pre ~= "" and not (pre:match("^%-alpha%d*$") or pre:match("^%-beta%d*$") or pre:match("^%-rc%d*$")) then
    pre, dev = "", true
  end
  return core .. pre .. (dev and " dev" or "")
end

function ns.Version(folder)
  local v = GetMeta and GetMeta(folder, "Version")
  return (v and v ~= "" and v ~= "@project-version@") and v or "dev"
end

-- Every suite member, known or found: { folder, short, title, installed, loaded, reason, version, seen }.
-- The demo tour swaps in its own made-up list here (ns.demo.Mods): the one place the hub reads the suite from.
function SO.Mods()
  if ns.demo then return ns.demo.Mods() end
  local t0 = ns.ScanStart and ns.ScanStart()
  local list, byFolder = {}, {}
  for _, k in ipairs(KNOWN) do
    local folder = k.folders[1]
    for _, f in ipairs(k.folders) do if Info(f) then folder = f; break end end
    local m = { folder = folder, short = k.short, open = Opener(k), title = PREFIX .. k.short, cmd = k.cmd }
    list[#list + 1] = m
    for _, f in ipairs(k.folders) do byFolder[f] = m end
  end
  local numAddOns = GetNumAddOns and GetNumAddOns() or 0
  for i = 1, numAddOns do
    local folder = (GetAddOnInfo(i))
    local title = folder and Info(folder)
    if title and folder ~= ADDON and not byFolder[folder] and title:sub(1, #PREFIX) == PREFIX then
      local m = { folder = folder, short = title:sub(#PREFIX + 1), title = title }
      list[#list + 1], byFolder[folder] = m, m
    end
  end
  for _, m in ipairs(list) do
    local title, _, reason = Info(m.folder)
    m.installed = title ~= nil
    if title then m.title = title end
    m.loaded = m.installed and IsLoaded(m.folder) and true or false
    m.reason = reason
    m.version = m.installed and ns.Version(m.folder) or nil
    local icon = m.installed and GetMeta and GetMeta(m.folder, "IconTexture")
    m.icon = icon ~= "" and icon or nil -- the addon's own ## IconTexture, shown on its row and tab
    m.seen = db and db.seen[m.folder]
  end
  if ns.ScanDone then
    local loaded = 0
    for _, m in ipairs(list) do if m.loaded then loaded = loaded + 1 end end
    ns.ScanDone(t0, numAddOns, #list, loaded)
  end
  return list
end

-- Remembers when each addon's version changed, so tabs can be sorted by most recently updated.
function ns.NoteVersions()
  for _, m in ipairs(SO.Mods()) do
    local s = db.seen[m.folder]
    if m.installed and (not s or s.version ~= m.version) then
      if s then ns.Log("basic", "%s updated: %s to %s.", m.title, ns.ShortVersion(s.version) or "?", ns.ShortVersion(m.version)) end
      db.seen[m.folder] = { version = m.version, at = time(), previous = s and s.version }
    end
  end
end

function ns.StatusText(m)
  if not m.installed then return "|cff808080not installed|r" end
  if m.loaded then return "|cff40ff40loaded|r" end
  if m.reason == "DISABLED" then return "|cffffd100installed, disabled|r" end
  local why = m.reason and (" (" .. m.reason:lower():gsub("_", " ") .. ")") or ""
  return "|cffff8040installed, not loaded|r" .. why
end

-- The loaded addons in tab order: A-Z by short name, or most recently updated first.
function SO.TabMods()
  local tabs = {}
  for _, m in ipairs(SO.Mods()) do if m.loaded then tabs[#tabs + 1] = m end end
  local recent = ns.DB() and ns.DB().order == "recent"
  table.sort(tabs, function(a, b)
    local ta, tb = a.seen and a.seen.at or 0, b.seen and b.seen.at or 0
    if recent and ta ~= tb then return ta > tb end
    return a.short < b.short
  end)
  return tabs
end

function SO.Status()
  local function V(v) -- the short version, plus the raw one when they differ
    local short = ns.ShortVersion(v)
    return short == v and v or ("%s (%s)"):format(short, v)
  end
  ns.Print("%s %s", ns.NAME, V(ns.Version(ADDON)))
  for _, m in ipairs(SO.Mods()) do
    print(("  %s: %s%s"):format(m.title, ns.StatusText(m), m.version and ("  " .. V(m.version)) or ""))
  end
end

---------------------------------------------------------------------------------------------------
-- Saved settings (tab order, versions seen) and startup.

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON then
    ns.freshInstall = StandingOrdersDB == nil -- no saved data at all: the Welcome popup (WhatsNew.lua)
    local hadData = StandingOrdersDB ~= nil
    StandingOrdersDB = StandingOrdersDB or {}
    db = StandingOrdersDB
    db.seen = db.seen or {} -- [folder] = { version, at, previous }
    if db.order ~= "recent" then db.order = "alpha" end
    ns.MigrateChatLevel(hadData)
  elseif event == "PLAYER_LOGIN" then
    ns.NoteVersions()
    if ns.OnLogin then ns.OnLogin() end
  end
end)
