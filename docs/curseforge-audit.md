# CurseForge audit

Every change made to this project's CurseForge pages through the browser: the plan, the backup, the approvals, what was done and the review. Append only; entries are kept at least 2 weeks (wow-mod-seo `references/curseforge-ui.md` §5).

## 2026-12-19: gallery, description and listing settings (plan section 10)

- **Plan:** CurseForge update plan page, section 10 (project 1806459):
  - 10.1.1 delete gallery image `overview-png.png`
  - 10.1.2 delete gallery image `custodian-tab-png.png`
  - 10.1.3 delete gallery image `vendor-tab-png.png`
  - 10.1.4 delete gallery image `chat-logging-png.png`
  - 10.1.5 delete gallery image `options-page-png.png`
  - 10.2.1 upload `01 - overview.png`: title "Overview", caption "Every Standing Orders addon in one list: loaded or not, its version, and when you got it.", featured
  - 10.2.2 upload `02 - tour.png`: title "Two-minute tour", caption "The two-minute tour: made-up addons in the real window, with a panel that steps you through."
  - 10.2.3 upload `03 - tour.gif`: title "The tour, step by step", caption "The tour, step by step (Back, Next, End tour)."
  - 10.2.4 upload `04 - custodian-tab.png`: title "One tab per addon", caption "Each addon gets its own tab with its full settings, the same as in Esc > Options."
  - 10.2.5 upload `05 - vendor-tab.png`: title "Switch tabs", caption "Switch tabs to change another addon, like what Vendor sells, without leaving the window."
  - 10.4.1 Relations (live: none): add Optional dependency Standing Orders: Custodian
  - 10.4.2 Relations: add Optional dependency Standing Orders: Vendor
  - 10.4.3 Relations: add Optional dependency Standing Orders: Mail
  - 10.4.4 Relations: add Optional dependency Standing Orders: Professional (released 1.0.0, CurseForge project 1840688; the hub shows it as a member when it is installed)
- **Approved:** 14 of 14 rows ticked on the plan page and "Proceed with UI driven update" clicked 2026-12-19 18:59 UTC (ticked content matched each row's hash). Then every row of sections 3-15 was approved in chat: "Ok all are approved, run them all then give me the validation page".
- **Backup:** `docs/curseforge-backup/2026-12-19/`: the live description, gallery (images, titles, captions, featured), relations and general settings as read at 19:43 UTC, before any change.
- **Done (2026-12-19, after the backup above; finished by 20:10 UTC):** signed in and on project 1806459 checked first; then:
  - 10.1.1-10.1.5 deleted 5
  - 10.2.1-10.2.5 uploaded 5; titles, captions, featured read back
  - 10.4.1-10.4.4 Custodian, Vendor, Mail, Professional as Optional Dependencies; reload lists all 4
- **Not done:** nothing skipped.
- **Validation:** pending: the validation page, checked in incognito.

## 2026-12-20: GitHub social link and source (plan section 16)

- **Plan:** CurseForge update plan page, section 16 "GitHub links" (project 1806459): General → Social Links → Add Socials → Github: https://github.com/MatthewSokol/StandingOrders; Source → Source Code: GitHub, https://github.com/MatthewSokol/StandingOrders; Automatic Packaging stays "No automatic packaging". The repo was private; it was made public 2026-12-20 on the user's go-ahead in chat ("Yes, make public"), after a privacy scan of its files, full history, issues, PRs and every committed image (Windows OCR) found no real names, emails, paths or secrets.
- **Approved:** all 15 rows of section 16 ticked and "Proceed with UI driven update" clicked 2026-12-20 17:58 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2026-12-20/links.json`: social links and source settings as read at 17:58 UTC, before the change (no social links; source not public).
- **Done (2026-12-20, finished by 18:07 UTC):** sign-in checked first; social link added and General saved ("Changes saved successfully"); source set to GitHub with the repo URL and saved. Read back: social link GitHub (type 13) https://github.com/MatthewSokol/StandingOrders; source host GitHub, https://github.com/MatthewSokol/StandingOrders, no automatic packaging.
- **Not done:** nothing.
- **Validation:** pending: the validation page, checked in incognito.

## 2027-01-01: LagLens relation (project 1806459)

- **Plan:** https://claude.ai/artifact/RBv2VGv7CW14fE4XV4t4hb, rows 1.1 (default relation) and 1.2 (file 10809621, Standing Orders 1.1.1): LagLens (1888231) as Optional Dependency. Custodian, Vendor, Mail and Professional were already there and stay.
- **Approved:** both rows ticked and "Proceed with UI driven update" clicked 2027-01-01 23:23 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2027-01-01/`: the default relations, the file's relations and its public release notes, read before the change.
- **Done:**
  - 1.1: LagLens added, "Changes saved successfully" 23:28 UTC; a reload lists all 5, each Optional Dependency.
  - 1.2: LagLens added to file 10809621, submitted 23:29 UTC; the reopened file lists all 5, each Optional Dependency. The form's release notes matched CHANGELOG.md before Submit, and the public notes match the backup after it.
- **Surprise, corrected before saving:** the type list on the file's dialog first took "Required Dependency" from a click on "Optional Dependency" (it was still opening). Read the chosen type back before "Add to relations".
- **Not done:** nothing. The public page still listed 4 right after (it lags).
- **Validation:** pending: the public Relations page, checked in incognito.
