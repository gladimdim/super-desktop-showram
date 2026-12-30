# SUPER DESKTOP plugin: ShowRam

This folder is a SUPER DESKTOP plugin (QML). SUPER DESKTOP reloads it on
screen every time a file here is saved.

Before changing anything, read `.claude/skills/super-desktop-plugin/SKILL.md`
and follow its loop:

1. edit the QML or plugin.json;
2. `super-desktop plugin check showram --json` and fix every error and warning;
3. `super-desktop plugin snapshot showram --out /tmp/showram.png --json` (add
   `--surface <id>` for each surface), then open the PNG and look at it;
4. click through it like a user: `snapshot ... --do 'click @ramToolbarButton'`
   for every button and form;
5. `super-desktop plugin logs showram` for runtime errors.

Keep the plugin id `showram` (it must equal the folder name).

## What it does

Adds a Diablo II-inspired forged bronze-and-obsidian glass RAM vessel in the
top bar (`Toolbar.qml`, surface `main`), a live memory & top-processes popup
(`Popup.qml`, surface `details`), and an options section in Settings → Plugins
(`Settings.qml`, surface `settings`), backed by reusable glass/liquid rendering
in `DiabloVessel.qml` and `/proc/meminfo` + `ps` parsers and WCAG theme-contrast
helpers in `ram.js`.

- **Top bar (`main`)**: reads `/proc/meminfo` while SUPER DESKTOP is visible
  and fills the vessel vertically from bottom to top (or horizontally if set)
  with a bold outlined label (`24Gb`, `24.2Gb`, or `75%`). Left-click toggles
  the `details` popup; right-click cycles the compact label format.
- **Popup (`details`)**: renders a circular Diablo II crystal globe alongside
  Used / Available / Cache / Free / Swap metrics, top 5 memory-consuming
  processes aggregated by command name, a manual Refresh button, and instant
  Vial & Label switches.
- **Settings (`settings`)**: configures potion color (`auto`, `mana`, `blood`,
  `rejuv`, `emerald`, `theme`), inside label format, liquid fill direction, and
  refresh interval (`1–30s`).

Needs SUPER DESKTOP 1.6.0 or newer (`toolbar.item` tooltip and `settings.page`).
