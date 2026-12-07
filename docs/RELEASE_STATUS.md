# WARDOGS 1.0.0-rc1 — faction redesign

WARDOGS now uses coordinated faction selection, a battlefield HUD, an equipment/loadout launcher, tabbed device and settings menus, a deployment board, dispatch feed and operations schedule. Graphite surfaces, original mountain artwork and Blue/Lonestar, Red/Valkyra and Green/Manticore accents replace the former presentation. The greeter, secure lock, notifications, OSD and window menus match the new design.

Blue admits immediately. Each selection session chooses inclusive Red thresholds of 15–45 and Green thresholds of 50–100, with independent attempt counts. Held keys do not advance admission. Every shell activation and new login prompts again; ordinary unlocking retains the faction. Change faction and `wdctl faction`, `join` and `faction-state` expose the coordinated controller. Existing preferences survive upgrades, and stealth suppresses artwork, decoration and sounds while retaining the selected faction.

Verification covers 40 Python service/preference tests, nine Qt keyboard tests, nine faction Qt tests, real autorepeat rejection, reversible shortcut routing and installer/boot staging restoration. Production render fixtures cover 1280×720 and 1920×1080 at normal and 150% text with reduced motion. Local sandbox restrictions prevent the integrated D-Bus harness from binding a socket; that harness runs inside the isolated VM instead.

The final run passed 119 native acceptance checks; 128 required surface captures passed dimension and PNG integrity checks, with no runtime UI errors. This includes 40 native work-mode captures at both resolutions and text scales, faction retention and neutral compositor geometry. All 135 peer-media files matched their baseline hashes. The native authentication-rejection shot is used in the demo.

The final native VM evidence, authentication results and captured surfaces are in `../../desktop-releases/wardogs-redesign-acceptance/`. Its `acceptance-complete.json` is the completion gate. Acceptance hooks are injected into disposable guest copies only and are absent from the release shell and greeter. The guest checks minimum and maximum admission thresholds, independent retries, activation and change-faction prompts, monitor changes, stealth retention, installation, valid Hyprland configuration, real greetd rejection/retry, repeated login, and secure root/user PAM rejection/unlock. The test controller uses a root greeter in its controlled guest; production installation preserves the existing configured greetd account.

The guest uses QEMU software emulation and rendering, a separate result disk and no network interface, USB passthrough or host desktop mount. Physical Wi-Fi, Bluetooth, audio devices, backlight, battery and GPU behavior remain unaccepted; unavailable services are shown explicitly. Boot staging verifies file installation, existing Limine entry preservation and restoration. Actual firmware, bootloader and Plymouth boot sequences remain unaccepted.

The 4:06 full demo and 42-second portrait Short passed complete H.264/AAC decoding and resolution checks (1920×1080 and 1080×1920).

Only WARDOGS release media is replaced: a full feature tour, portrait Short, thumbnail, chapters and descriptions under `../../desktop-releases/videos/wardogs/`. Native captures are held for readability; the videos are not performance benchmarks. Other setups and videos remain unchanged. No host activation, upload or publishing schedule was performed.

## Plain work mode and current desktop migration

Stealth restores the original-style top panel, window taskbar, compact application/clipboard/emoji launcher, ordinary fonts, opaque windows, neutral borders and quiet motion. The faction is retained. Turning stealth off restores the HUD and equipment menu. The migration was tested twice against an isolated copy of the actual CachyOS configuration: hardware settings and preferences persisted, changed files were backed up, and shortcuts/autostart routed directly to WARDOGS. The former external-shell switch now toggles built-in stealth.

The current host installation could not be updated from this session: `$HOME/.config` is mounted read-only, and the installer stopped before modifying it. To apply the tested migration from the user terminal while unlocked, run `python3 tools/activate_current.py --apply`. Physical compositor/plugin behavior remains subject to host acceptance.
