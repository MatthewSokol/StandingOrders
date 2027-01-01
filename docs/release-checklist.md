# Next release checklist

Standing list of everything the next release needs tested in game. Each unit of work adds its own group under 2 when it starts. Rows: **auto validated** = proven by `node tools/run.js` (smoke test); otherwise you check it in game.

Every row has a tier:
- **[beta]** (about 5): the minimum for shipping a candidate as a CurseForge Beta: clean install, upgrade from the last release, the core feature, the newest feature, and screenshots if the change shows in them. None needs another player.
- **[release]** (3 to 8): the minimum for promoting that Beta to Release: the new features' main rows (and every upgrade row when a major changes saved data), with no open problem and a few days in Beta without a new bug.
- **[backlog]**: everything else. It never blocks; a failure becomes a fix and the next Beta.

Feature ideas aren't test rows: they live in [BACKLOG.md](../BACKLOG.md).

## 1 Smoke (every release)

- 1.1 [backlog] [P2] `/so` opens and closes the window; Esc closes it.
- 1.2 [backlog] [P3] `/so status` lists every Standing Orders addon with its version.
- 1.3 [backlog] [P3] `/so settings` and `/so options` both open the settings (Overview tab, with the tab order). Also auto validated.
- 1.4 [backlog] [P2] Each loaded addon's tab shows its settings; switching tabs and closing the window give each page back to Esc > Options.
- 1.5 [backlog] [P2] Chat logging: a fresh install starts at Off; your saved Basic or Verbose stays after updates. `/so log basic` and the Overview dropdown change it, and it stays after /reload. Level logic also auto validated.
- 1.6 [backlog] [P4] Listing: every bullet in "What makes Standing Orders different" is still true for this release (README and the CurseForge description).
- 1.7 [backlog] [P3] Bare command and help (sm-help): `/so` opens the window; `/so help` and `/so ?` list every command; `/so foo` prints one "Unknown command" line. Also auto validated.
- 1.8 [backlog] [P3] Ways to open the window: `/so`, the Open button on its Options page, its key binding, and the AddOns compartment button where the client has one.
- 1.9 [backlog] [P2] Clean install: with no StandingOrders saved data, the hub loads, `/so` opens the Overview, and chat logging is Off.
- 1.10 [backlog] [P2] Upgrade from the last release (the last Beta until the first Release): install over it; tab order, chat logging and "Version since" dates are kept.

## 2 Changes since the last release

### 2.1 CurseForge project ID (PR #7)

- 2.1.1 [backlog] [P4] The addon still loads after a full restart (TOC change only).

### 2.2 `settings` and `options` words

- 2.2.1 [backlog] [P3] `/so settings` opens the window on the Overview tab. Also auto validated.
- 2.2.2 [backlog] [P3] `/so options` does the same. Also auto validated.
- 2.2.3 [backlog] [P3] `/standingorders settings` and `/standingorders options` do the same.
- 2.2.4 [backlog] [P3] With another addon's tab open, `/so settings` switches to the Overview tab.
- 2.2.5 [backlog] [P3] `/so help` names `/so settings`; `/so overview` still works.

### 2.3 Custodian rename

- 2.3.1 [backlog] [P3] The Overview lists Custodian once, as installed and loaded, with its icon and version; no "Quartermaster" row.
- 2.3.2 [backlog] [P3] `/so custodian` opens Custodian's tab with its settings. Also auto validated.
- 2.3.3 [backlog] [P3] The Open button on Custodian's row opens its settings.

### 2.4 Chat logging

- 2.4.1 [backlog] [P3] `/so log` says the current level: your saved one, or basic if this dev install had none saved (one-time upgrade). Also auto validated.
- 2.4.2 [backlog] [P3] `/so log off`, then `/so log verbose`: each says the new level; the Overview's Chat logging dropdown follows. Also auto validated.
- 2.4.3 [backlog] [P3] Pick Basic in the Overview dropdown (it offers Off, Basic, Verbose on this dev install): it sticks after /reload.
- 2.4.4 [backlog] [P4] At verbose, a /reload prints which Options pages the hub found.
- 2.4.5 [backlog] [P3] `/so status` and `/so help` still print at off.

### 2.5 Tabs and versions

- 2.5.1 [backlog] [P3] The tabs look like the game's own tabs (like the Macro window's), the open one raised; each shows its icon left of its name, and none overlaps the content. Selection also auto validated.
- 2.5.2 [backlog] [P3] Clicking each tab, and `/so custodian`, switches the raised tab.
- 2.5.3 [backlog] [P3] The Overview's Version column shows short versions (`1.0.3 dev` style for your dev installs), and the header shows the hub's own the same way. Formatting also auto validated.
- 2.5.4 [backlog] [P3] `/so status` shows each short version with the raw one in brackets.

### 2.6 Demo tour and What's new

- 2.6.1 [backlog] [P2] `/so demo`: run the whole tour with Next (5 steps). The window and tour panel show a red DEMO marker; the Overview lists Custodian, Vendor and Mail with made-up versions; step 2's Custodian tab shows a note, not its real settings; nothing opens another addon's settings. Guard also auto validated.
- 2.6.2 [backlog] [P3] After the tour (End tour), `/so` shows your real addons, tab order and chat logging level, unchanged. Also auto validated.
- 2.6.3 [backlog] [P2] After installing this build, the What's new popup shows once after login (Take the tour, Close); it doesn't come back after /reload. `/so whatsnew` shows it again.
- 2.6.4 [backlog] [P3] On a Custodian tab in the demo, the "Start Custodian's tour" button ends the hub's tour and starts `/soc demo`.

### 2.2.28 Tab order radio buttons (#28)

- 2.2.28.1 [backlog] [P2] On the /so Overview, Tab order shows two radio buttons, A-Z and Recently updated first, with exactly one picked: the one you had before. Also auto validated.
- 2.2.28.2 [backlog] [P4] Click the other label (not the button): it picks that one, the tabs re-sort, and it stays after /reload.

### 2.2.16 Help and unknown words (#16)

- 2.2.16.1 [backlog] [P3] `/so help` lists every command, with `/so settings` near the top. Also auto validated.
- 2.2.16.2 [backlog] [P3] `/so ?` does the same. Also auto validated.
- 2.2.16.3 [backlog] [P3] `/so foo` prints only "Unknown command 'foo': /so help lists them." Also auto validated.
- 2.2.16.4 [backlog] [P3] `/so` alone still opens and closes the window.

### 2.2.17 Fresh install starts at off (#17)

- 2.2.17.1 [backlog] [P3] A fresh dev install (no StandingOrders saved data) starts at Off. Also auto validated.
- 2.2.17.2 [backlog] [P3] Your own game keeps the Basic you have saved after /reload: `/so log` says basic.

### 2.2.18 Key binding and compartment (#18)

- 2.2.18.1 [backlog] [P2] Esc > Options > Key Bindings lists "Open or close Standing Orders" under AddOns > Standing Orders; bind a key, and it opens and closes the window. Call also auto validated.
- 2.2.18.2 [backlog] [P4] If the client shows an AddOns compartment button by the minimap, Standing Orders is in it with its icon, and clicking it opens the window. (Forever may not have one: then nothing shows and nothing breaks.)

### 2.2.31 LagLens reports (#31)

- 2.2.31.1 [beta] [P1] After a full restart (new file in the TOC), with LagLens on: no Lua errors, and `/laglens api` lists StandingOrders with addons, members, pages and scanWorstMs. **Passed 2027-01-01:** proven on disk, LagLens.lua holds 40 snapshots with the hub's state (addons, members, pages, scanWorstMs) from this build, and BugGrabber has no Standing Orders error.
- 2.2.31.2 [backlog] [P2] A few days of play with LagLens on: no LagLens snapshot names StandingOrders (a watch trigger or in cpu.top), and its watch log stays under a few ms. Checked from LagLens.lua after the game exits.
- 2.2.31.3 [backlog] [P4] With LagLens off or not installed, `/so` works as before.
