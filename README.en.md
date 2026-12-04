# XFCE-CRD

<p align="center">
  <a href="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml"><img src="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml/badge.svg" alt="Lint"></a>
  <a href="https://github.com/ArchDityaa/xfce-crd/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/runner-ubuntu--24.04-E95420.svg" alt="Runner: ubuntu-24.04">
  <img src="https://img.shields.io/badge/session-maks%206%20jam-orange.svg" alt="Session: maks 6 jam">
  <img src="https://img.shields.io/badge/desktop-XFCE-4A86CF.svg" alt="Desktop: XFCE">
  <img src="https://img.shields.io/badge/access-Chrome%20Remote%20Desktop-4285F4.svg" alt="Access: Chrome Remote Desktop">
  <img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg" alt="PRs welcome">
</p>

Run a **lightweight XFCE desktop** in the cloud, for free — just copy this repo.
Connect from your browser via Chrome Remote Desktop — nothing to install locally.

> [!NOTE]
> **Project status: early stage.** The infrastructure (CI lint, authorization
> form, tests) is ready; the `xfce24.yml` workflow is being built and not
> released yet. Watch [Releases](https://github.com/ArchDityaa/xfce-crd/releases)
> for the first release. A performance-first variant of
> [gnome-crd](https://github.com/ArchDityaa/gnome-crd).

> [!IMPORTANT]
> **A private repo is still recommended; public repos are allowed with a risk
> confirmation.** The workflow prints an authorization form URL containing a
> token to the logs and Job Summary. On a public repo, anyone can read it —
> someone else could register your desktop to their Google account and
> **hijack your session**. Therefore:
>
> - **Private repo** → the workflow runs right away (safe).
> - **Public repo** → runs only after you tick **`confirm_public`** on the
>   *Run workflow* form and create a non-default **`CRD_PIN`** secret (the
>   `123456` PIN is rejected — fail-fast validation at the start of the job).
>   The authorization window is shortened 30 → 10 minutes, and **you bear all
>   consequences**.
>
> **Forks of public repos stay public** and cannot be made private — that is a
> legitimate public path as long as you understand the risk. For the safe
> path, use **Use this template → Create a new repository → Private**. See
> [Repo visibility](#repo-visibility-private-recommended-public-at-your-own-risk).

[Versi Bahasa Indonesia](README.md) · [English version →](README.en.md)

## Table of Contents

- [Repo visibility: private recommended, public at your own risk](#repo-visibility-private-recommended-public-at-your-own-risk)
- [Good for](#good-for)
- [What you get](#what-you-get)
- [Requirements](#requirements)
- [Usage (5 steps)](#usage-5-steps)
- [Limitations & important notes](#limitations--important-notes)
- [Repository layout](#repository-layout)
- [Contributing](#contributing)

---

## Repo visibility: private recommended, public at your own risk

When the desktop is ready, the workflow exposes a Chrome Remote Desktop
authorization form through a Cloudflare quick tunnel. The form URL contains a
**random 128-bit token** that acts as a temporary credential.
Anyone who opens that URL can submit a registration command to your desktop.

The URL is intentionally printed to the **Actions log** and **Job Summary** so
you can open it. On a public repo, both are readable by anyone — including that
tokenized URL. Therefore:

| | **Private repo (recommended)** | **Public repo (with confirmation)** |
|---|---|---|
| Actions minutes | counts against quota (free: 2,000 min/month) | **unlimited** (public runners) |
| Authorization window | ~30 minutes | **~10 minutes** |
| Default PIN `123456` | allowed (not recommended) | **rejected** — `CRD_PIN` secret required |
| Form URL | only you (and collaborators) | **readable by anyone** |
| Session-hijack risk | low | **real** — at your own risk |
| Support if hijacked | supported | issues closed (`won't fix`) |

When does a public repo make sense? When the workflow cannot run in your
private repo — the Actions minutes quota is exhausted, Actions is disabled by
org policy, or you are already using a fork (a fork of a public repo
[cannot be made private](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/about-permissions-and-visibility-of-forks)).

> Private-repo logs are still sensitive. Do not share logs, artifacts, or the
> Job Summary containing the form URL. Close the form tab when done.

## Good for

- The lightest cloud desktop in the *-crd family — the session is built for
  smoothness: minimal daemons, compositor off, kernel tuning
- Testing and running lightweight GUI tools (Terminal, Thunar, VS Code, Chrome)
- Learning the terminal and Linux without risking your own machine
- Experimenting with XFCE (panel, themes, shortcuts)

## What you get

One **Ubuntu 24.04** virtual machine (4 vCPU / 16 GB RAM) with a performance-
tuned **XFCE 4.18 (X11)** desktop, alive up to **6 hours**, then shut down
automatically. Every run is a clean environment.

| Installed | Notes |
|---|---|
| **XFCE 4.18 Desktop** | Full `xfce4-session` (X11), panel + Whisker Menu, Thunar, xfce4-terminal |
| **Google Chrome** | Sign in right away |
| **VS Code** | `code` |
| **OpenCode CLI + Desktop** | CLI at `/usr/local/bin/opencode`, plus the desktop app |
| **Chrome Remote Desktop** | The main access path |
| **safe-upgrade** | Drop-in replacement for `apt upgrade` that won't kill the session |
| **Performance tuning** | sysctl (swappiness, cache pressure, dirty ratios) + `irqbalance` |

## Requirements

- A **GitHub** account (free). Public repos get unlimited Actions minutes.
- A **Google** account (for Chrome Remote Desktop).
- Chrome/Chromium (to open the Remote Access page).
- No Cloudflare account — the workflow creates a quick tunnel automatically.

## Usage (5 steps)

### 1. Set up your repo — private (recommended) or public (at your own risk)

**Safe path:** click **Use this template** → **Create a new repository** →
choose **Private**.

**Public path:** a fork or public repo works too — but you must tick
**`confirm_public`** when running the workflow and bear the risk yourself.

### 2. Enable Actions in your repo

> **Settings** → **Actions** → **General** → select **Allow all actions and
> reusable workflows** → **Save**.

### 3. Create the `CRD_PIN` secret — REQUIRED for public repos

Add a **`CRD_PIN`** secret under **Settings → Secrets and variables → Actions →
New repository secret** (value: at least 6 digits, not `123456`).
**Public repos reject the default PIN** — fail-fast validation at the
beginning of the job fails the run within seconds if the secret is missing.

### 4. Run the workflow

1. Open the **Actions** tab in your repo.
2. Select **XFCE 24.04** in the left sidebar.
3. Click **Run workflow** (top right). **Public repo:** tick **`confirm_public`**
   first.
4. Click the green **Run workflow**.

### 5. Open the auth form and connect

When the log shows `[OK] FORM OTORISASI SIAP`, open the form URL (it also
appears in the **Job Summary**), then in another tab open
<https://remotedesktop.google.com/headless> → **Begin → Next → Authorize** →
copy the **ENTIRE** "Debian Linux" command → paste it into the form → submit.
Once `[OK] CHROME REMOTE DESKTOP READY` shows, open
<https://remotedesktop.google.com/access> and pick the **`xfce`** device.

> **Do not share the form URL.** It contains a random token and acts as a
> temporary credential for the duration of the authorization window (~30
> minutes on a private repo, ~10 minutes on a public repo).

## Limitations & important notes

- **6 hours per run, maximum.** The VM is destroyed afterwards — push results
  to GitHub/cloud.
- **Disposable instance.** Nothing persists between runs.
- **Performance-first means visual trade-offs:** xfwm4 compositor OFF (no
  shadows/transitions), vanilla dark theme, Thunar trash disabled (no gvfs),
  no screensaver daemon (replaced by `xset`).
- **Credential safety:** the form URL contains a random 128-bit token. Do not
  share the URL, close the form tab when done. Public repo = session-hijack
  risk at your own risk (see
  [Repo visibility](#repo-visibility-private-recommended-public-at-your-own-risk)).
- **Use within GitHub Actions ToS** — for experiments & tool testing; not
  general-purpose hosting or crypto mining.

## Repository layout

```
.
├── .github/
│   ├── workflows/
│   │   ├── xfce24.yml             # main XFCE workflow (Ubuntu 24.04, X11)
│   │   └── lint.yml               # CI: actionlint + yamllint + shellcheck
│   ├── ISSUE_TEMPLATE/
│   └── dependabot.yml
├── scripts/
│   ├── xfce/                      # one script per workflow step
│   ├── crd-web-auth.py            # authorization form server (token + status)
│   └── safe-upgrade.sh            # session-safe upgrade helper
├── assets/
│   └── xfce/                      # session, xfconf, .desktop, autostart
├── tests/
│   └── test_crd_web_auth.py
├── docs/                          # faq, troubleshooting
├── README.md / README.en.md
└── CHANGELOG.md
```

## Contributing

Pull requests are welcome. All YAML, workflows, and scripts are validated
automatically by the **Lint** CI on every push to `main` and every pull
request. Run the same linters locally before pushing:

```bash
pip install yamllint
yamllint .
find scripts assets -name '*.sh' -print0 | xargs -0 shellcheck -x
python3 -m py_compile scripts/crd-web-auth.py
python3 -m unittest discover -s tests
# actionlint: https://github.com/rhysd/actionlint
actionlint -ignore SC2016 -ignore SC2034 -ignore SC2012
```

---

## License & credits

- [MIT License](LICENSE)
- Chrome Remote Desktop — Google
- XFCE — [xfce.org](https://xfce.org)
- Sibling project: [gnome-crd](https://github.com/ArchDityaa/gnome-crd)
