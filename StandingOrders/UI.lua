-- The Standing Orders window: an Overview tab, then one tab per loaded suite addon showing its own
-- Options page. A page is borrowed (reparented into the window) only while its tab is shown, and
-- given back when the tab changes or the window closes, so Esc > Options keeps working as before.
local ADDON, ns = ...
local SO = ns.SO

local W, H = 720, 580
local window, scroll, holder, overview, missing
local tabs, tabButtons, shown, lastKey = {}, {}, nil, "overview"
function ns.ShownPage() return shown == overview and "overview" or shown end -- for the smoke test
local borrowed = {} -- [page frame] = its own parent (false for none)

local function Label(parent, text, font)
  local fs = parent:CreateFontString(nil, "ARTWORK", font or "GameFontHighlight")
  fs:SetJustifyH("LEFT")
  fs:SetText(text or "")
  return fs
end

local ICON = "Interface\\AddOns\\StandingOrders\\Icon"

local function Icon(parent, size)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetTexture(ICON)
  t:SetSize(size, size)
  return t
end

-- A large title with the icon to its left; returns the icon (anchor what follows below it) and the title.
local function Heading(parent, text, x, y)
  local icon = Icon(parent, 32)
  icon:SetPoint("TOPLEFT", x, y)
  local title = Label(parent, text, "GameFontNormalLarge")
  title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
  return icon, title
end

-- The DEMO marker: a red label on every hub frame, shown while the demo tour runs (hidden only in the
-- dev-only screenshot mode, DemoShots.lua).
local markers = {}
function ns.Marker(parent, point, x, y)
  local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  fs:SetPoint(point or "TOPLEFT", x or 8, y or -4)
  fs:SetText("|cffff3030DEMO|r")
  markers[#markers + 1] = fs
  fs[ns.demo and not ns.demo.shots and "Show" or "Hide"](fs)
  return fs
end
function ns.UpdateMarkers()
  local on = ns.demo and not ns.demo.shots
  for _, fs in ipairs(markers) do fs[on and "Show" or "Hide"](fs) end
end
ns.markers = markers -- for the smoke test

-- The demo guard: everything the hub does outside its own window (opening another addon's settings,
-- borrowing its Options page) starts here, and is refused while the demo runs.
function ns.Refused(what)
  if not ns.demo then return false end
  ns.Print("Not in the demo: %s.", what)
  return true
end

local function Later(fn)
  if C_Timer and C_Timer.After then C_Timer.After(0, fn) else fn() end
end

-- How tall a page's content is: from its top to the lowest shown region or child.
local function Extent(frame)
  local top = frame:GetTop()
  if not top then return nil end
  local low = top
  local function Look(r)
    if r:IsShown() then
      local b = r:GetBottom()
      if b and b < low then low = b end
    end
  end
  for _, r in ipairs({ frame:GetRegions() }) do Look(r) end
  for _, c in ipairs({ frame:GetChildren() }) do Look(c) end
  return top - low + 16
end

-- Sizes the scroll area to the page, after the page has laid itself out.
local function Fit(page)
  local view = scroll:GetHeight()
  page:SetHeight(view)
  holder:SetHeight(view)
  Later(function()
    if shown ~= page then return end
    local h = math.max(view, Extent(page) or view)
    page:SetHeight(h)
    holder:SetHeight(h)
  end)
end

local function Borrow(page)
  if ns.LagCount then ns.LagCount("borrow", 1) end
  if page:GetParent() ~= holder then borrowed[page] = page:GetParent() or false end
  page:SetParent(holder)
  page:ClearAllPoints()
  page:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
  page:SetWidth(holder:GetWidth())
  page:Show()
end

-- Gives a page back, unless Esc > Options has taken it in the meantime.
local function Return(page)
  if borrowed[page] == nil or page:GetParent() ~= holder then return end
  page:Hide()
  page:ClearAllPoints()
  page:SetParent(borrowed[page] or nil)
  borrowed[page] = nil
end

local function Hide(page)
  if not page then return end
  if borrowed[page] ~= nil then Return(page) else page:Hide() end
end

---------------------------------------------------------------------------------------------------
-- Overview tab

local COLS = { 0, 230, 390, 510 }
local rows = {}

local function Row(i)
  if rows[i] then return rows[i] end
  local r = {}
  for c = 1, 4 do r[c] = Label(overview, "", c == 1 and "GameFontNormal" or "GameFontHighlight") end
  r.icon = Icon(overview, 16)
  r.open = CreateFrame("Button", nil, overview, "UIPanelButtonTemplate")
  r.open:SetSize(60, 20)
  local y = -96 - i * 24
  r.icon:SetPoint("TOPLEFT", COLS[1], y + 2)
  r[1]:SetPoint("TOPLEFT", COLS[1] + 20, y)
  for c = 2, 4 do r[c]:SetPoint("TOPLEFT", COLS[c], y) end
  r.open:SetPoint("TOPLEFT", COLS[4] + 100, y + 3)
  rows[i] = r
  return r
end

local function LevelText(l) return l:sub(1, 1):upper() .. l:sub(2) end -- "basic" -> "Basic"

local function RefreshOverview()
  local db = ns.DB()
  overview.title:SetText(("%s %s"):format(ns.NAME, ns.HeadingVersion and ns.HeadingVersion() or ns.ShortVersion(ns.Version(ADDON))))
  local mods = SO.Mods()
  for i, m in ipairs(mods) do
    local r = Row(i)
    r[1]:SetText(m.title)
    r.icon:SetTexture(m.icon)
    r.icon[m.icon and "Show" or "Hide"](r.icon)
    r[2]:SetText(ns.StatusText(m))
    r[3]:SetText(ns.ShortVersion(m.version) or "")
    r[4]:SetText(m.seen and m.seen.at and date("%Y-%m-%d", m.seen.at) or "")
    r.open:SetText("Open")
    r.open[m.loaded and "Show" or "Hide"](r.open)
    r.open:SetScript("OnClick", function() SO.Select(m.folder) end)
    for c = 1, 4 do r[c]:Show() end
  end
  for i = #mods + 1, #rows do
    for c = 1, 4 do rows[i][c]:Hide() end
    rows[i].icon:Hide()
    rows[i].open:Hide()
  end
  overview.orderLabel:ClearAllPoints()
  overview.orderLabel:SetPoint("TOPLEFT", 0, -96 - (#mods + 1) * 24 - 16)
  overview.alpha:SetChecked(db.order ~= "recent")
  overview.recent:SetChecked(db.order == "recent")
  UIDropDownMenu_SetText(overview.log, LevelText(ns.ChatLevel()))
end

local function CreateOverview()
  overview = CreateFrame("Frame", nil, holder)
  ns.overview = overview -- for the smoke test
  local icon
  icon, overview.title = Heading(overview, "", 0, 0)
  local note = Label(overview, "Every Standing Orders addon, installed or not. Each loaded one has its own tab with the " ..
    "same settings as its page in Esc > Options > AddOns.")
  note:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -8)
  note:SetWidth(W - 80)
  local heads = { "Addon", "Status", "Version", "Version since" }
  for c = 1, 4 do Label(overview, heads[c], "GameFontDisableSmall"):SetPoint("TOPLEFT", COLS[c], -96) end

  overview.orderLabel = Label(overview, "Tab order:", "GameFontNormal")
  -- Tab order is one choice of two: radio buttons (the user's pick), each with its own label, which is
  -- clickable too. RefreshOverview ticks the one that matches the saved order.
  local function Radio(text, anchor, gap, onClick)
    local b = CreateFrame("CheckButton", nil, overview, "UIRadioButtonTemplate")
    b:SetPoint("LEFT", anchor, "RIGHT", gap, 0)
    local label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", b, "RIGHT", 4, 0)
    label:SetText(text)
    b.label = label
    b:SetHitRectInsets(0, -((label:GetStringWidth() or 0) + 4), 0, 0) -- the label is part of the button
    b:SetScript("OnClick", function() onClick(); SO.Refresh() end)
    return b
  end
  overview.alpha = Radio("A-Z", overview.orderLabel, 8, function() ns.DB().order = "alpha" end)
  overview.recent = Radio("Recently updated first", overview.alpha.label, 16, function() ns.DB().order = "recent" end)
  -- The hub's own chat logging; Verbose shows only on dev builds (or once chosen).
  overview.logLabel = Label(overview, "Chat logging:", "GameFontNormal")
  overview.logLabel:SetPoint("TOPLEFT", overview.orderLabel, "BOTTOMLEFT", 0, -20)
  local dd = CreateFrame("Frame", "StandingOrdersChatLogDropDown", overview, "UIDropDownMenuTemplate")
  dd:SetPoint("LEFT", overview.logLabel, "RIGHT", -8, -2)
  UIDropDownMenu_SetWidth(dd, 110)
  UIDropDownMenu_Initialize(dd, function(_, level)
    for _, l in ipairs(ns.ChatLevelsOffered()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.arg1, info.checked = LevelText(l), l, ns.ChatLevel() == l
      info.func = function(_, v) ns.SetChatLevel(v); CloseDropDownMenus(); SO.Refresh() end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  overview.log = dd
end

-- Shown on a tab whose addon is loaded but registered no Options page the hub could find.
local function CreateMissing()
  missing = CreateFrame("Frame", nil, holder)
  missing.text = Label(missing, "")
  missing.text:SetPoint("TOPLEFT", 0, 0)
  missing.text:SetWidth(W - 80)
  missing.open = CreateFrame("Button", nil, missing, "UIPanelButtonTemplate")
  missing.open:SetSize(280, 24)
  missing.open:SetPoint("TOPLEFT", missing.text, "BOTTOMLEFT", 0, -12)
end

---------------------------------------------------------------------------------------------------
-- Tabs

local function Key(m) return m == "overview" and "overview" or m.folder end

-- The tabs are the client's own top tabs (PanelTopTabButtonTemplate on Forever, TabButtonTemplate on older
-- clients). A client with neither gets plain buttons. A template is there when the button has its Left art.
local TAB_TEMPLATES = { "PanelTopTabButtonTemplate", "TabButtonTemplate" }
local tabTemplate -- the one that worked, or false for plain buttons

local function NewTab()
  if tabTemplate == nil then
    for _, t in ipairs(TAB_TEMPLATES) do
      local b = CreateFrame("Button", nil, window, t)
      if b.Left and PanelTemplates_TabResize then tabTemplate = t; return b end
      b:Hide()
    end
    tabTemplate = false
  end
  if tabTemplate then return CreateFrame("Button", nil, window, tabTemplate) end
  local b = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
  b:SetHeight(22)
  return b
end
ns.TabTemplate = function() return tabTemplate end -- for the smoke test

local function LayoutTabs()
  tabs = { "overview" }
  for _, m in ipairs(SO.TabMods()) do tabs[#tabs + 1] = m end
  local prev
  for i, m in ipairs(tabs) do
    local b = tabButtons[i]
    if not b then
      b = NewTab()
      b.icon = Icon(b, 16)
      tabButtons[i] = b
    end
    b:SetText(m == "overview" and "Overview" or m.short)
    local icon = m == "overview" and ICON or m.icon
    b.icon:SetTexture(icon)
    b.icon[icon and "Show" or "Hide"](b.icon)
    local fs = b.Text or b:GetFontString()
    local pad = icon and 20 or 0 -- room for the icon, which sits just left of the text
    b.icon:ClearAllPoints()
    if fs then b.icon:SetPoint("RIGHT", fs, "LEFT", -4, 0) end
    b.selectedTextX, b.deselectedTextX = pad / 2, pad / 2 -- tab mixins re-center the text on select
    if tabTemplate then
      PanelTemplates_TabResize(b, 4 + pad)
    else
      b:SetWidth(math.max(80, (fs and fs:GetStringWidth() or 0) + 24 + pad))
    end
    if fs and not tabTemplate then -- a tab template places its own text (selected tabs sit lower)
      fs:ClearAllPoints()
      fs:SetPoint("CENTER", pad / 2, 0)
    end
    b:ClearAllPoints()
    if prev then b:SetPoint("LEFT", prev, "RIGHT", tabTemplate and -6 or 4, 0)
    else b:SetPoint("TOPLEFT", window, "TOPLEFT", 12, tabTemplate and -24 or -30) end
    b:SetScript("OnClick", function() SO.Select(Key(m)) end)
    b:Show()
    prev = b
  end
  for i = #tabs + 1, #tabButtons do tabButtons[i]:Hide() end
end

-- Shows a tab: "overview" or an addon's folder name. Unknown or unloaded ones fall back to Overview.
function SO.Select(key)
  if not window then return end
  local mod = "overview"
  for _, m in ipairs(tabs) do if Key(m) == key then mod = m end end
  Hide(shown)
  shown = nil
  if mod == "overview" then
    RefreshOverview()
    overview:Show()
    shown = overview
  elseif mod.demo then
    -- The demo never shows a real Options page: a note, and a button for that addon's own tour.
    missing.text:SetText(("In real play, this tab shows %s's own settings: the same page as Esc > Options > AddOns. " ..
      "The demo shows this note instead, so nothing can change."):format(mod.title))
    missing.open:SetText(mod.realLoaded and mod.cmd and ("Start %s's tour (%s demo)"):format(mod.short, mod.cmd)
      or ("Install %s for its tour"):format(mod.short))
    missing.open:SetScript("OnClick", function() if mod.realLoaded and mod.cmd then ns.Demo.HandOff(mod) end end)
    missing.open[mod.realLoaded and mod.cmd and "Enable" or "Disable"](missing.open)
    missing.open:Show()
    missing:Show()
    shown = missing
  elseif ns.pages[mod.title] and not ns.Refused("showing another addon's settings") then
    shown = ns.pages[mod.title]
    Borrow(shown)
  else
    missing.text:SetText(("%s is loaded, but it hasn't registered an Options page the hub can show. Update it, or open its own settings."):format(mod.title))
    missing.open:SetText("Open " .. mod.short .. " settings")
    missing.open:SetScript("OnClick", function() if mod.open then mod.open() end end)
    missing.open:Enable()
    missing.open[mod.open and "Show" or "Hide"](missing.open)
    missing:Show()
    shown = missing
  end
  lastKey = Key(mod)
  for i, m in ipairs(tabs) do
    local b = tabButtons[i]
    if tabTemplate then
      if m == mod then PanelTemplates_SelectTab(b) else PanelTemplates_DeselectTab(b) end
    elseif m == mod then b:LockHighlight() else b:UnlockHighlight() end
  end
  scroll:SetVerticalScroll(0)
  Fit(shown)
end

-- Re-sorts the tabs (after the order changes) and stays on the same tab.
function SO.Refresh()
  if not window or not window:IsShown() then return end
  LayoutTabs()
  SO.Select(lastKey)
end

---------------------------------------------------------------------------------------------------
-- Window

local function CreateWindow()
  window = CreateFrame("Frame", "StandingOrdersFrame", UIParent, "BasicFrameTemplateWithInset")
  window:SetSize(W, H)
  window:SetPoint("CENTER")
  window:SetFrameStrata("DIALOG")
  window:SetClampedToScreen(true)
  window:SetMovable(true)
  window:EnableMouse(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  window:Hide()
  tinsert(UISpecialFrames, "StandingOrdersFrame") -- Esc closes it
  local title = window.TitleText or Label(window, "", "GameFontHighlight")
  if not window.TitleText then title:SetPoint("TOP", 0, -5) end
  title:SetText(ns.NAME)
  Icon(window, 16):SetPoint("RIGHT", title, "LEFT", -4, 0)
  ns.Marker(window, "TOPRIGHT", -36, -32)

  scroll =CreateFrame("ScrollFrame", "StandingOrdersScroll", window, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 16, -64)
  scroll:SetPoint("BOTTOMRIGHT", -32, 12)
  holder = CreateFrame("Frame", nil, scroll)
  holder:SetSize(W - 48, H - 76)
  scroll:SetScrollChild(holder)
  CreateOverview()
  CreateMissing()
  overview:SetAllPoints(holder)
  missing:SetAllPoints(holder)
  overview:Hide()
  missing:Hide()

  window:SetScript("OnShow", function()
    ns.UpdateMarkers()
    LayoutTabs()
    SO.Select(lastKey)
  end)
  window:SetScript("OnHide", function()
    Hide(shown)
    shown = nil
  end)
end

-- Opens the window, on a tab if given ("overview" or a folder name); toggles when none is given.
function SO.Open(key)
  if not window then CreateWindow() end
  if key then lastKey = key end
  if window:IsShown() then
    if key then SO.Select(key) else window:Hide() end
  else
    window:Show()
  end
end

---------------------------------------------------------------------------------------------------
-- Esc > Options > AddOns > Standing Orders: points to the window.

local function CreatePanel()
  local panel = CreateFrame("Frame")
  panel.name = ns.NAME
  local icon = Heading(panel, ns.NAME, 16, -16)
  local note = Label(panel, "One window for every Standing Orders addon: which are installed, their versions, " ..
    "and a tab with each one's settings. Type /so to open it.")
  note:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -8)
  note:SetWidth(560)
  local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  open:SetSize(200, 24)
  open:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -12)
  open:SetText("Open " .. ns.NAME)
  ns.Marker(panel, "TOPRIGHT", -16, -16)
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then HideUIPanel(InterfaceOptionsFrame) end
    SO.Open("overview")
  end)
  if Settings and Settings.RegisterCanvasLayoutCategory then
    Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, panel.name))
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
  end
end

function ns.OnLogin()
  CreatePanel()
end

---------------------------------------------------------------------------------------------------
-- Slash commands

local function Help()
  ns.Print("Commands:")
  print("  /so - open or close the window")
  print("  /so settings (or options) - the hub's settings (tab order, chat logging), on the Overview tab")
  print("  /so status - which Standing Orders addons are installed, and their versions")
  print("  /so log off|basic|verbose - how much the hub says in chat (now: " .. ns.ChatLevel() .. ")")
  print("  /so demo - a two-minute tour of the hub, with made-up addons (next, back, off)")
  print("  /so whatsnew - what's new in this version")
  for _, m in ipairs(SO.Mods()) do
    print(("  /so %s - open the %s tab%s"):format(m.short:lower(), m.short, m.loaded and "" or " (not loaded)"))
  end
end

-- Words that open the hub's settings. Its only setting, the tab order, is on the Overview tab.
local SETTINGS_WORDS = { settings = true, options = true, overview = true }

-- Two more ways to open the window besides /so and the Options page: a key binding (Bindings.xml) and the
-- AddOns compartment button on clients that have one (the TOC's AddonCompartmentFunc names this function).
BINDING_HEADER_STANDINGORDERS = ns.NAME
BINDING_NAME_STANDINGORDERS_TOGGLE = "Open or close Standing Orders"
function StandingOrders_OnAddonCompartmentClick() SO.Open() end

SLASH_STANDINGORDERS1 = "/so"
SLASH_STANDINGORDERS2 = "/standingorders"
SlashCmdList.STANDINGORDERS = function(msg)
  local cmd = (msg or ""):lower():match("^%s*(.-)%s*$")
  if cmd == "" then return SO.Open() end
  if cmd == "help" or cmd == "?" then return Help() end
  if cmd == "status" then return SO.Status() end
  local word, level = cmd:match("^(%S+)%s*(.-)$")
  if word == "demo" then return ns.Demo.Command(level) end
  if cmd == "whatsnew" or cmd == "new" then return ns.WhatsNewShow(true) end
  if word == "log" then
    if level == "" then return ns.Print("Chat logging: %s.", ns.ChatLevel()) end
    if not ns.SetChatLevel(level) then return ns.Print("Chat logging is off, basic or verbose: /so log basic.") end
    ns.Print("Chat logging: %s.", level)
    return SO.Refresh()
  end
  if SETTINGS_WORDS[cmd] then return SO.Open("overview") end
  for _, m in ipairs(SO.Mods()) do
    if cmd == m.short:lower() or cmd == m.folder:lower() then
      if not m.loaded then return ns.Print("%s isn't loaded (%s).", m.title, ns.StatusText(m)) end
      return SO.Open(m.folder)
    end
  end
  ns.Print("Unknown command '%s': /so help lists them.", cmd)
end
