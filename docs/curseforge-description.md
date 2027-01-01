<!-- Generated from README.md by tools/cf-description.js: paste everything below this line into CurseForge
     (project 1806459, Description, Markdown). Regenerate after a README change; don't edit by hand. -->

One window for all your Standing Orders addons in **WoW Forever**: see which ones are installed and their versions, and change each one's settings from its own tab. Type `/so` to open it.

Standing Orders is a set of small addons that each work on their own. This hub gathers them in one place and changes nothing in them.

| Addon | What it does | Command |
| --- | --- | --- |
| [Standing Orders: Custodian](https://www.curseforge.com/projects/1806484) | Mark items Junk, Mail, Locked or Always on me, so they're never sold, destroyed or mailed by accident | `/soc` |
| [Standing Orders: Vendor](https://www.curseforge.com/wow/addons/standing-orders-vendor) | Sell junk, or everything up to a quality you pick, with one click at any vendor | `/sov` |
| [Standing Orders: Mail](https://www.curseforge.com/wow/addons/standing-orders-mail) | Mail the items you pick to your bank alt from any mailbox | `/som` |

![Every Standing Orders addon in one list: loaded or not, its version, and when you got it.](https://media.forgecdn.net/attachments/2438/734/01-overview-png.png)

## What makes Standing Orders different

- **One set of marks for selling and mailing:** mark an item once in Custodian. Vendor sells what you marked Junk, Mail sends what you marked Mail, and both skip what you protected.
- **Every member in one window:** which Standing Orders addons you have, their versions and the day you got each, with any one's settings a tab away.
- **The real settings, not a copy:** each tab is the addon's own Options page, so a change made here is the same change as in Esc > Options.
- **Small pieces, nothing forced:** each addon works on its own, and the hub changes nothing in them. Install only the ones you want.

## Features

- **Overview:** every Standing Orders addon, installed or not, enabled or disabled, with its version and when you got that version. The hub's own version is in the header.
- **One tab per addon** you have loaded, with the same settings as its page in Esc > Options > AddOns.
- **Tab order you pick:** A-Z, or most recently updated first.
- **Chat logging you pick:** off, basic or verbose, for the hub's own messages. It starts at off.
- **Each addon's icon** on its row and tab.
- **Nothing to set up:** install it next to the others and type `/so`.
- **A two-minute tour** (`/so demo`) with made-up addons, and a short What's new after each update.

## Screenshots

![The two-minute tour: made-up addons in the real window, with a panel that steps you through.](https://media.forgecdn.net/attachments/2438/735/02-tour-png.png)
*The two-minute tour: made-up addons in the real window, with a panel that steps you through.*

![The tour, step by step (Back, Next, End tour).](https://media.forgecdn.net/attachments/2438/736/03-tour-gif.gif)
*The tour, step by step (Back, Next, End tour).*

![Each addon gets its own tab with its full settings, the same as in Esc > Options.](https://media.forgecdn.net/attachments/2438/737/04-custodian-tab-png.png)
*Each addon gets its own tab with its full settings, the same as in Esc > Options.*

![Switch tabs to change another addon, like what Vendor sells, without leaving the window.](https://media.forgecdn.net/attachments/2438/739/05-vendor-tab-png.png)
*Switch tabs to change another addon, like what Vendor sells, without leaving the window.*

## How to use it

New here? Type `/so demo` for a two-minute tour of every feature.

- `/so` opens or closes the window. Esc closes it too. It's also under Esc > Options > AddOns > Standing Orders.
- `/so settings` (or `/so options`) opens the hub's own settings on the Overview tab.
- `/so custodian`, `/so vendor` or `/so mail` opens that addon's tab directly.
- `/so status` lists the addons and their versions in chat.
- `/so log off`, `/so log basic` or `/so log verbose` sets how much the hub says in chat; `/so log` shows the current level.
- `/so demo` starts the tour (`/so demo next`, `back`, `off`); `/so whatsnew` shows what's new in this version.

## Game versions

WoW Forever.

<!-- feature-status:start -->
## Feature status

### Released

- **LagLens reports:** with LagLens installed, the hub reports its addon scans and the Options pages it shows in tabs, plus its state (how many addons it read, its slowest scan of the last minute, which tab is open), so a lag snapshot shows what the hub was doing. It does nothing without LagLens.
- **A two-minute tour of the hub** (`/so demo`): made-up addons in the real window, marked DEMO, one step per feature with Back, Next and End tour. Nothing is saved, and no addon's settings can change during it; each addon's tab offers that addon's own tour. `/so demo next`, `back`, `off`, or a step's name.
- **Welcome and What's new popups:** a welcome on a fresh install and the highlights after an update, once per version, each with a Take the tour button. `/so whatsnew` shows it again.
- **Key binding:** Esc > Options > Key Bindings > Standing Orders has "Open or close Standing Orders". The hub is also in the AddOns compartment button on clients that have one.
- **Standing Orders window** (`/so`, or Esc > Options > AddOns > Standing Orders): an Overview of every Standing Orders addon (Custodian, Vendor, Mail, and any other addon titled "Standing Orders: ..."), installed or not, loaded or disabled, with its version (short, like `1.2.0` or `1.2.0 dev`; `/so status` adds the full one), when you got that version, and the hub's own version.
- **One tab per loaded addon** (the game's own tabs) with that addon's own settings page. Tabs sort A-Z or most recently updated first, picked on the Overview.
- **Each addon's icon** on its Overview row and its tab, and the hub's own icon (a sealed scroll of orders with a key, a coin and a letter) in the AddOns list, the window and the Options page.
- **Slash commands:** `/so` (or `/standingorders`) opens or closes the window; `/so settings` or `/so options` opens the hub's settings on the Overview tab; `/so custodian`, `/so vendor` and `/so mail` open that addon's tab; `/so status` lists the addons and versions in chat.
- **Chat logging:** `/so log off|basic|verbose` and a Chat logging dropdown on the Overview tab set how much the hub says in chat. Basic notes when a Standing Orders addon was updated; verbose adds which Options pages it found. A fresh install starts at off, and a level you choose is never reset. Command replies always show.
- **Older folder names:** works with the addons' earlier folders too (Faves, SellAll, MailAll, StandingOrders_Quartermaster).

<!-- feature-status:end -->

## Support

Bugs and ideas: the comments on [CurseForge](https://www.curseforge.com/wow/addons/standing-orders).

## License

MIT.
