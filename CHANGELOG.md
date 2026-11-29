# Changelog

All notable changes to Standing Orders. Format: `## [version] - date`, then `### Added / Changed / Fixed / Removed`. Changes go under `## [Unreleased]` until they're merged, when they get their own version.

## [Unreleased]

### Changed

- **Real tabs:** the window's tabs are the game's own tabs, with the open one raised, instead of buttons.
- **Cleaner versions:** the Overview and header show `1.2.0`, `0.1.0-beta1`, or `1.2.0 dev` for an in-between build, instead of the raw git description. `/so status` shows the raw version after the short one.

## [0.1.0] - 2026-11-29

First release.

### Added

- **Standing Orders window** (`/so`, or Esc > Options > AddOns > Standing Orders): an Overview of every Standing Orders addon (Custodian, Vendor, Mail, and any other addon titled "Standing Orders: ..."), installed or not, loaded or disabled, with its version, when you got that version, and the hub's own version.
- **One tab per loaded addon** with that addon's own settings page. Tabs sort A-Z or most recently updated first, picked on the Overview.
- **Each addon's icon** on its Overview row and its tab, and the hub's own icon (a sealed scroll of orders with a key, a coin and a letter) in the AddOns list, the window and the Options page.
- **Slash commands:** `/so` (or `/standingorders`) opens or closes the window; `/so settings` or `/so options` opens the hub's settings on the Overview tab; `/so custodian`, `/so vendor` and `/so mail` open that addon's tab; `/so status` lists the addons and versions in chat.
- **Chat logging:** `/so log off|basic|verbose` and a Chat logging dropdown on the Overview tab set how much the hub says in chat. Basic notes when a Standing Orders addon was updated; verbose adds which Options pages it found. A fresh install starts at off, and a level you choose is never reset. Command replies always show.
- Works with the addons' older folder names too (Faves, SellAll, MailAll, StandingOrders_Quartermaster).
