# Changelog

All notable changes to Standing Orders. Format: `## [version] - date`, then `### Added / Changed / Fixed / Removed`. Changes go under `## [Unreleased]` until they're merged, when they get their own version.

## [Unreleased]

## [1.1.1] - 2027-01-01

### Added

- **LagLens reports:** with LagLens installed, the hub reports its addon scans and the Options pages it shows in tabs, plus its state (how many addons it read, its slowest scan of the last minute, which tab is open), so a lag snapshot shows what the hub was doing. It does nothing without LagLens.

### Known issues

- Not yet confirmed over several days of play: that the LagLens reports never show up in LagLens's own slow-frame snapshots. So far the hub's slowest scan is about 3.5 ms.

## [1.1.0] - 2026-12-19

### Fixed

- **Chat logging starts at off on a fresh install,** dev builds included. Only an install that already had saved settings keeps the basic it showed before.

### Changed

- **Tab order:** A-Z and Recently updated first are now radio buttons, since you pick one or the other. Your saved choice stays.
- **`/so help`** (or `/so ?`) lists the commands. A word `/so` doesn't know now prints one line pointing to `/so help`, instead of the whole list.

### Added

- **A two-minute tour of the hub** (`/so demo`): made-up addons in the real window, marked DEMO, one step per feature with Back, Next and End tour. Nothing is saved, and no addon's settings can change during it; each addon's tab offers that addon's own tour. `/so demo next`, `back`, `off`, or a step's name.
- **Welcome and What's new popups:** a welcome on a fresh install and the highlights after an update, once per version, each with a Take the tour button. `/so whatsnew` shows it again.
- **Key binding:** Esc > Options > Key Bindings > Standing Orders has "Open or close Standing Orders". The hub is also in the AddOns compartment button on clients that have one.

### Known issues

Not yet confirmed in a release test (they pass the automated checks, but their in-game checklist rows aren't ticked):

- Clean install and upgrade from 1.0.0 (settings, tab order and "Version since" dates kept).
- The two-minute tour (`/so demo`), its DEMO marker, and your real settings unchanged after it.
- The What's new popup once after login, and each addon tab's "Start ... tour" button.
- Tab order radio buttons, `/so help` and the unknown-command line.
- The key binding and the AddOns compartment entry.
- Each addon tab gives its page back to Esc > Options; chat logging level kept after updates.

## [1.0.0] - 2026-12-10

First full release: the same addon as the 0.1.0 Beta, promoted after seven days in Beta with no errors and no bug reports.

### Known issues

Not yet confirmed in a release test (they worked in the Beta, but their checklist rows aren't ticked):

- Chat logging: a level you save stays after updates.
- The Overview lists Custodian once, with no "Quartermaster" row.
- The Chat logging dropdown keeps your pick after /reload.
- The window's tabs look like the game's own tabs.
- Short versions on the Overview (`1.2.0`, `1.2.0 dev`).

## [0.1.0] - 2026-11-29

First release.

### Added

- **Standing Orders window** (`/so`, or Esc > Options > AddOns > Standing Orders): an Overview of every Standing Orders addon (Custodian, Vendor, Mail, and any other addon titled "Standing Orders: ..."), installed or not, loaded or disabled, with its version (short, like `1.2.0` or `1.2.0 dev`; `/so status` adds the full one), when you got that version, and the hub's own version.
- **One tab per loaded addon** (the game's own tabs) with that addon's own settings page. Tabs sort A-Z or most recently updated first, picked on the Overview.
- **Each addon's icon** on its Overview row and its tab, and the hub's own icon (a sealed scroll of orders with a key, a coin and a letter) in the AddOns list, the window and the Options page.
- **Slash commands:** `/so` (or `/standingorders`) opens or closes the window; `/so settings` or `/so options` opens the hub's settings on the Overview tab; `/so custodian`, `/so vendor` and `/so mail` open that addon's tab; `/so status` lists the addons and versions in chat.
- **Chat logging:** `/so log off|basic|verbose` and a Chat logging dropdown on the Overview tab set how much the hub says in chat. Basic notes when a Standing Orders addon was updated; verbose adds which Options pages it found. A fresh install starts at off, and a level you choose is never reset. Command replies always show.
- **Older folder names:** works with the addons' earlier folders too (Faves, SellAll, MailAll, StandingOrders_Quartermaster).
