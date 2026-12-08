# WARDOGS

![The three-faction picker over a dark camouflage field](docs/media/faction-picker.png)

[Watch the 60-second launch trailer](https://youtu.be/1CTkGpodONE) · [Watch the chaptered desktop demo](https://youtu.be/imzsQSVM5CE) · [Download v1.0.0](https://github.com/nateabowman/wardogs-shell/releases/tag/v1.0.0)

An independent WARDOGS-inspired Hyprland workstation built with Quickshell. Graphite menus, condensed headings, four in-game screenshots from the official WARDOGS gallery and three faction palettes: Lonestar / Blue, Valkyra / Red and Manticore / Green. This is an unofficial fan desktop; the installer retrieves the publisher’s original 4K images and verifies their SHA-256 checksums.

The compact selector displays original faction emblems and decorative roster counts of 28, 30 and 30. Click a tile or use Tab, arrows and Enter. Each rejected attempt shows its count. Every new login or WARDOGS activation opens a coordinated **SELECT FACTION** screen. Blue admits immediately; Red chooses a new threshold of 15–45 deliberate activations and Green 50–100. Their counters are independent. Holding a key does not advance admission. Ordinary screen unlocks retain your faction. The desktop menu and `wdctl faction` reopen selection.

Application access and faction identification sit at lower left, workspaces at bottom center, and device/status controls at lower right. The full-screen equipment menu retains application search, favorites, recents, pinned slots, clipboard, emoji, filename search, arithmetic and explicit command review. Tabbed controls/settings, a deployment board, dispatch feed and operations schedule complete the desktop. Secure PAM locking and the independent greetd greeter remain in place.

The shell reuses the established desktop services under a rebuilt presentation. Validated faction preferences merge into existing version-1 settings without discarding user choices. Saved preferences never bypass selection after login. Stealth mode, through Settings or Super+B, restores the original plain work presentation: neutral top panel, window taskbar, compact application list, ordinary fonts, opaque windows, calm borders and no themed artwork or sounds. It preserves the selected faction; turning it off restores the battlefield HUD and equipment menu. See NOTICE and LICENSE for service attribution, and `shell/assets/PROVENANCE.md` for artwork and font provenance.

## Independent installation

For an offline install, run `python3 tools/wallpapers.py` in the checkout while online, then transfer that checkout.

Requires Hyprland 0.56+ with Lua configuration, Quickshell 0.3+, Python 3, Qt Quick and a Wayland session. Review [TUTORIAL.md](TUTORIAL.md) for optional service dependencies.

```sh
./install.sh               # inspect proposed install
./install.sh --apply       # install a separate user profile
```

Start `~/.config/wardogs/session` from a spare TTY or select WARDOGS in a picker that reads user Wayland session entries. Installation does not activate the theme. The standalone profile preserves tiling by default. No active host profile is modified.

```sh
./uninstall.sh            # inspect owned-file restoration
./uninstall.sh --apply    # restore prior files; refuse later edits
```

Boot/login integration is optional. Stage it into a disposable root first:

```sh
python3 boot/install-system.py install --root /tmp/wardogs-boot --components login plymouth limine
```

Consult the script's `--help` before system installation; use a VM for authentication and boot acceptance.

## Update the current desktop

For an existing CachyOS/OVERWATCH Lua desktop, run `python3 tools/activate_current.py --apply` from your own terminal while unlocked. This installs the latest WARDOGS shell, backs up the changed configuration, preserves monitor/input settings and preferences, redirects panel shortcuts and autostart, and replaces the external shell switch with built-in stealth. Super+B and the former shell-switch shortcut both toggle work mode. Older theme files remain available in backups.

## Verification and media

```sh
python3 -m unittest discover -s tests -v
python3 tests/keyboard.py
python3 tests/key_repeat.py
python3 tests/factions.py
python3 tools/wallpapers.py      # stage the official assets for source-tree previews
python3 tests/render.py
python3 tests/validate.py
```

The integrated validator requires private Unix sockets. `tests/render.py` renders production presentation components with external commands blocked. Rendered controls do not establish successful device operations, authentication or boot acceptance. Current release status and VM evidence are recorded in [docs/RELEASE_STATUS.md](docs/RELEASE_STATUS.md).

Release edits, source records and reproducible media tooling are staged alongside this repository in `../desktop-releases/`. Production lock testing must use a real PAM account; the trial lock is not acceptance evidence.
