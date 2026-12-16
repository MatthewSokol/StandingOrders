-- The Welcome and What's new popups (wow-mod-dev whats-new.md). Once per version, after login settles and
-- never in combat: Welcome on a fresh install, What's new after an upgrade that brought highlights.
-- StandingOrdersDB.lastSeenVersion (account-wide) is written when the popup closes, or at once when
-- there's nothing to show. /so whatsnew shows it again.
local ADDON, ns = ...

-- Highlights, newest first: at most three short lines per version, from CHANGELOG.md's Added/Changed bold
-- leads. A fix-only patch adds none.
ns.WhatsNew = {
  { v = "1.1.0",
    "A two-minute tour of the hub with made-up addons: type /so demo.",
    "This popup: what's new after each update, again any time with /so whatsnew.",
    "A key to open the hub: Key Bindings, AddOns, Standing Orders." },
}
local MAX_LINES = 8

-- "1.2.0" from "v1.2.0", "candidate/v1.2.0-3-gabc1234", "1.2.0-beta1"; nil for "dev" and the like.
function ns.CoreVersion(v)
  return type(v) == "string" and v:gsub("^candidate/", ""):match("^v?(%d+%.%d+%.%d+)") or nil
end
-- -1, 0 or 1, comparing X.Y.Z strings by number.
function ns.CompareVersions(a, b)
  local x, y = { a:match("^(%d+)%.(%d+)%.(%d+)$") }, { b:match("^(%d+)%.(%d+)%.(%d+)$") }
  for i = 1, 3 do
    local p, q = tonumber(x[i]), tonumber(y[i])
    if p ~= q then return p < q and -1 or 1 end
  end
  return 0
end

-- The version the popup is for. A dev build (git describe, before its version is tagged) counts as the newest
-- highlighted version when that's ahead of its tag, so a dev install shows the popup once, not on every reload.
function ns.RunningVersion()
  local core = ns.CoreVersion(ns.Version(ADDON))
  local newest = ns.WhatsNew[1] and ns.WhatsNew[1].v
  if newest and ns.IsDevBuild() and (not core or ns.CompareVersions(newest, core) > 0) then return newest end
  return core
end

-- The title's version (whats-new.md section 4): the running X.Y.Z, or the newest entry shown when that's newer.
-- A dev build's X.Y.Z is its last tag (1.0.0) while it shows the coming version's lines (1.1.0); a release, a
-- fix-only patch included, keeps its own number.
function ns.WhatsNewTitleVersion(lines)
  local version = ns.CoreVersion(ns.Version(ADDON))
  local newest = lines and lines[1] and lines[1].v
  if newest and (not version or ns.CompareVersions(newest, version) > 0) then version = newest end
  return version or ns.ShortVersion(ns.Version(ADDON))
end

-- The Overview heading's version. A release shows its own (1.1.0). A dev build shows the version it's heading for,
-- the same one What's new announces ("1.1.0 dev", not its last tag "1.0.0 dev"); in the dev-only screenshot mode
-- just "1.1.0", so listing shots match the release.
function ns.HeadingVersion()
  local short = ns.ShortVersion(ns.Version(ADDON))
  if not ns.IsDevBuild() then return short end
  local running = ns.RunningVersion()
  if not running then return short end
  if ns.demo and ns.demo.shots then return running end
  return running .. " dev"
end

-- The highlight lines for versions after `since` (nil: all) up to `upto`, newest first, capped.
function ns.WhatsNewLines(since, upto)
  local lines, more = {}, false
  for _, e in ipairs(ns.WhatsNew) do
    if (not since or ns.CompareVersions(e.v, since) > 0) and (not upto or ns.CompareVersions(e.v, upto) <= 0) then
      for _, l in ipairs(e) do
        if #lines < MAX_LINES then lines[#lines + 1] = { v = e.v, text = l } else more = true end
      end
    end
  end
  return lines, more
end

---------------------------------------------------------------------------------------------------
-- The popup

local popup, pending -- pending: the version this popup saves as seen when it closes (nil for /so whatsnew)
local function CreatePopup()
  popup = CreateFrame("Frame", "StandingOrdersWhatsNew", UIParent, "BasicFrameTemplateWithInset")
  popup:SetSize(440, 230)
  popup:SetPoint("CENTER", 0, 120)
  popup:SetFrameStrata("DIALOG")
  popup:SetClampedToScreen(true)
  popup:SetMovable(true)
  popup:EnableMouse(true)
  popup:RegisterForDrag("LeftButton")
  popup:SetScript("OnDragStart", popup.StartMoving)
  popup:SetScript("OnDragStop", popup.StopMovingOrSizing)
  tinsert(UISpecialFrames, "StandingOrdersWhatsNew") -- Esc closes it
  local title = popup.TitleText or popup:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  if not popup.TitleText then title:SetPoint("TOP", 0, -5) end
  popup.title = title
  local icon = popup:CreateTexture(nil, "ARTWORK")
  icon:SetTexture("Interface\\AddOns\\StandingOrders\\Icon")
  icon:SetSize(32, 32)
  icon:SetPoint("TOPLEFT", 16, -32)
  popup.heading = popup:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  popup.heading:SetPoint("LEFT", icon, "RIGHT", 8, 0)
  popup.body = popup:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  popup.body:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -10)
  popup.body:SetWidth(400)
  popup.body:SetJustifyH("LEFT")
  popup.body:SetJustifyV("TOP")
  local function Button(text, x, onClick)
    local b = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate")
    b:SetSize(120, 24)
    b:SetPoint("BOTTOM", x, 14)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
  end
  popup.tour = Button("Take the tour", -66, function() popup:Hide(); ns.Demo.Start() end)
  popup.close = Button("Close", 66, function() popup:Hide() end)
  popup:SetScript("OnHide", function()
    if pending then ns.RealDB().lastSeenVersion = pending; pending = nil end
  end)
end

-- kind: "welcome" or "whatsnew". version: the one being shown (saved on close), or nil for /so whatsnew.
local function Show(kind, lines, more, version)
  if not popup then CreatePopup() end
  if version or not popup:IsShown() then pending = version end -- /so whatsnew over the login popup keeps its save

  popup.title:SetText(("%s %s"):format(ns.NAME, ns.WhatsNewTitleVersion(lines) or ns.RunningVersion() or ""))
  if kind == "welcome" then
    popup.heading:SetText("Welcome to " .. ns.NAME)
    popup.body:SetText("One window for all your Standing Orders addons: which are installed, their versions, " ..
      "and each one's settings on its own tab.\n\nType /so to open it, or take the two-minute tour.")
  else
    popup.heading:SetText("What's new")
    local text, last = {}, nil
    for _, l in ipairs(lines) do
      if l.v ~= last then text[#text + 1] = (last and "\n" or "") .. "|cffffd100" .. l.v .. "|r"; last = l.v end
      text[#text + 1] = "- " .. l.text
    end
    if more then text[#text + 1] = "...and more: see the changelog." end
    popup.body:SetText(table.concat(text, "\n"))
  end
  popup:Show()
end
ns.WhatsNewPopup = function() return popup end -- for the smoke test

-- forced: /so whatsnew (always shows the current highlights, saves nothing new).
function ns.WhatsNewShow(forced)
  local running = ns.RunningVersion()
  if forced then
    local lines, more = ns.WhatsNewLines(nil, running)
    if #lines == 0 then return Show("welcome", nil, nil, nil) end
    return Show("whatsnew", lines, more, nil)
  end
  local db = ns.RealDB()
  if not running or not db or ns.demo then return end
  if popup and popup:IsShown() then return end
  local last = db.lastSeenVersion
  if last and ns.CompareVersions(last, running) >= 0 then return end
  if ns.freshInstall and not last then return Show("welcome", nil, nil, running) end
  local lines, more = ns.WhatsNewLines(last, running)
  if #lines == 0 then db.lastSeenVersion = running; return end
  Show("whatsnew", lines, more, running)
end

-- Once after login settles, and out of combat.
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_ENTERING_WORLD" then
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    local function Try()
      if InCombatLockdown and InCombatLockdown() then return self:RegisterEvent("PLAYER_REGEN_ENABLED") end
      ns.WhatsNewShow(false)
    end
    if C_Timer and C_Timer.After then C_Timer.After(4, Try) else Try() end
  elseif event == "PLAYER_REGEN_ENABLED" then
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    ns.WhatsNewShow(false)
  end
end)
