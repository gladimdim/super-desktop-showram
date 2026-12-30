# ShowRam for SUPER DESKTOP

A **Diablo II-style glowing RAM vessel** in the [SUPER DESKTOP](https://github.com/gladimdim/super-desktop)
top bar. Blown dark obsidian glass in a forged bronze bezel fills from bottom to
top with glowing alchemical liquid, an undulating meniscus crest, etched
25/50/75% glass ticks, and a bold outlined usage label (**`24Gb`**) right
inside. Click it for a circular Diablo II crystal orb with full RAM, cache,
swap, and top-process breakdowns.

![ShowRam top-bar vessel and memory inspector popup](preview.png)

### Alchemical Vials & Fill States

![Diablo II vial styles: Mana Sapphire, Alchemical Amber, Life Blood, and Rejuvenation Purple](docs/vials-showcase.png)

| Memory & Top Processes Popup | Settings → Plugins |
| --- | --- |
| ![ShowRam memory breakdown popup with circular Diablo II orb and top processes](docs/popup.png) | ![ShowRam options in Settings](docs/settings.png) |

## Use it

- **Top-bar RAM vessel**:
  - **Auto potion color** (default): glows **Mana Sapphire** under normal memory
    load (`< 70%`), warms to **Alchemical Amber** under heavy load (`70–85%`),
    and turns **Life Blood Crimson** when memory pressure is critical (`85%+`).
  - **Left-click** opens the **System Memory** inspector popup below the icon.
  - **Right-click** cycles the inside label between **`24Gb`** (rounded),
    **`24.2Gb`** (one decimal), and **`75%`** (percentage).
  - Zero idle CPU animation overhead: the meniscus wave gently ripples while
    hovered and settles cleanly at rest.
- **System Memory Popup**:
  - Shows a round `66×66` Diablo II crystal orb with live GiB and `%`,
    Used / Total, Available, Swap usage, a segmented **Used · Cache · Free**
    bar, and the **Top 5 Memory Processes** aggregated by process name.
  - Includes a **Refresh** button and one-click **Vial** (`Auto`, `Mana`,
    `Blood`, `Rejuv`, `Theme`) and **Label** (`24Gb`, `24.2Gb`, `75%`) switches.
- **Settings → Plugins → ShowRam**:
  - Choose potion color (`Auto`, `Mana`, `Blood`, `Rejuv`, `Emerald`, `Theme`),
    inside label format, liquid fill direction (**Bottom to top (Diablo Orb)**
    or **Left to right (Bar)**), and refresh interval (`1–30` seconds).

Popup and Settings text colors adapt live to your Omarchy theme with
WCAG-checked contrast in both dark and light themes.

## Install

Needs SUPER DESKTOP 1.6.0 or newer.

```sh
super-desktop plugin install showram
super-desktop plugin approve showram
```

Or install directly from GitHub:

```sh
super-desktop plugin install https://github.com/gladimdim/super-desktop-showram
super-desktop plugin approve showram
```

You can also install and approve it in **Settings → Plugins → Discover**.

## What it does on your PC

- Runs `cat /proc/meminfo` via `sd.exec` while SUPER DESKTOP is visible (every
  `3` seconds by default, configurable from `1` to `30` seconds) to read
  `MemTotal`, `MemAvailable`, `MemFree`, cache/buffers, and swap usage.
- Runs `ps -eo rss=,comm=` via `sd.exec` only while the popup is open (every
  `3` seconds or when you click **Refresh**) to aggregate resident memory by
  process name for the Top 5 Processes list.
- Saves your display preferences (`potionStyle`, `labelFormat`,
  `fillDirection`, `pollSeconds`) in SUPER DESKTOP's plugin values
  (`~/.local/state/super-desktop/plugins/showram.data.json`).
- **Nothing else**: starts no background daemons, opens no pseudo-terminals,
  never reads, moves, closes, or types into any terminal or agent card, makes
  no LLM calls, writes no other files, and uses no network.

## Change it

It is plain QML and JavaScript: edit a file and SUPER DESKTOP reloads it on
screen. `AGENTS.md` describes how it works for an AI agent;
`super-desktop plugin check showram` and
`super-desktop plugin snapshot showram --surface main` validate your edits.

## License

MIT
