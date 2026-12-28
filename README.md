# spritz-depot

A Claude Code skill: add an app to [Spritz Depot](https://spritzdepot.desktoponfire.com), the federated catalog of Haiku and Renku OS apps, or update its listing, from one prompt ("add PowerMesh to Spritz Depot"). It builds the listing from the app's GitHub repo (README, `haiku-app.env`, licence, banner and screenshots), checks the release's `.hpkg` assets, has the server validate it, shows it to you, and publishes only when you say so. See `SKILL.md`.

Install: clone into `~/.claude/skills/spritz-depot`.

Needs a Spritz Depot account. Save its access token (from **My data** on the site; it lasts 7 days) in your own terminal:

```
mkdir -p ~/.config/spritz-depot; cat > ~/.config/spritz-depot/token; chmod 600 ~/.config/spritz-depot/token
```

Paste the token, press Enter, then Ctrl-D. `scripts/spritz.sh` passes it to the API on stdin, never on a command line.
