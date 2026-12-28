---
name: spritz-depot
description: Add an app to Spritz Depot (spritzdepot.desktoponfire.com, the federated Haiku/Renku app catalog) or update its listing, from one prompt. Gathers the listing (name, summary, description, icon, screenshots, categories, licence) from the app's GitHub repo, README and haiku-app.env, checks the .hpkg release assets, validates, then publishes through the site's API with the user's access token. Use for "add X to Spritz Depot", "publish X on Spritz", "list my app in the Spritz catalog", "update X's Spritz page", "is X on Spritz Depot", or "take X off Spritz Depot".
---

# Spritz Depot: add or update an app

Spritz Depot (https://spritzdepot.desktoponfire.com, source github.com/atomozero/SpritzDepot)
is a catalog of Haiku-family apps that points at the author's own releases instead of
re-hosting them. An app is one manifest (a *cichéto*). An author without a manifest
repo of their own (a *bàcaro*) publishes into the site's own one, `spritz`, with
`POST /publications`: no review, it's live in about a second, and publishing the same
id again updates it. Folio (`io.github.idumych.folio`) went in this way.

`scripts/spritz.sh` does every API call; read its header. The other routes (your own
bàcaro, admin-only `on_behalf_of`) aren't needed for the user's apps.

## Token (once a week)

The API takes a 7-day access token. Tell the user where it is, step by step: log in at
https://spritzdepot.desktoponfire.com/login (the account that owns their apps), open
**My data** in the top menu (`/account`; "I miei dati" if the site is in Italian), and press
the copy button under **Your access token**.
The user saves it **in their own terminal** (a `!` command gets no keyboard input, so it
can't take a paste; this line works in fish and bash):
`mkdir -p ~/.config/spritz-depot; cat > ~/.config/spritz-depot/token; chmod 600 ~/.config/spritz-depot/token`
then pastes the token, presses Enter and Ctrl-D. Check it with `spritz.sh mine` (`HTTP 200`).
Never ask for the password, never `cat` the file, never put the token in a command line or
in output. A `401` means it expired: ask for a fresh one.

## From the prompt to a listing

1. **Find the app.** The user names it; resolve it to a GitHub repo (a folder under
   `~/Projects` with a `git remote`, or `owner/name`). Check whether it's listed already:
   `spritz.sh public <id>` and `curl -s "https://spritzdepot.desktoponfire.com/search?q=<name>"`. Listed by someone else →
   stop and tell the user (the id belongs to its first publisher; don't pick a look-alike id).
2. **Check the release.** `gh release view -R owner/name --json tagName,isPrerelease,assets`.
   It needs an `.hpkg` per architecture whose name fits one pattern, e.g.
   `folio-0.1.5-1-x86_64.hpkg` → `folio-*-{arch}.hpkg`. No `.hpkg` in the latest release →
   stop: there's nothing to install (an app that ships a `.zip` takes `"kind": "zip"`,
   only if the user says so). Only pre-releases → ask before setting `prerelease: true`.
3. **Fill the body** (`<app>-spritz.json` in the scratchpad). Sources, in order: the existing listing
   (`spritz.sh show <id>`, for an update: keep what the user doesn't ask to change),
   `haiku-app.env` (`SUMMARY`, `DESCRIPTION_FILE`, `HOMEPAGE`, `GITHUB_REPO`, `APP_CMD`),
   the README, `LICENSE`, the repo's screenshots. Ask only for what none of them gives.

   ```json
   {
     "id": "io.github.idumych.folio",
     "name": "Folio",
     "summary": "One line, no trailing period",
     "description": "Paragraphs separated by a blank line.",
     "homepage": "https://github.com/idumych/folio",
     "license": "MIT",
     "icon": "https://raw.githubusercontent.com/idumych/folio/main/packaging/appimage/icon.png",
     "screenshots": "https://.../docs/hero.png, https://.../renku.png, https://.../linux.png",
     "categories": "productivity",
     "author_name": "idumych",
     "author_contact": "https://github.com/idumych",
     "packager_name": "idumych",
     "kind": "hpkg",
     "source": "github-latest",
     "repo": "idumych/folio",
     "match": "folio-*-{arch}.hpkg",
     "architectures": "x86_64",
     "prerelease": false
   }
   ```

   - **id**: reverse-DNS, lowercase; for an app on GitHub `io.github.<owner>.<app_cmd>` (lowercase).
     `org.haiku.`, `haiku.`, `repo.`, `sys.` are reserved.
   - **categories**: comma-separated, from `audio business development education fonts games
     graphics internetandnetwork productivity scienceandmathematics systemandutilities video`
     (one or two).
   - **icon / screenshots**: `raw.githubusercontent.com` URLs on the default branch that
     answer `200` (check each with `curl -sI`); the server fetches the icon and refuses
     a broken one. PNG or HVIF.
   - **Images, in this order: a banner if there is one, then screenshots.** A banner is a
     wide promo image at the top of the README or named like `hero`/`banner`/`header`
     (`docs/hero.png` when it was made with the `readme-banner` skill). Most apps have none:
     then the listing is screenshots only, and that's fine. Don't stop, don't make one
     unasked; one line in the preview says a banner can be added later (offer
     `readme-banner` only if it's installed). Never use a logo or the icon as the banner.
   - **Screenshots**: real ones of the running app, the Haiku/Renku build's first, at
     least 2 if the repo has them. Fewer (or none) → say so in the preview and offer to
     take some; publish with what there is if the user says go. Images you add must be
     committed and pushed before publishing, since the listing points at files on GitHub.
     An update keeps the listing's images unless the user asks otherwise.
   - **architectures**: only those with a matching asset in the latest release
     (`x86_64`, `x86_gcc2`, `arm64`, …). Renku's arm64 `.hpkg` counts.
   - **source `github-latest`** follows each new GitHub release by itself, so a release
     needs no re-publish. Use pinned `"artifacts": [{"arch","url","sha256"}]` (and no
     `repo`/`match`) only for packages hosted outside GitHub releases.
   - Always set `packager_name`: unset, the preview fills in the account's email.
   - Wording: plain, no marketing; VitruvianOS is "a BeOS-like OS based on Linux".
4. **Validate**: `spritz.sh check FILE` prints the manifest as YAML, or `HTTP 422` with the
   reason (often a category or the id). Fix and repeat.
5. **Show the user** the YAML (or, for an update, what changed) and ask before publishing:
   it goes live for everyone at once.
6. **Publish**: `spritz.sh publish FILE` → `{"id", "status", "error", …}`. Anything but a clean
   status, report the `error` as given. Then confirm from outside: `spritz.sh public <id>`
   shows the manifest, and the app page is `https://spritzdepot.desktoponfire.com/app/<id>`.
   A `409` means the id belongs to someone else.

## Withdrawing

`spritz.sh withdraw <id>` removes the listing for everyone; only when the user asks, and
confirm the id with them first.

## Traps

- `POST /publications` is rate-limited (10/min) and an account holds 20 apps at once
  (updates don't count).
- Messages from the server are mostly in Italian; translate them for the user.
- The house bàcaro is ingested on publish, never recrawled: if the listing looks stale,
  publish it again rather than waiting for the nightly crawl.
