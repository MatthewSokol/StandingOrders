-- The demo tour: /so demo walks the player through the hub with made-up data in the real window.
-- While it runs, ns.demo holds an in-memory copy of the settings (ns.DB) and a made-up suite list (SO.Mods),
-- so nothing is saved and no other addon's settings can be changed: each addon's tab shows a note and a
-- button for that addon's own tour instead of its real Options page. /reload or logging out ends it too.
local ADDON, ns = ...
local SO = ns.SO
local Demo = {}
ns.Demo = Demo

local DAY = 86400

-- The made-up suite: real addon names (the hub only knows these), made-up versions, states and dates.
-- Icons and tour commands come from the real list, so a member that isn't installed shows no icon.
local FAKE = {
  { short = "Custodian", folder = "StandingOrders_Custodian", state = "loaded", version = "1.4.0", ago = 9 },
  { short = "Vendor", folder = "StandingOrders_Vendor", state = "loaded", version = "1.2.0", ago = 1 },
  { short = "Mail", folder = "StandingOrders_Mail", state = "DISABLED", version = "1.1.0", ago = 30 },
}

local function BuildMods(real, now)
  local byShort = {}
  for _, m in ipairs(real) do byShort[m.short] = m end
  local list = {}
  for _, f in ipairs(FAKE) do
    local r = byShort[f.short] or {}
    list[#list + 1] = {
      folder = f.folder, short = f.short, title = ns.PREFIX .. f.short, demo = true,
      installed = true, loaded = f.state == "loaded", reason = f.state ~= "loaded" and f.state or nil,
      version = f.version, icon = r.icon, cmd = r.cmd, realLoaded = r.loaded,
      seen = { version = f.version, at = now - f.ago * DAY },
    }
  end
  return list
end

---------------------------------------------------------------------------------------------------
-- The steps, in the README's feature order. Each stages its scenario and prints 1-3 chat lines.

-- The step's lines: in the tour panel, and in chat so the player can scroll back.
local panel
local function Say(...)
  local lines = {}
  for i = 1, select("#", ...) do
    lines[i] = select(i, ...)
    ns.Print(lines[i])
  end
  if panel then
    panel.text:SetText(table.concat(lines, "\n\n"))
    panel:SetHeight(math.max(150, (panel.text:GetStringHeight() or 0) + 100))
  end
end

local STEPS = {
  { key = "overview", name = "Overview", run = function()
    ns.demo.db.order = "alpha"
    SO.Open("overview")
    Say("This is the Overview: every Standing Orders addon, installed or not, loaded or disabled, with its version and the day you got that version.",
      "Here Mail is installed but disabled, so it gets no tab. The hub's own version is in the heading.")
  end },
  { key = "tabs", name = "One tab per addon", run = function()
    SO.Open("StandingOrders_Custodian")
    Say("Each loaded addon gets its own tab with its real settings: the same page as Esc > Options > AddOns, so a change here is the real change.",
      "The demo shows a note there instead, so nothing can change. The button on it starts that addon's own tour.")
  end },
  { key = "order", name = "Tab order", run = function()
    ns.demo.db.order = "recent"
    SO.Open("overview")
    SO.Refresh()
    Say("Tab order: A-Z, or Recently updated first. The demo just picked Recently updated first, so Vendor, updated yesterday, moved to the first tab.",
      "Click A-Z to switch back. Nothing you pick in the demo is saved.")
  end },
  { key = "logging", name = "Chat logging", run = function()
    SO.Open("overview")
    Say("Chat logging: Off, Basic or Verbose, for the hub's own messages. Basic says when a Standing Orders addon was updated.",
      "It starts at Off. Replies to commands like /so status always show.")
  end },
  { key = "finish", name = "Start for real", run = function()
    SO.Open("overview")
    local tours = {}
    for _, m in ipairs(ns.demo.mods) do
      if m.realLoaded and m.cmd then tours[#tours + 1] = m.cmd .. " demo" end
    end
    Say("That's the tour. Type /so to open the real window, or /so status for the versions in chat. /so demo replays this tour.",
      #tours > 0 and ("Each addon has a tour of its own: " .. table.concat(tours, ", ") .. ".")
        or "Custodian, Vendor and Mail each have a tour of their own, once installed.")
  end },
}
Demo.STEPS = STEPS -- for the smoke test

---------------------------------------------------------------------------------------------------
-- The tour panel (wow-mod-dev demo.md §2): step count and name, the step's lines, Back, Next, End tour.
-- Anchored beside the window's right edge and moves with it (top center when there's no window); once the
-- player drags it, it stays where they put it.

local PANEL_W = 300
local function CreatePanel()
  panel = CreateFrame("Frame", "StandingOrdersTour", UIParent, "BasicFrameTemplateWithInset")
  panel:SetSize(PANEL_W, 150)
  panel:SetFrameStrata("DIALOG")
  panel:SetClampedToScreen(true)
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", function() panel.dragged = true; panel:StartMoving() end)
  panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
  local title = panel.TitleText or panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  if not panel.TitleText then title:SetPoint("TOP", 0, -5) end
  title:SetText(ns.NAME .. " tour")
  panel.marker = ns.Marker(panel)
  panel.step = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  panel.step:SetPoint("TOPLEFT", 14, -32)
  panel.text = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  panel.text:SetPoint("TOPLEFT", panel.step, "BOTTOMLEFT", 0, -8)
  panel.text:SetWidth(PANEL_W - 28)
  panel.text:SetJustifyH("LEFT")
  panel.text:SetJustifyV("TOP")
  local function Button(text, x, onClick)
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(86, 22)
    b:SetPoint("BOTTOM", x, 12)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
  end
  panel.back = Button("Back", -92, function() Demo.Go(ns.demo.step - 1) end)
  panel.next = Button("Next", 0, function() Demo.Go(ns.demo.step + 1) end)
  panel.stop = Button("End tour", 92, function() Demo.Stop() end)
  if panel.CloseButton then panel.CloseButton:SetScript("OnClick", function() Demo.Stop() end) end
end

local function ShowPanel()
  if not panel then CreatePanel() end
  local i = ns.demo.step
  panel.step:SetText(("%d/%d  %s"):format(i, #STEPS, STEPS[i].name))
  panel.back[i > 1 and "Enable" or "Disable"](panel.back)
  panel.next[i < #STEPS and "Enable" or "Disable"](panel.next)
  local win = _G.StandingOrdersFrame
  if not panel.dragged then
    panel:ClearAllPoints()
    if win and win:IsShown() then panel:SetPoint("TOPLEFT", win, "TOPRIGHT", 4, 0)
    else panel:SetPoint("TOP", UIParent, "TOP", 0, -80) end
  end
  panel[ns.demo.noPanel and "Hide" or "Show"](panel) -- screenshot mode "clean" hides it (DemoShots.lua)
  ns.UpdateMarkers()
end
Demo.ShowPanel = ShowPanel -- for DemoShots.lua
Demo.Panel = function() return panel end -- for the smoke test

---------------------------------------------------------------------------------------------------
-- Start, step, stop

function Demo.Start(key)
  if not ns.demo then
    local real = SO.Mods() -- read before the swap: icons, tour commands, what's really loaded
    local d = ns.RealDB() or {}
    ns.demo = { db = { order = "alpha", chatLog = d.chatLog, seen = {} }, step = 1 }
    ns.demo.mods = BuildMods(real, time())
    ns.demo.Mods = function() return ns.demo.mods end
    SO.Refresh() -- an open window re-lays its tabs for the made-up suite
    ns.Print("Demo tour: made-up addons and versions, marked DEMO. Nothing is saved, and no addon's settings can change.")
  end
  local i = 1
  for n, s in ipairs(STEPS) do if s.key == key then i = n end end
  Demo.Go(i)
end

function Demo.Go(i)
  if not ns.demo or i < 1 or i > #STEPS then return end
  ns.demo.step = i
  if not panel then CreatePanel() end
  STEPS[i].run() -- opens the frame the step shows, and fills the panel's text
  SO.Refresh() -- re-lays the tabs for the step's tab order, so a jump back to the Overview shows A-Z again
  ShowPanel() -- then anchors beside that frame
end

function Demo.Stop()
  if not ns.demo then return end
  ns.demo = nil
  if panel then panel:Hide() end
  SO.Refresh()
  ns.UpdateMarkers()
  ns.Print("Demo tour ended. Everything is back to your real addons and settings.")
end

-- Ends the hub's tour and starts a member addon's own (its slash command with "demo").
function Demo.HandOff(m)
  local key
  for k in pairs(SlashCmdList) do
    if _G["SLASH_" .. k .. "1"] == m.cmd then key = k end
  end
  Demo.Stop()
  if _G.StandingOrdersFrame then _G.StandingOrdersFrame:Hide() end
  if key then SlashCmdList[key]("demo") else ns.Print("Type %s demo for %s's tour.", m.cmd, m.short) end
end

-- /so demo [next|back|off|<step>]
function Demo.Command(arg)
  if arg == "" then return Demo.Start() end
  if arg == "off" or arg == "end" or arg == "stop" then return Demo.Stop() end
  local shots, how = arg:match("^(shots)%s*(%S*)$")
  if shots and ns.DemoShots then return ns.DemoShots(how) end
  if arg == "next" or arg == "back" then
    if not ns.demo then return Demo.Start() end
    return Demo.Go(ns.demo.step + (arg == "next" and 1 or -1))
  end
  for _, s in ipairs(STEPS) do if s.key == arg then return Demo.Start(arg) end end
  local keys = {}
  for _, s in ipairs(STEPS) do keys[#keys + 1] = s.key end
  ns.Print("/so demo [next|back|off], or a step: %s.", table.concat(keys, ", "))
end
