-- Smoke test: loads Standing Orders in a Lua VM with a small stubbed WoW API and drives it.
-- Run by tools/run.js, which passes the addon's files (TOC order) as FILES = { {name, source}, ... }.
-- Character names never appear here: the hub doesn't touch any.
local failures, out = 0, {}
local function ok(cond, what)
  if cond then out[#out + 1] = "  ok    " .. what else failures = failures + 1; out[#out + 1] = "  FAIL  " .. what end
end

---------------------------------------------------------------------------------------------------
-- Frames

local frames = {}
local M = {}
local FIELDS = { TitleText = true, text = true, Text = true, name = true, Left = true }
local MT = { __index = function(_, k) if FIELDS[k] or k:sub(1, 1) == "_" then return nil end; return M[k] or function() end end }
local function New(kind, name, parent)
  local f = setmetatable({ _kind = kind, _parent = parent, _shown = true, _scripts = {}, _text = "", _h = 100, _w = 100 }, MT)
  if name then _G[name] = f end
  frames[#frames + 1] = f
  return f
end
function M:SetParent(p) self._parent = p end
function M:GetParent() return self._parent end
function M:Show() local was = self:IsShown(); self._shown = true; if not was and self._scripts.OnShow then self._scripts.OnShow(self) end end
function M:Hide() local was = self:IsShown(); self._shown = false; if was and self._scripts.OnHide then self._scripts.OnHide(self) end end
function M:IsShown() return self._shown end
function M:SetScript(k, fn) self._scripts[k] = fn end
function M:GetScript(k) return self._scripts[k] end
function M:Click() if self._scripts.OnClick then self._scripts.OnClick(self, "LeftButton") end end
function M:SetText(t) self._text = t end
function M:GetText() return self._text end
function M:GetStringWidth() return #tostring(self._text) * 6 end
function M:CreateFontString() return New("FontString", nil, self) end
function M:CreateTexture() return New("Texture", nil, self) end
function M:GetFontString() self._fs = self._fs or New("FontString", nil, self); return self._fs end
function M:SetHeight(h) self._h = h end
function M:GetHeight() return self._h end
function M:SetWidth(w) self._w = w end
function M:GetWidth() return self._w end
function M:SetSize(w, h) self._w, self._h = w, h end
function M:GetTop() return 500 end
function M:GetBottom() return 450 end
function M:GetRegions() return end
function M:GetChildren() return end
function M:SetChecked(v) self._checked = v and true or false end
function M:SetTexture(t) self._tex = t end
function M:GetChecked() return self._checked end

function CreateFrame(kind, name, parent, template)
  local f = New(kind, name, parent)
  f._template = template
  if template == "PanelTopTabButtonTemplate" then f.Left, f.Text = New("Texture", nil, f), New("FontString", nil, f); f.Left._tex = "tab art" end
  if kind == "CheckButton" then f.Text = New("FontString", nil, f) end
  if kind == "Frame" and template == nil and parent == nil then f._shown = true end
  return f
end
UIParent = New("Frame", "UIParent")

---------------------------------------------------------------------------------------------------
-- Addons, settings, misc

local ADDONS = {
  { "StandingOrders", "Standing Orders", true, nil, "v0.1.0" },
  { "StandingOrders_Custodian", "Standing Orders: Custodian", true, nil, "v1.2.0" },
  { "SellAll", "Standing Orders: Vendor", true, nil, "v1.1.0" },
  { "SOExtra", "Standing Orders: Extra", false, "DISABLED", "v0.0.1" },
  { "OtherAddon", "Something Else", true, nil, "1.0" },
}
local function Find(x)
  if type(x) == "number" then return ADDONS[x] end
  for _, a in ipairs(ADDONS) do if a[1] == x then return a end end
end
C_AddOns = {
  GetNumAddOns = function() return #ADDONS end,
  GetAddOnInfo = function(x)
    local a = Find(x)
    if not a then return x, nil, nil, false, "MISSING" end
    return a[1], a[2], "", a[3], a[4]
  end,
  GetAddOnMetadata = function(x, field)
    local a = Find(x)
    if not a then return nil end
    if field == "Version" then return a[5] end
    if field == "X-Dev-Build" then return a[6] end
    if field == "IconTexture" and a[1] == "SellAll" then return "Interface\\AddOns\\SellAll\\Icon" end
  end,
  IsAddOnLoaded = function(x) local a = Find(x); return a and a[3] or false end,
}

function hooksecurefunc(a, b, c)
  local tbl, name, fn = a, b, c
  if type(a) == "string" then tbl, name, fn = _G, a, b end
  local orig = tbl[name]
  tbl[name] = function(...) local r = { orig(...) }; fn(...); return (table.unpack or unpack)(r) end
end
local categories = {}
Settings = {
  RegisterCanvasLayoutCategory = function(frame, name) local c = { frame = frame, name = name }; return c end,
  RegisterAddOnCategory = function(c) categories[#categories + 1] = c end,
}
C_Timer = { After = function(_, fn) fn() end }
dropdownItems = {}
function UIDropDownMenu_SetWidth() end
function UIDropDownMenu_Initialize(dd, fn) dd._init = fn end
function UIDropDownMenu_CreateInfo() return {} end
function UIDropDownMenu_AddButton(info) dropdownItems[#dropdownItems + 1] = info end
function UIDropDownMenu_SetText(dd, t) dd._ddText = t end
function CloseDropDownMenus() end
function PanelTemplates_TabResize(tab, pad) tab._w = #tostring(tab._text) * 6 + 32 + (pad or 0) end
function PanelTemplates_SelectTab(tab) tab._selected = true end
function PanelTemplates_DeselectTab(tab) tab._selected = false end
time, date = os.time, os.date
tinsert = table.insert
UISpecialFrames, SlashCmdList = {}, {}
local printed = {}
print = function(...) printed[#printed + 1] = table.concat({ ... }, " ") end

---------------------------------------------------------------------------------------------------
-- Load and drive

local ns = {}
for _, file in ipairs(FILES) do
  local chunk, err = load(file[2], "@" .. file[1])
  if not chunk then error(err) end
  chunk("StandingOrders", ns)
end
local function Fire(event, ...)
  for _, f in ipairs(frames) do if f._scripts.OnEvent then f._scripts.OnEvent(f, event, ...) end end
end

Fire("ADDON_LOADED", "StandingOrders")
-- Standing Orders: Custodian registers its Options page at PLAYER_LOGIN, like the real one; Vendor registers none here.
local cmdPage = CreateFrame("Frame")
cmdPage.name = "Standing Orders: Custodian"
Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(cmdPage, cmdPage.name))
cmdPage:Hide()
Fire("PLAYER_LOGIN")

local SO = StandingOrders
ok(SO and ns.pages["Standing Orders: Custodian"] == cmdPage, "captures the Custodian Options page")
ok(#categories == 2 and categories[2].name == "Standing Orders", "registers its own Options page")
ok(StandingOrdersDB.seen.StandingOrders_Custodian and StandingOrdersDB.seen.StandingOrders_Custodian.version == "v1.2.0", "remembers versions seen")
ok(StandingOrdersDB.seen.StandingOrders_Mail == nil, "nothing saved for an addon that isn't installed")

local mods = {}
for _, m in ipairs(SO.Mods()) do mods[m.folder] = m end
ok(mods.StandingOrders_Mail and not mods.StandingOrders_Mail.installed, "Mail: not installed")
ok(mods.SOExtra and mods.SOExtra.installed and not mods.SOExtra.loaded, "finds an unknown Standing Orders addon, disabled")
ok(mods.OtherAddon == nil, "ignores other addons")
local tabs = SO.TabMods()
ok(#tabs == 2 and tabs[1].short == "Custodian" and tabs[2].short == "Vendor" and tabs[2].folder == "SellAll", "tabs: loaded addons only, A-Z; old Vendor folder still found")

SlashCmdList.STANDINGORDERS("")
local win = StandingOrdersFrame
ok(win and win:IsShown(), "/so opens the window")
local function Count(path)
  local n = 0
  for _, f in ipairs(frames) do if f._tex == path and f._shown then n = n + 1 end end
  return n
end
ok(Count("Interface\\AddOns\\StandingOrders\\Icon") == 4, "hub icon on the window title, Overview heading and tab, and the Options page")
ok(Count("Interface\\AddOns\\SellAll\\Icon") == 2, "Vendor's own icon on its Overview row and its tab")
local blank = 0
for _, f in ipairs(frames) do if f._kind == "Texture" and f._shown and f._tex == nil then blank = blank + 1 end end
ok(blank == 0, "no empty icon shown for addons without one")
SlashCmdList.STANDINGORDERS("custodian")
local holder = cmdPage:GetParent()
ok(holder and holder ~= UIParent and cmdPage:IsShown(), "Custodian tab shows its Options page in the window")
SlashCmdList.STANDINGORDERS("vendor")
ok(cmdPage:GetParent() == nil and not cmdPage:IsShown(), "switching tabs gives the page back")
SlashCmdList.STANDINGORDERS("custodian")
win:Hide()
ok(cmdPage:GetParent() == nil and not cmdPage:IsShown(), "closing the window gives the page back")
local container = CreateFrame("Frame", "SettingsContainer")
SlashCmdList.STANDINGORDERS("")
SlashCmdList.STANDINGORDERS("custodian")
cmdPage:SetParent(container) -- Esc > Options took it while the window was open
win:Hide()
ok(cmdPage:GetParent() == container, "doesn't take a page back from Esc > Options")

win:Hide()
for _, word in ipairs({ "settings", "options", " Settings " }) do
  win:Hide()
  SlashCmdList.STANDINGORDERS(word)
  local closed = win:IsShown() and ns.ShownPage() == "overview"
  SlashCmdList.STANDINGORDERS("custodian")
  SlashCmdList.STANDINGORDERS(word)
  ok(closed and win:IsShown() and ns.ShownPage() == "overview", "/so " .. word .. " opens the settings (Overview tab), from closed and from another tab")
end
win:Hide()

-- Chat logging: off on every build unless chosen; a dev install keeps the basic it had, once; choices never reset.
local db = StandingOrdersDB
ok(ns.ChatLevel() == "off" and db.chatLog == nil and db.chatLogMigrated, "chat logging: a fresh release install starts at off, nothing saved")
for _, v in ipairs({ "v0.3.0-2-gabc1234", "@project-version@", "52dfde2", "candidate/v0.4.0", "v0.3.0-dirty", "dev", "" }) do
  ADDONS[1][5] = v
  ok(ns.IsDevBuild() and ns.ChatLevel() == "off", "dev build, still off by default: version '" .. v .. "'")
end
for _, v in ipairs({ "v0.4.0-dirty", "v0.4.0-beta1-dirty", "v0.4.0-beta1-2-gabc1234" }) do
  ADDONS[1][5] = v
  ok(ns.IsDevBuild(), "dev build: version '" .. v .. "'")
end
for _, v in ipairs({ "v0.4.0", "0.4.0", "v0.1.0-beta1", "v0.1.0-alpha", "0.1.0-rc2" }) do
  ADDONS[1][5] = v
  ok(not ns.IsDevBuild(), "release build: version '" .. v .. "'")
end
ADDONS[1][6] = "candidate/v0.4.0-1-gabc1234"
ok(ns.IsDevBuild(), "dev build: a release version with X-Dev-Build in the TOC")
ADDONS[1][6] = nil
-- The one-time upgrade from the old dev-build default.
ADDONS[1][5] = "candidate/v0.3.0-3-g52dfde2"
db.chatLog, db.chatLogMigrated = nil, nil
ns.MigrateChatLevel()
ok(db.chatLog == "basic" and db.chatLogMigrated, "upgrade: a dev install with no choice saved keeps basic")
db.chatLog = nil
ns.MigrateChatLevel()
ok(db.chatLog == nil and ns.ChatLevel() == "off", "upgrade runs only once")
db.chatLog, db.chatLogMigrated = "verbose", nil
ns.MigrateChatLevel()
ok(db.chatLog == "verbose", "upgrade never overwrites a saved verbose")
ADDONS[1][5] = "v0.4.0"
db.chatLog, db.chatLogMigrated = nil, nil
ns.MigrateChatLevel()
ok(db.chatLog == nil and ns.ChatLevel() == "off", "upgrade leaves a release install at off")
SlashCmdList.STANDINGORDERS("log basic")
printed = {}
ADDONS[3][5] = "v1.2.0"
ns.NoteVersions()
ok(#printed == 1 and printed[1]:find("Vendor updated: 1.1.0 to 1.2.0", 1, true), "basic: says when a member addon was updated")
SlashCmdList.STANDINGORDERS("log off")
printed = {}
ADDONS[3][5] = "v1.3.0"
ns.NoteVersions()
ok(db.chatLog == "off" and #printed == 0, "/so log off: saved, and routine lines stop")
printed = {}
SlashCmdList.STANDINGORDERS("log")
ok(printed[1] and printed[1]:find("Chat logging: off", 1, true), "/so log prints the current level")
SlashCmdList.STANDINGORDERS("log loud")
ok(db.chatLog == "off" and printed[2]:find("off, basic or verbose", 1, true), "/so log with a wrong word keeps the level and says the choices")
SlashCmdList.STANDINGORDERS("log verbose")
printed = {}
ns.Log("verbose", "detail")
ns.Log("basic", "routine")
ok(#printed == 2, "verbose: shows basic and verbose lines")
-- The Overview dropdown.
SlashCmdList.STANDINGORDERS("settings")
local dd = ns.ShownPage() == "overview" and ns.overview.log
local function Menu()
  local items = {}
  dropdownItems = items
  dd._init(dd, 1)
  return items
end
ok(dd and dd._kind == "Frame" and dd._template == "UIDropDownMenuTemplate", "chat logging is a dropdown")
ok(dd._ddText == "Verbose", "the dropdown shows the saved level")
local items = Menu()
ok(#items == 3 and items[3].checked, "release build with verbose chosen: Off, Basic, Verbose, Verbose ticked")
items[2].func(nil, items[2].arg1)
ok(db.chatLog == "basic" and dd._ddText == "Basic", "picking Basic saves it and the dropdown shows it")
ok(#Menu() == 2, "release build: Verbose isn't offered")
ADDONS[1][5] = "candidate/v0.3.0-3-g52dfde2"
ok(#Menu() == 3, "dev build: Verbose is offered")
ADDONS[1][5] = "v0.1.0"
db.chatLog = nil
win:Hide()

-- Real tabs: the client's top tab template, the open tab selected.
SlashCmdList.STANDINGORDERS("custodian")
local selected, shownTabs = {}, 0
for _, f in ipairs(frames) do
  if f._template == "PanelTopTabButtonTemplate" and f._shown and f.Left then
    shownTabs = shownTabs + 1
    if f._selected then selected[#selected + 1] = f._text end
  end
end
ok(ns.TabTemplate() == "PanelTopTabButtonTemplate" and shownTabs >= 3, "tabs use the client's top tab template")
ok(#selected == 1 and selected[1] == "Custodian", "only the open tab is selected")
win:Hide()

-- Versions as players read them.
local SHORT = {
  ["v1.2.0"] = "1.2.0", ["1.2.0"] = "1.2.0", ["v0.1.0-beta1"] = "0.1.0-beta1",
  ["candidate/v1.0.0-30-gadb9ed2"] = "1.0.0 dev", ["candidate/v1.0.3"] = "1.0.3 dev",
  ["v0.3.0-3-g52dfde2-dirty"] = "0.3.0 dev", ["v0.1.0-beta1-2-gabc1234"] = "0.1.0-beta1 dev",
  ["55ba1d8"] = "dev", ["dev"] = "dev", ["v1.2.0-dirty"] = "1.2.0 dev",
}
for raw, want in pairs(SHORT) do ok(ns.ShortVersion(raw) == want, ("version '%s' shows as '%s'"):format(raw, want)) end
ADDONS[3][5] = "candidate/v1.0.3-1-g94c3a10"
printed = {}
SO.Status()
local vendorLine
for _, l in ipairs(printed) do if l:find("Vendor") then vendorLine = l end end
ok(vendorLine and vendorLine:find("1.0.3 dev (candidate/v1.0.3-1-g94c3a10)", 1, true), "/so status: short version, raw one after it")

printed = {}
SlashCmdList.STANDINGORDERS("mail")
ok(printed[1] and printed[1]:find("isn't loaded"), "/so mail says it isn't loaded")
StandingOrdersDB.seen.SellAll.at = StandingOrdersDB.seen.StandingOrders_Custodian.at + 10
StandingOrdersDB.order = "recent"
tabs = SO.TabMods()
ok(tabs[1].short == "Vendor", "tabs: most recently updated first")
printed = {}
SO.Status()
ok(#printed == 1 + #SO.Mods(), "/so status prints one line per addon")
SlashCmdList.STANDINGORDERS("help")
ok(#printed > 5, "unknown command prints help")

local opened
StandingOrdersCustodian = { OpenSettings = function(self) opened = self end }
mods = {}
for _, m in ipairs(SO.Mods()) do mods[m.folder] = m end
mods.StandingOrders_Custodian.open()
ok(opened == StandingOrdersCustodian, "opens settings through the new API global")
StandingOrdersCustodian, opened = nil, nil
StandingOrdersQuartermaster = { OpenSettings = function(self) opened = self end }
mods.StandingOrders_Custodian.open()
ok(opened == StandingOrdersQuartermaster, "opens Custodian through its Quartermaster-era global")
SellAll = { OpenSettings = function(self) opened = self end }
mods.SellAll.open()
ok(opened == SellAll, "opens settings through the old API global")

RESULT = table.concat(out, "\n")
FAILURES = failures
