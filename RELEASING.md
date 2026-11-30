# Releasing Standing Orders

**Beta, then promote:** every candidate ships as a CurseForge **Beta** (the repository variable `CF_RELEASE_TYPE`
stays `beta`), pushed by Claude once the checklist's [beta] rows pass (your standing OK, unless the check shows a
blocking bug in core functionality, the upgrade or the new functionality). A Beta reaches only players who opt in
(CurseForge app or WowUp: the addon's release type or channel set to Beta). After each upload the Release workflow
makes a GitHub prerelease for the tag with the zip and a `CurseForge file: <id>` line, since CurseForge's API can't
list a project's files. **Promoting** that Beta to Release needs your go-ahead, and keeps the same file and version:
`gh workflow run promote.yml -f version=x.y.z -f dry_run=false` (`.github/workflows/promote.yml`) finds the id in the
GitHub release, switches the CurseForge file to Release (`tools/cf-promote.js`, the upload API's `update-file`) and
marks the GitHub release as a full release. Its default dry run only finds the id and checks the token. The first
full release is 1.0.0: make `candidate 1.0.0` from the Beta's code, ship it as a Beta, and promote that.

## Steps

1. Merge the unit and make its candidate (dev-routine): `pipeline.js candidate <level>`.
2. Pass the checklist's [beta] rows (`docs/release-checklist.md`).
3. Tag main with a lightweight, plain tag (`git tag vX.Y.Z`; never `-a`, which records the real time) and push it
   by name: `git push origin vX.Y.Z`. Then `gh run watch`.
4. The run's summary says what's left by hand: the description (paste the README without its logo and image lines)
   when the README changed, and the Images tab when the screenshots changed.
5. Promote, on your go-ahead: the dry run first, then `-f dry_run=false`.

## Setup (once)

- Secret `CF_API_KEY`: a CurseForge API token (GitHub: Settings > Secrets and variables > Actions). Only you add it.
- Variables `CF_GAME_VERSION=1.60.1` (WoW Forever) and `CF_RELEASE_TYPE=beta`. The project ID is the TOC's
  `## X-Curse-Project-ID` (1806459), or a `CF_PROJECT_ID` variable.
- CurseForge's GitHub packaging webhook stays off, so a tag uploads once.
- The addon's folder and title for every script and workflow are in `tools/addon.json`.

If the workflow fails, upload `dist/StandingOrders-x.y.z.zip` by hand (CurseForge, project, Files, Upload file:
release type Beta, game version WoW Forever, the `-changelog.md` file as the changelog).
