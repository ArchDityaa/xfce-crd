<p align="center">
  <img src="docs/images/banner.svg" alt="XFCE-CRD — XFCE 4.18 on Chrome Remote Desktop" width="900">
</p>

<p align="center">
  <a href="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml"><img src="https://github.com/ArchDityaa/xfce-crd/actions/workflows/lint.yml/badge.svg" alt="Lint"></a>
  <a href="https://github.com/ArchDityaa/xfce-crd/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/runner-ubuntu--24.04-E95420.svg" alt="Runner: ubuntu-24.04">
  <img src="https://img.shields.io/badge/session-max%206%20hours-orange.svg" alt="Session: max 6 hours">
  <img src="https://img.shields.io/badge/desktop-XFCE%204.18-4A86CF.svg" alt="Desktop: XFCE 4.18">
  <img src="https://img.shields.io/badge/mode-performance--first-2563EB.svg" alt="Mode: performance-first">
  <img src="https://img.shields.io/badge/access-Chrome%20Remote%20Desktop-4285F4.svg" alt="Access: Chrome Remote Desktop">
  <img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg" alt="PRs welcome">
</p>

Run a **lightweight XFCE desktop** in the cloud, for free — just copy this repo.
Connect from your browser via Chrome Remote Desktop — nothing to install locally.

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

[Versi Bahasa Indonesia →](README.md)

> ✅ **Verified 4 December 2026:** **XFCE 4.18 (X11)** was successfully
> registered and accessed through Chrome Remote Desktop — device `xfce`, user
> `runner`, compositor off, minimal daemons (run
> [47286242123](https://github.com/ArchDityaa/xfce-crd/actions/runs/47286242123)).
> The performance baseline (RAM, top CPU, daemons) is printed to the **Job
> Summary** on every run. Tuning details:
> [**docs/performance.md**](docs/performance.md).

## Table of Contents

- [Repo visibility: private recommended, public at your own risk](#repo-visibility-private-recommended-public-at-your-own-risk)
- [Good for](#good-for)
- [Quick flow](#quick-flow)
- [What you get](#what-you-get)
- [Variants & family](#variants--family)
- [Requirements](#requirements)
- [Usage (5 steps)](#usage-5-steps)
- [After you connect](#after-you-connect)
- [Limitations & important notes](#limitations--important-notes)
- [Quick troubleshooting](#quick-troubleshooting)
- [Repository layout](#repository-layout)
- [Contributing](#contributing)
- [Credits](#credits)
- [Developer](#developer)

---

## Repo visibility: private recommended, public at your own risk

When the desktop is ready, the workflow exposes a Chrome Remote Desktop
authorization form through a tunnel (Cloudflare quick tunnel, with
`localhost.run`/`serveo.net` fallbacks). The form URL contains a **random
128-bit token** that acts as a temporary credential. Anyone who opens that URL
can submit a registration command to your desktop.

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
In public mode the workflow requires an explicit confirmation: tick
**`confirm_public`** on the *Run workflow* form, and automatic mitigations kick
in (10-minute window, non-default PIN required, submit rate limit, risk banner
on the form).

> Private repo logs are still sensitive. Do not share logs, artifacts, or Job
> Summaries containing the form URL. Close the form tab when done.

---

## Good for

- The lightest cloud desktop in the *-crd family — built for smoothness:
  minimal daemons, compositor off, kernel tuning
- Testing / running lightweight GUI tools (Terminal, Thunar, VS Code, Chrome)
- Learning the terminal & Linux without risking your own machine
- Experimenting with XFCE (panel, theme, shortcuts)

## Quick flow

<p align="center">
  <img src="docs/images/workflow-en.svg" alt="Workflow: fork the repo, enable Actions, run workflow, runner, form URL, authorize, paste command, device registered, connect, desktop active" width="900">
</p>

> **Important:** the Chrome Remote Desktop auth code is **no longer fetched up
> front**. The workflow waits until the desktop is ready, then shows the web
> form. The code you create afterwards is used immediately, so it does not
> expire during installation.

---

## What you get

One **Ubuntu 24.04** virtual machine (4 vCPU / 16 GB RAM) with a
**performance-tuned XFCE 4.18 (X11)** desktop, alive for up to **6 hours**,
then automatically shut down. Every run is a clean environment — when it ends,
it is gone.

| Preinstalled | Notes |
|---|---|
| **XFCE 4.18 Desktop** | Full `xfce4-session` (X11): panel + Whisker Menu, Thunar, `xfce4-terminal` |
| **Google Chrome** | Ready to sign in to your Google account |
| **VS Code** | `code` |
| **OpenCode CLI + Desktop** | CLI at `/usr/local/bin/opencode`, plus the desktop app |
| **Chrome Remote Desktop** | The main access path |
| **safe-upgrade** | Session-safe replacement for `apt upgrade` (+ Desktop shortcut) |
| **Performance tuning** | sysctl, `irqbalance`, compositor off, minimal daemons |

Plus: **WIB timezone (Asia/Jakarta)**, screensaver/DPMS/lock disabled (`xset`),
`1024x768` resolution (native `dummy` driver mode), and a **vanilla dark theme**
(`Adwaita-dark`) with no theme downloads.

Deliberate performance trade-offs: **xfwm4 compositor off** (no shadows/
transitions), **Thunar trash/network disabled** (no `gvfs`), no screensaver
daemon, and no bundled `virt-manager` (KVM access is still provided). Details
and how to revert: [docs/performance.md](docs/performance.md).

### Variants & family

This repo has **one workflow** (focused, simple). It is the **performance-first**
variant of the `*-crd` family:

| | **xfce-crd** (this repo) | **gnome-crd** |
|---|---|---|
| Workflow | `xfce24.yml` | `gnome24.yml`, `cinnamon.yml`, `gnome26-wayland-beta.yml` |
| Desktop | XFCE 4.18 (X11) | GNOME 24.04, Cinnamon 26, GNOME 26 Wayland |
| Philosophy | performance-first | full-featured / desktop variety |
| Compositor | **off** | on (GNOME) / default (Cinnamon) |
| Theme | vanilla dark | Catppuccin Macchiato + wallpaper |
| CRD device | `xfce` | `gnome` / `cinnamon` |

Both use the same web authorization flow (form + PIN). Choose XFCE when light
and responsive matters most; choose gnome-crd for a full-featured look.

---

<!-- SCREENSHOTS: this block is intentionally commented until real images exist.
     How to capture and upload images: docs/adding-screenshots.md
     Once the files exist in docs/images/, remove the opening comment line and
     its closing line, then uncomment each line below.

     Required images:
       - docs/images/desktop.png      — XFCE desktop (panel, Whisker Menu)
       - docs/images/apps.png         — VS Code and Chrome in the CRD session
       - docs/images/safe-upgrade.png — Running sudo safe-upgrade
       - docs/images/access-page.png  — Remote Access page with device xfce
-->

## Requirements

- A **GitHub** account (free). Public runners = unlimited Actions minutes.
- A **Google** account (for Chrome Remote Desktop).
- Chrome/Chromium (to open the Remote Access page).
- No Cloudflare account needed — the tunnel is created automatically by the
  workflow (with fallback providers if the quick tunnel is rate-limited).

No credit card, no server, no self-hosted runner.

---

## Usage (5 steps)

### 1. Prepare a repo — private (recommended) or public (with risk)

**Safe path:** click **Use this template** → **Create a new repository** →
choose **Private**. Or create an empty private repo and push/import this code.

**Public path:** a fork or public repo also works — but you must tick
**`confirm_public`** when running the workflow and bear the risk yourself (see
[Repo visibility](#repo-visibility-private-recommended-public-at-your-own-risk)).

### 2. Enable Actions in your repo

**This is the most commonly missed step.** GitHub may disable workflows on a
new repo.

> **Settings** → **Actions** → **General** → choose **Allow all actions and
> reusable workflows** → **Save**.

### 3. Create the `CRD_PIN` secret — REQUIRED for public repos

**Public repo — create the `CRD_PIN` secret BEFORE running.** The workflow
validates the PIN at the start of the job and stops within seconds if the
secret is missing (it rejects the default `123456` PIN). If you skip this, the
run fails fast — no need to wait for the installation.

Create it in **Settings → Secrets and variables → Actions → New repository
secret** (value: at least 6 digits, not `123456`). On private repos, the
default `123456` PIN is used when no secret is set.

> Secrets are *write-only* — their value cannot be read back. Keep your PIN
> somewhere safe; if you forget it, set a new value and re-run.

### 4. Run the workflow

1. Open the **Actions** tab in your repo.
2. Pick **XFCE 24.04** in the left sidebar.
3. Click **Run workflow** (top right). **Public repo:** tick
   **`confirm_public`** first — without it the workflow stops with a
   confirmation message.
4. Click **Run workflow** (green).

### 5. Open the authorization form & connect

Once installation finishes (**~5–10 minutes** on a cached run; the first run
may take longer), the log prints:

```
[OK] FORM OTORISASI SIAP
```

The form URL also appears in the run's **Job Summary**. Open that URL (from your
phone or another network works too). If you see a Cloudflare **1033/502**
error, wait ~15 seconds and refresh — the tunnel is warming up.

Then:

1. In another tab, open <https://remotedesktop.google.com/headless> and sign in
   to your Google account.
2. Click **Begin** → **Next** → **Authorize**.
3. Under **"Set up another computer" / "Debian Linux"**, copy the **ENTIRE**
   command shown. It looks like:

   ```bash
   DISPLAY= /opt/google/chrome-remote-desktop/start-host --code="4/0Ab..." --redirect-url="https://remotedesktop.google.com/_/oauthredirect" --name=$(hostname)
   ```

4. Paste that command into the form and submit.

The form shows live status. If registration fails (wrong, expired, or already
used code), **get a NEW code** on the headless page and submit again to the
same form — **no need to re-run the workflow** while the authorization window
is open (~30 minutes on private repos, ~10 minutes on public repos; public
submits are capped at 3 per run).

Form UI: a responsive two-column layout, **monochrome grayscale** theme with
**Auto / Light / Dark** modes, and an **ID / EN** language toggle. A 4-step
guide, status, countdown, progress bar, and command-format validation appear
inline. Use **Paste**, **Clear**, or **Copy device name** to fill faster, and
<kbd>Ctrl</kbd>/<kbd>Cmd</kbd>+<kbd>Enter</kbd> to submit. The command and
OAuth code are **not** stored in the browser; only language/theme preferences
(`crd.lang`, `crd.theme`) are kept in `localStorage`.

> **Do not share the form URL.** It contains a random token that acts as a
> temporary credential during the authorization window (~30 minutes on private
> repos, ~10 minutes on public repos).

Once the log shows:

```
[OK] CHROME REMOTE DESKTOP READY
```

open <https://remotedesktop.google.com/access>, pick the device named
**`xfce`**, and enter the PIN.

| | |
|---|---|
| **User** | `runner` (passwordless sudo; OS password randomized per run) |
| **PIN** | `123456` (or your `CRD_PIN` secret) |
| **Device** | `xfce` |
| **Duration** | up to ~6 hours, then the VM shuts down automatically |

---

## After you connect

- **Terminal:** Whisker Menu → **Terminal** (`xfce4-terminal`), or
  <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>T</kbd> if the shortcut is enabled.
- **File manager:** **Thunar**. Trash and network browsing are disabled (no
  `gvfs`) — intentional, to keep daemons minimal.
- **Upgrade packages safely:**

  ```bash
  sudo safe-upgrade
  ```

  There is also a **Safe Upgrade** shortcut on the Desktop. **Do not** use
  plain `sudo apt upgrade -y` — it can restart Chrome Remote Desktop and drop
  your session.
- **Compositor / theme:** the compositor is intentionally off. Re-enable it
  (optional):

  ```bash
  xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
  xfconf-query -c xfwm4 -p /general/vblank_mode -n -t int -s 1
  ```

  Change theme: `xfconf-query -c xsettings -p /Net/ThemeName -s Greybird-dark`.
  Details: [performance.md](docs/performance.md).
- **VMs (KVM):** `/dev/kvm` is available to `runner`, but **virt-manager is not
  installed**. Install it yourself if needed: `sudo apt install virt-manager`.
- **Resolution:** 1024x768 (native `dummy` driver mode). Change it via
  **Settings → Display** (temporary).
- **Performance baseline:** see your run's **Job Summary** (RAM, top CPU,
  daemons).

---

> ⚠ **Important Security Warning**
>
> The authorization form URL contains a **random 128-bit token** that acts as a
> temporary credential (~30 minutes on private repos, ~10 minutes on public
> repos). Anyone who opens that URL can submit a registration command to your
> desktop. **Do not share the form URL** with anyone, and close the form tab
> when done.
>
> **A private repo is still recommended.** Public repos are allowed only after
> a risk confirmation (tick `confirm_public` on *Run workflow*); on public
> repos the URL in the logs/Job Summary is readable by anyone and the session
> can be hijacked — **at your own risk**.

## Limitations & important notes

- **Maximum 6 hours per run.** This is the GitHub-hosted job limit. Save your
  work to GitHub/cloud, because the VM disappears afterwards.
- **Disposable instance.** No persistent storage between runs.
- **Performance-first means visual trade-offs:** xfwm4 compositor OFF (no
  shadows/transitions), vanilla dark theme, Thunar trash/network disabled (no
  `gvfs`), no screensaver/lock daemon (replaced by `xset`), no bundled
  `virt-manager`.
- **The tunnel has no SLA.** The Cloudflare quick tunnel may be rate-limited
  (HTTP 429); the workflow automatically falls back to `localhost.run` then
  `serveo.net`. The URL is random and may need a refresh on first open.
- **The authorization window is limited** and counts **from the moment the
  tunnel is ready**: ~30 minutes (private) / ~10 minutes (public). If it
  expires, the workflow fails and must be re-run (the `.deb` cache makes re-runs
  much faster).
- **One session per repo.** The `crd-desktop-xfce` concurrency group makes a
  second run wait for the first to finish (avoiding duplicate devices).
- **Use in line with the GitHub Actions ToS.** GitHub allows Actions for
  *production, testing, deployment, or publication* of software. This repo is
  meant for **experiments and tool testing**; do not use it as general
  hosting/compute or for cryptocurrency mining.
- **Credential security:**
  - The form URL contains a **random 128-bit token**. Do not share the URL, and
    close the form tab when done.
  - **Private repos recommended; public repos = at your own risk.** Public mode
    enforces confirmation (`confirm_public`), a 10-minute window, a non-default
    PIN, and submit limits; the risk cannot be eliminated and hijacked sessions
    are **not supported**.
  - The OAuth code (`--code=...`) is **single-use**. It is created after the
    desktop is ready, so it does not expire during installation.
  - Change the default `123456` PIN. CRD access still requires your Google
    account login, but a strong PIN is still recommended — and **required** on
    public repos.
- **Economical:** private copies do not receive automatic updates. Pull changes
  from the source repo manually (`git pull` / re-import) to get the latest
  fixes.

---

## Quick troubleshooting

| Problem | Cause & solution |
|---|---|
| Workflow not showing in the Actions tab | Actions not enabled → **Settings → Actions → General → Allow all actions**. |
| Workflow stops with "Confirmation required" | Public repo without risk confirmation. Tick **`confirm_public`** on the *Run workflow* form (at your own risk), or use a private copy (**Use this template → Private**). |
| Workflow stops with "Public mode requires a non-default CRD_PIN" | Public repos reject the `123456` PIN. Create a **`CRD_PIN`** secret (min. 6 digits, not 123456), then re-run. |
| Form URL never appears | Check the **Authorize & Register Chrome Remote Desktop (Web UI)** step log. If all tunnel providers failed, re-run the workflow (the `.deb` cache is reused). |
| Form page shows Cloudflare error 1033/502 | The tunnel is warming up. Wait ~15 seconds and refresh. |
| Registration via the form fails | The OAuth code expired/was used. Get a **new** command at <https://remotedesktop.google.com/headless>, then submit again to the same form. |
| Submit rejected with "Too many attempts"/"Attempt limit" | You are on a public repo: submits are rate-limited (10/min) and capped at 3 per run. Wait ~1 minute, or re-run the workflow. |
| Authorization window expired | The workflow stops. Re-run; the `.deb` cache makes installation much faster. |
| Device not listed in Remote Access | Wait until the log shows `[OK] CHROME REMOTE DESKTOP READY`. Refresh the page; check `systemctl status chrome-remote-desktop@runner`. |
| Session drops during package updates | You used plain `apt upgrade`. Use `sudo safe-upgrade`. |
| Blank/black screen after connecting | Check `xset -q` (screensaver/DPMS must be off) and `systemctl status chrome-remote-desktop@runner`; wait ~1 minute and reconnect. |
| XFCE panel disappeared | `xfce4-panel -r` (restart the panel). |
| Odd resolution / small screen | Locked to `1024x768` (native `dummy` driver mode); change it via *Settings → Displays*. |
| CRD install fails: `libxtst6 (>= 2:1.2.5)` | The workflow handles it automatically (pulls `libxtst6` from questing + retries). See [troubleshooting #16](docs/troubleshooting.md#16-chrome-remote-desktop-gagal-dipasang-libxtst6). |
| `virt-manager`: "Permission denied" on libvirt | `virt-manager` is not preinstalled; install it yourself, then log out/in of the desktop session so the `kvm` group applies. |
| Compositor off / theme looks flat | Intentional for performance. How to re-enable: [performance.md](docs/performance.md#6-rendering--compositor). |

Full guide: [`docs/troubleshooting.md`](docs/troubleshooting.md) ·
FAQ: [`docs/faq.md`](docs/faq.md) ·
Performance & tuning: [`docs/performance.md`](docs/performance.md) ·
How to add screenshots: [`docs/adding-screenshots.md`](docs/adding-screenshots.md) ·
Development guide: [**Wiki**](https://github.com/ArchDityaa/xfce-crd/wiki)

---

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
│   ├── xfce/                      # one script per XFCE workflow step
│   │   └── lib/                   # logging.sh + xfconf-set.py
│   ├── crd-web-auth.py            # authorization form server (token + status)
│   └── safe-upgrade.sh            # session-safe upgrade helper
├── assets/
│   └── xfce/                      # session, apt pins, .desktop, autostart
├── tests/
│   └── test_crd_web_auth.py
├── docs/
│   ├── images/                    # banner, diagram, badges, developer photo
│   ├── faq.md
│   ├── troubleshooting.md
│   ├── performance.md
│   └── adding-screenshots.md
├── README.md / README.en.md
├── CHANGELOG.md
└── LICENSE
```

Every substantive `run:` block in the workflow just calls one script in
`scripts/xfce/`. Static content (session template, apt pins, `.desktop`,
autostart) lives in `assets/xfce/` to keep the YAML compact.

---

## Contributing

Pull requests are very welcome. All YAML, workflows, and scripts are validated
automatically by the **Lint** CI on every push to `main` and every pull request.

Run the same linters locally before pushing:

```bash
pip install yamllint
yamllint .
# shellcheck reads the repo rules from .shellcheckrc (SC2016/SC2034/SC2012
# are intentional); -x follows sourced files.
find scripts assets -name '*.sh' -print0 | xargs -0 shellcheck -x
python3 -m py_compile scripts/crd-web-auth.py scripts/xfce/lib/xfconf-set.py
python3 -m unittest discover -s tests
# actionlint: https://github.com/rhysd/actionlint
actionlint -ignore SC2016 -ignore SC2034 -ignore SC2012
```

Development guide (architecture, decisions, roadmap): see the
[**Wiki**](https://github.com/ArchDityaa/xfce-crd/wiki).

---

## Credits

- [XFCE](https://xfce.org) — desktop environment
- Google Chrome Remote Desktop
- [Ubuntu](https://ubuntu.com) — runner base image
- [Simple Icons](https://simpleicons.org/) — social icons (CC0)
- Sibling project: [gnome-crd](https://github.com/ArchDityaa/gnome-crd)

---

## Developer

<div align="center">
  <a href="https://github.com/ArchDityaa" title="GitHub: ArchDityaa"><img src="docs/images/archdityaa.png" width="96" height="96" alt="ArchDityaa"></a>
  <h3>ArchDityaa</h3>
  <p><sub>Developer &amp; maintainer · <a href="https://masadityaaa.vercel.app" title="Portfolio: masadityaaa.vercel.app">masadityaaa.vercel.app</a></sub></p>
  <p>
    <a href="https://github.com/ArchDityaa" title="GitHub: ArchDityaa"><img src="docs/images/badges/github.svg" height="34" alt="GitHub: ArchDityaa"></a>
    <a href="https://www.instagram.com/aaaditz_/" title="Instagram: aaaditz_"><img src="docs/images/badges/instagram.svg" height="34" alt="Instagram: aaaditz_"></a>
    <a href="https://www.tiktok.com/@kiraadityaa" title="TikTok: kiraadityaa"><img src="docs/images/badges/tiktok.svg" height="34" alt="TikTok: kiraadityaa"></a>
    <a href="https://wa.me/6281553362795" title="WhatsApp: 0815-5336-2795"><img src="docs/images/badges/whatsapp.svg" height="34" alt="WhatsApp: 0815-5336-2795"></a>
  </p>
  <p><sub>© ArchDityaa · <a href="LICENSE">MIT License</a> · <a href="#table-of-contents">Back to top ↑</a></sub></p>
</div>
