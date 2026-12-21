-- Reports to LagLens (optional): what the hub does that can cost time, and its state at each snapshot.
-- Every helper does nothing without LagLens, or with an older one. No player names or chat text, ever.
local ADDON, ns = ...
local LL = LagLens -- nil without LagLens (## OptionalDeps loads it first when it's there)
local now = GetTimePreciseSec

-- Work, counted where it happens.
function ns.LagCount(key, n) if LL and LL.Count then LL.Count(ADDON, key, n) end end

-- The suite scan (SO.Mods): every installed addon is read once per scan. The slowest scan of the
-- last minute stays readable, with its age, and reading it never changes it: a sliding-window
-- maximum, scans oldest first, each slower than the next (exact, with no cap).
local scan = { addons = 0, members = 0, loaded = 0, ms = {}, at = {} }
ns.lagScan = scan -- for the smoke test

function ns.ScanStart() return now and now() or nil end

function ns.ScanDone(t0, addons, members, loaded)
  scan.addons, scan.members, scan.loaded = addons, members, loaded
  ns.LagCount("scan", 1)
  if not (t0 and now and GetTime) then return end
  local ms, t = (now() - t0) * 1000, GetTime()
  local m, a = scan.ms, scan.at
  while #m > 0 and m[#m] <= ms do m[#m], a[#a] = nil, nil end -- outranked by a later scan as slow or slower
  m[#m + 1], a[#a + 1] = ms, t
  while t - a[1] > 60 do table.remove(m, 1); table.remove(a, 1) end -- the newest always stays
end

local function TabKind(window)
  if not (window and window:IsShown() and ns.ShownPage) then return "none" end
  local page = ns.ShownPage()
  if page == "overview" then return "overview" end
  return page and "addon" or "none"
end

-- State, read at snapshots and by /laglens api: only what the hub already keeps.
function ns.LagState()
  local pages = 0
  for _ in pairs(ns.pages or {}) do pages = pages + 1 end
  local window = StandingOrdersFrame
  -- The first kept scan of the last minute is its slowest; with none that recent, the newest, with its age.
  local m, a, i, tNow = scan.ms, scan.at, 1, GetTime and GetTime()
  while tNow and i < #a and tNow - a[i] > 60 do i = i + 1 end
  return {
    addons = scan.addons,                 -- installed addons read by the last scan
    members = scan.members,               -- Standing Orders addons in the last scan
    loaded = scan.loaded,                 -- of those, loaded
    pages = pages,                        -- Options pages the hub found to show in tabs
    scanWorstMs = m[i] and math.floor(m[i] * 100 + 0.5) / 100 or 0,
    scanWorstAge = (tNow and a[i]) and math.floor(tNow - a[i]) or -1,
    window = window and window:IsShown() or false,
    tab = TabKind(window),                -- "overview", "addon" (a borrowed page) or "none"
    demo = ns.demo and true or false,
  }
end

if LL and LL.Provide then LL.Provide(ADDON, function() return ns.LagState() end) end
