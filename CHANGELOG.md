# Changelog

All notable changes to Standing Orders. Format: `## [version] - date`, then `### Added / Changed / Fixed / Removed`. Changes go under `## [Unreleased]` until they're merged, when they get their own version.

## [Unreleased]

### Added

- **Chat logging:** `/so log off|basic|verbose` and a Chat logging dropdown on the Overview tab set how much the hub says in chat. Basic notes when a Standing Orders addon was updated; verbose adds which Options pages it found. A fresh install starts at off, and a level you choose is never reset; a dev install that already showed basic keeps it. Command replies always show.

### Fixed

- **Custodian** (formerly Quartermaster) shows as one row and tab named Custodian, instead of "Quartermaster: not installed" plus an extra Custodian row. `/so custodian` opens its tab; older installs under the Quartermaster or Faves folders still work.

### Added

- **`/so settings` and `/so options`** (and `/standingorders settings`/`options`) open the hub's settings: the tab order, on the Overview tab.

## [0.3.0] - 2026-11-15

### Added

- **Addon icons:** each addon's own icon (its TOC `IconTexture`) shows on its Overview row and its tab; the Overview tab shows the hub icon.

## [0.2.0] - 2026-11-15

### Added

- **Icon:** a sealed scroll of orders with a key, a coin and a letter, shown in the AddOns list, the window title, the Overview and the Options page.

### Changed

- **Suite renamed inside:** Command is now Standing Orders: Quartermaster (`/so quartermaster`). The hub finds Quartermaster, Vendor and Mail under their new `StandingOrders_<Name>` folders and still under the old Faves, SellAll and MailAll ones.

## [0.1.0] - 2026-11-14

### Added

- **Standing Orders window** (`/so`, or Esc > Options > AddOns > Standing Orders): an Overview of every Standing Orders addon, installed or not, loaded or disabled, with its version and the hub's own.
- **One tab per loaded addon** with that addon's own settings page; tabs sorted A-Z or most recently updated first, picked on the Overview.
- `/so status` in chat; `/so command`, `/so vendor`, `/so mail` open a tab directly.

