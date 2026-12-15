# Fort Release Runbook

How a new `fort` release gets out to every machine. Plain version of the steps.

## 1. New fort version is out (example: 1.8.0)

Work on VVPS, in the `homebrew-fort` checkout (`/home/ubuntu/Development/homebrew-fort`):

1. Get the release checksums file from the fort repo release page.
2. Update the formula (this writes the new version and checksums into `Formula/fort.rb`):

```bash
scripts/update-formula.sh --version <vX.Y.Z> --checksums <path-or-url-to-checksums.txt>
```

3. Run the local checks:

```bash
scripts/check.sh
```

4. Commit, push, and merge (normal PR flow). The tap now serves the new version.

Note: the `VERSION` file at the repo root is the tap's own version line, not the fort release version. The fort version lives in `Formula/fort.rb`.

## 2. Update fort on all SSH hosts

On each host that runs fort (SVPS, VVPS, LVPS, OVPS — check the current list with the owner if unsure), use the full brew path for that host (`/home/linuxbrew/.linuxbrew/bin/brew` on VVPS, OVPS and LVPS, `/opt/homebrew/bin/brew` on the Mac), since ssh commands have no brew on `PATH`:

```bash
/home/linuxbrew/.linuxbrew/bin/brew update
/home/linuxbrew/.linuxbrew/bin/brew upgrade aureuma/fort/fort
fort version
```

(The Mac uses `/opt/homebrew/bin/brew` in place of the Linuxbrew path above.)

The last line must show the new version. If a host does not have the tap, install first with the same full brew path:

```bash
/home/linuxbrew/.linuxbrew/bin/brew install aureuma/fort/fort
```

## 3. If the new version breaks something

Go back to the last good version on the broken host. In the commands
below, `<brew>` is the full brew path for that host from section 2 —
ssh has no `brew` on PATH:

```bash
<brew> uninstall fort
<brew> install https://raw.githubusercontent.com/Aureuma/homebrew-fort/<last-good-commit>/Formula/fort.rb
```

Installing the formula by raw URL installs it untapped: the host stops
tracking the tap, so later `brew upgrade` will not pick up newer tap
releases. Once a fixed version is available, put the host back on the
tap before upgrading:

```bash
<brew> uninstall fort
<brew> install aureuma/fort/fort
```

Then report what broke before rolling forward again.
