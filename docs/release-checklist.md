# Next release checklist

Standing list of everything the next release needs tested in game. Each unit of work adds its own group under 2 when it starts. Rows: **auto validated** = proven by `node tools/run.js` (smoke test); otherwise you check it in game.

## 1 Smoke (every release)

- 1.1 `/so` opens and closes the window; Esc closes it.
- 1.2 `/so status` lists every Standing Orders addon with its version.
- 1.3 `/so settings` and `/so options` both open the settings (Overview tab, with the tab order). Also auto validated.
- 1.4 Each loaded addon's tab shows its settings; switching tabs and closing the window give each page back to Esc > Options.
- 1.5 Chat logging: a fresh install starts at Off; your saved Basic or Verbose stays after updates. `/so log basic` and the Overview dropdown change it, and it stays after /reload. Level logic also auto validated.
- 1.6 Listing: every bullet in "What makes Standing Orders different" is still true for this release (README and the CurseForge description).
- 1.7 Bare command and help (sm-help): `/so` opens the window; `/so help` and `/so ?` list every command; `/so foo` prints one "Unknown command" line. Also auto validated.
- 1.8 Ways to open the window: `/so`, the Open button on its Options page, its key binding, and the AddOns compartment button where the client has one.

## 2 Changes since the last release

### 2.1 CurseForge project ID (PR #7)

- 2.1.1 The addon still loads after a full restart (TOC change only).

### 2.2 `settings` and `options` words

- 2.2.1 `/so settings` opens the window on the Overview tab. Also auto validated.
- 2.2.2 `/so options` does the same. Also auto validated.
- 2.2.3 `/standingorders settings` and `/standingorders options` do the same.
- 2.2.4 With another addon's tab open, `/so settings` switches to the Overview tab.
- 2.2.5 `/so help` names `/so settings`; `/so overview` still works.

### 2.3 Custodian rename

- 2.3.1 The Overview lists Custodian once, as installed and loaded, with its icon and version; no "Quartermaster" row.
- 2.3.2 `/so custodian` opens Custodian's tab with its settings. Also auto validated.
- 2.3.3 The Open button on Custodian's row opens its settings.

### 2.4 Chat logging

- 2.4.1 `/so log` says the current level: your saved one, or basic if this dev install had none saved (one-time upgrade). Also auto validated.
- 2.4.2 `/so log off`, then `/so log verbose`: each says the new level; the Overview's Chat logging dropdown follows. Also auto validated.
- 2.4.3 Pick Basic in the Overview dropdown (it offers Off, Basic, Verbose on this dev install): it sticks after /reload.
- 2.4.4 At verbose, a /reload prints which Options pages the hub found.
- 2.4.5 `/so status` and `/so help` still print at off.

### 2.5 Tabs and versions

- 2.5.1 The tabs look like the game's own tabs (like the Macro window's), the open one raised; each shows its icon left of its name, and none overlaps the content. Selection also auto validated.
- 2.5.2 Clicking each tab, and `/so custodian`, switches the raised tab.
- 2.5.3 The Overview's Version column shows short versions (`1.0.3 dev` style for your dev installs), and the header shows the hub's own the same way. Formatting also auto validated.
- 2.5.4 `/so status` shows each short version with the raw one in brackets.

### 2.6 Demo tour and What's new

- 2.6.1 [beta] `/so demo`: run the whole tour with Next (5 steps). The window and tour panel show a red DEMO marker; the Overview lists Custodian, Vendor and Mail with made-up versions; step 2's Custodian tab shows a note, not its real settings; nothing opens another addon's settings. Guard also auto validated.
- 2.6.2 [beta] After the tour (End tour), `/so` shows your real addons, tab order and chat logging level, unchanged. Also auto validated.
- 2.6.3 [beta] After installing this build, the What's new popup shows once after login (Take the tour, Close); it doesn't come back after /reload. `/so whatsnew` shows it again.
- 2.6.4 [release] On a Custodian tab in the demo, the "Start Custodian's tour" button ends the hub's tour and starts `/soc demo`.

### 2.2.28 Tab order radio buttons (#28)

- 2.2.28.1 [beta] On the /so Overview, Tab order shows two radio buttons, A-Z and Recently updated first, with exactly one picked: the one you had before. Also auto validated.
- 2.2.28.2 [backlog] Click the other label (not the button): it picks that one, the tabs re-sort, and it stays after /reload.

### 2.2.16 Help and unknown words (#16)

- 2.2.16.1 `/so help` lists every command, with `/so settings` near the top. Also auto validated.
- 2.2.16.2 `/so ?` does the same. Also auto validated.
- 2.2.16.3 `/so foo` prints only "Unknown command 'foo': /so help lists them." Also auto validated.
- 2.2.16.4 `/so` alone still opens and closes the window.

### 2.2.17 Fresh install starts at off (#17)

- 2.2.17.1 A fresh dev install (no StandingOrders saved data) starts at Off. Also auto validated.
- 2.2.17.2 Your own game keeps the Basic you have saved after /reload: `/so log` says basic.

### 2.2.18 Key binding and compartment (#18)

- 2.2.18.1 Esc > Options > Key Bindings lists "Open or close Standing Orders" under AddOns > Standing Orders; bind a key, and it opens and closes the window. Call also auto validated.
- 2.2.18.2 If the client shows an AddOns compartment button by the minimap, Standing Orders is in it with its icon, and clicking it opens the window. (Forever may not have one: then nothing shows and nothing breaks.)
