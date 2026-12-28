# spritz-depot

An agent skill that lists your Haiku or Renku OS app in
[Spritz Depot](https://spritzdepot.desktoponfire.com), the catalog of Haiku-family apps, from one
prompt:

> add MyApp to Spritz Depot

Your AI agent reads your app's GitHub repo (README, description, licence, icon, banner, screenshots),
checks that your latest release has an `.hpkg`, has Spritz Depot validate the listing, shows it to
you, and publishes it only when you say yes. The listing follows your GitHub releases, so new
versions appear in the catalog by themselves.

## What it looks like

The agent shows the listing the server validated and asks before anything goes live:

![The listing the agent shows before publishing: app id, summary, description, category, licence, icon, screenshots and packages](docs/preview.jpg)

After you say yes, it publishes and checks the result from the public side:

![The agent's report after publishing: the app page link, the install links it checked and the images](docs/published.jpg)

## What you need

- An AI agent that reads `SKILL.md` skills and can run shell commands: Claude Code, Qwen4 or
  another capable agent.
- `curl`, `python3` and the GitHub CLI (`gh`, logged in), which the skill runs.
- A Spritz Depot account ([sign up](https://spritzdepot.desktoponfire.com/login)).
- The app on GitHub or Codeberg, with a release that has an `.hpkg` attached for each architecture, named
  like `myapp-1.0-1-x86_64.hpkg`.
- Screenshots of the app in the repo (two or more is best). A banner image is optional: if the
  repo has one, it goes first.

## Setup

### 1. Install the skill

Clone it into your agent's skills folder, for example for Claude Code:

```
git clone https://github.com/idumych/spritz-depot ~/.claude/skills/spritz-depot
```

Then start a new session so the agent picks the skill up. An agent without skill support can be
given `SKILL.md` as its instructions.

### 2. Copy your access token

1. Log in at https://spritzdepot.desktoponfire.com/login.
2. Click **My data** in the top menu ("I miei dati" if the site is in Italian; the language menu
   is at the top).
3. Under **Your access token**, press the copy button.

The token lasts 7 days. When it expires the agent tells you; copy a fresh one the same way.

### 3. Save the token

In a normal terminal (not a command prompt inside your agent, which usually can't take a paste), run:

```
mkdir -p ~/.config/spritz-depot; cat > ~/.config/spritz-depot/token; chmod 600 ~/.config/spritz-depot/token
```

It waits without a prompt: paste the token, press **Enter**, then **Ctrl-D**.

Treat the token like a password. The skill passes it to Spritz Depot on stdin, never on a command
line, and never prints it.

### 4. Check it works

Ask your agent "which of my apps are on Spritz Depot?" It answers with a list (empty if you haven't
published anything yet).

## Using it

Ask in plain words:

- "add MyApp to Spritz Depot"
- "update MyApp's Spritz listing with the new screenshots"
- "is MyApp on Spritz Depot?"
- "check MyApp for a new release"
- "take MyApp off Spritz Depot"

Nothing is published, changed or removed until you confirm what the agent shows you.

## Good to know

- An account starts with room for 10 apps; the limit rises to 25, 50 and 100 as your apps reach
  25, 50 and 100 different people. Updates don't count.
- An app's id (`io.github.<your-user>.<app>`) belongs to whoever publishes it first.
- Images must be pushed to GitHub before publishing: the listing links to them there.
- New releases show up in the catalog within an hour; ask "check MyApp for a new release" to
  have it looked up now.

## Files

- `SKILL.md`: the instructions the agent follows.
- `scripts/spritz.sh`: the calls to Spritz Depot's API (`fromrepo`, `checkid`, `check`,
  `publish`, `mine`, `show`, `refresh`, `public`, `withdraw`). Run it with no arguments for help.

## Licence

MIT
