# Standing Orders

WoW **Forever** addon (interface 16001): the hub of the Standing Orders suite. The addon lives in `StandingOrders/`; `README.md` documents it. It shows which suite addons are installed (Custodian, Vendor and Mail: folders `StandingOrders_<Name>`, with the old StandingOrders_Quartermaster, Faves, SellAll and MailAll folders still accepted; plus any addon titled "Standing Orders: X") with versions, and gives each loaded one a tab with its own Options page.

## Workflow after every edit (always, without being asked)

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill. wow-mod-dev covers the rest (branch + PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs.

1. **Check:** `node tools/run.js` must end with **GREEN** (Lua balance, every .lua in the TOC, and `tools/smoke.lua` with stubbed WoW API; `cd tools && npm install` once).
2. **Install:** `powershell -ExecutionPolicy Bypass -File ./install.ps1`, then verify with `node ~/.claude/skills/wow-mod-dev/scripts/install.js StandingOrders --verify --flavor _forever_`.
3. **How to test:** mention `/so` and `/so status`.

## Notes

- The hub never changes the other addons. It finds their Options pages with post-hooks (`hooksecurefunc`) on `Settings.RegisterCanvasLayoutCategory` / `InterfaceOptions_AddCategory`, borrows a page (reparents it into the window) only while its tab is shown, and gives it back on tab change or close, unless Esc > Options has taken it meanwhile.
- The other addons register their pages at PLAYER_LOGIN, after this addon's files have run, so the hooks are in place. A page registered before the hub loads won't be found: that tab then offers the addon's own settings button.
- "Recently updated" = when the hub first saw an addon's current version (`StandingOrdersDB.seen`), since addons carry no release date.

Releasing: see `RELEASING.md`. Every candidate ships as a CurseForge Beta from a pushed plain `vX.Y.Z` tag on main (`.github/workflows/release.yml`); `promote.yml` turns that Beta into a Release on the user's go-ahead. The addon's names for all release tooling are in `tools/addon.json`.


## Demo

`/so demo` (Demo.lua): a made-up suite through `SO.Mods` and an in-memory settings copy through `ns.DB()`, so nothing is saved. Each addon's tab shows a note and a button for that addon's own tour (`/soc demo`, `/sov demo`, `/som demo`) instead of its real Options page; `ns.Refused` (UI.lua) guards everything that reaches another addon. `/so demo shots` (DemoShots.lua, dev only, never packaged) hides the DEMO marker.

| Step | What it shows | Screenshot |
| --- | --- | --- |
| `overview` | Custodian and Vendor loaded, Mail disabled, versions and dates | overview.png |
| `tabs` | Custodian's tab, with the hand-off to its own tour | none |
| `order` | Recently updated first: Vendor's tab moves first | none |
| `logging` | The Chat logging dropdown | chat-logging.png |
| `finish` | How to start for real, and the addons' own tours | none |
| real play: `/so custodian` | Custodian's real Options page in its tab (names hidden) | custodian-tab.png |
| real play: `/so vendor` | Vendor's real Options page in its tab (names hidden) | vendor-tab.png |

Welcome and What's new: `WhatsNew.lua` (highlights newest first; `node tools/run.js` checks each version has a CHANGELOG entry). Add a version's lines when its candidate is made.
