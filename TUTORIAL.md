# WARDOGS installation and daily use

Run the independent installer in dry-run mode, then apply it with `./install.sh --apply`. It writes only WARDOGS-owned shell/profile/session files and records hashes and previous files under `$XDG_STATE_HOME/wardogs-install`. Set XDG configuration/data/state directories to temporary folders to test installation and removal. Later edits prevent silent overwriting or removal.

Launch the standalone session from an unused TTY with `~/.config/wardogs/session`. It creates its own D-Bus session and loads `~/.config/wardogs/hyprland.lua`. The installer leaves your existing compositor profile intact. Session pickers differ in support for user session entries; the TTY launch remains available.

Required: `Hyprland`, `hyprctl`, `qs`, `python3`. Optional integrations use PipeWire/WirePlumber (`wpctl`, `pw-play`), NetworkManager (`nmcli`), BlueZ and a Bluetooth authentication agent, `brightnessctl`, `powerprofilesctl`, `cliphist`, `wl-copy`, `wl-paste`, `grim`, `slurp`, `wf-recorder`, `ffplay`, `kitty`, `jq`, UPower and PAM. Missing services show unavailable states. Firmware, backlight, Wi-Fi, Bluetooth and battery testing require suitable hardware. The independent session starts a clipboard history watcher when wl-paste and cliphist are installed. The watcher belongs to that Wayland session.

| Shortcut | Action |
| --- | --- |
| Super+Return | Terminal |
| Super+Q | Close active window |
| Super+Shift+F | Toggle floating |
| Super+1–9 / Super+Shift+1–9 | Switch / move to workspace |
| Super+Space | Equipment / loadout |
| Super+Tab / Super+G | Window deployment / workspace board |
| Super+X / Super+Z | Quick controls / settings |
| Super+A / Super+V / Super+Period | Notifications / clipboard / emoji |
| Super+Comma | Calendar |
| Super+L | PAM session lock |
| Super+Alt+C | Session actions |
| Super+Shift+R / Super+Ctrl+Shift+R | Start / stop recording |
| Print / Super+Print | Region / full screenshot |

Each login and activation starts SELECT FACTION, even with a saved faction. Lonestar admits on the first activation. Valkyra requires a randomly chosen 15–45 activations; Manticore 50–100. Each keeps a separate count for the current selection session. Rejections briefly show “Faction full — retry”; holding Space, Return or Enter does not count repeated attempts. Choosing a faction immediately updates every monitor. Ordinary unlocks retain it. Use Menu → Change faction, Settings → Panels → Change faction, or `wdctl faction` to begin again.

The equipment menu uses category tabs, an inventory grid, six pinned slots and a selected-item panel. Click a card to inspect it; double-click or press Enter to launch. Arrow keys select inventory items. Use Favorites and Pin to slot in the detail panel; its lower actions scroll on short screens. Search starts with `=` for arithmetic or `>` for command review. Clipboard and emoji are separate inventory modes.

Appearance supports neutral work mode, density, text scaling, reduced/disabled motion, atmosphere and per-monitor wallpaper choices. Interface sounds default off. Optional local radio audio belongs in `~/Music/WARDOGS`; no soundtrack is distributed. Use `wdctl stealth` to toggle, or `wdctl stealth on` / `off` to set work presentation without host cursor or keyboard changes. The standalone profile binds Super+B.

To update the current desktop to WARDOGS and built-in stealth, use `python3 tools/activate_current.py --apply` while unlocked. This migrates the active theme, window styling, autostart and shortcuts with backups. The older `repair_wardogs_live.py` is a compatibility bridge only; it does not migrate compositor styling.

Boot/login assets live under `boot/` and `greeter/`. The login installer registers a system WARDOGS session entry whose launcher resolves the authenticated account’s independent user profile; install that user profile first. `boot/install-system.py --help` explains staging, activation and uninstall. The system installer records previous state and preserves later edits. Do not activate boot or login integration until real guest authentication, session handoff and recovery have passed.

For removal, log out of the WARDOGS session and run `./uninstall.sh --apply`. If boot/login integration was installed, remove that separately through its installer before removing user files. Keep backups and the source checkout until recovery is verified.

## WARDOGS plus plain work mode

Use `python3 tools/activate_current.py --apply` to migrate the existing CachyOS Lua desktop. Run it from this source directory while unlocked. It preserves hardware configuration and existing preferences, backs up modified files under `$XDG_STATE_HOME/wardogs/activation-backups/`, removes the external shell-switch route, and restarts one WARDOGS instance. `--no-restart` stages configuration without changing the running session. The default invocation previews proposed files.

Super+B switches between the faction HUD/loadout and the original-style neutral panel/taskbar/compact launcher. Stealth uses opaque application windows and calm borders, suppresses animation, artwork, faction decorations and shell sounds, and retains the selected faction. Saved stealth preferences survive upgrades. A new login still requests faction selection; an ordinary unlock does not.

## Faction artwork

New profiles use full-resolution images from the official WARDOGS gallery. Lonestar opens on a helicopter above the industrial district, Valkyra on the foundry squad, and Manticore on a teammate helping another beside an armored vehicle. These associations are editorial choices for the shell. The fourth image shows the Kolchia valley from the air. Appearance → Faction wallpaper restores that behavior after using Previous or Next wallpaper. Existing random, rotating and fixed choices are retained. A numbered per-monitor wallpaper overrides the global choice for that screen. The equipment menu always uses the current faction art.
