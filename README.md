# XPlosion 💥

A juiced-up, **standalone** EXP bar for **FFXI** (Ashita v4). It's the
experience bar pulled out of [HXUI](https://github.com/tirem/HXUI) and turned up to
eleven: pops, sounds, a classic kill-chain combo meter, and a little bit of chaos,
so leveling *feels* like something again.

No other HXUI modules required. Just the bar.

![chain tiers example](docs/example.png)

## Features

- **Floating "+XP" gain pops** every time you earn experience.
- **Level-up fanfare**: a burst of light, confetti, and a "ding!" when you level.
- **Kill-chain combo meter (Chain 2 → 5)** in the classic FFXI style:
  - Heats up in color as your chain climbs (white-gold → gold → orange → red-hot).
  - A **countdown** shows exactly how long you have to keep the chain alive, tapering
    the way the old chain windows did (roughly 30s at Chain 2 down to ~12s at Chain 5+).
  - A soft **"tink"** on each chained kill.
- **"Next kill dings" shimmer**: the bar shimmers when you're one kill from leveling.
- **Rainbow overdrive & confetti** at high chains for maximum hype.
- **Merit / Limit Point** support, capacity points at 99, optional bar segments,
  bookends, inline mode, and full scaling.
- **Custom bar color**: pick any color from a hue wheel in the config; the bar
  auto-shades it into a gradient (defaults to the classic gold).
- **`/expfx` preview** so you can see the whole show any time without grinding.

## Install

1. Drop the `xplosion` folder into your Ashita addons directory:
   ```
   <Ashita>\addons\xplosion
   ```
   (If you cloned this repo, make sure the folder is named exactly `xplosion`.)
2. In game, load it:
   ```
   /addon load xplosion
   ```
3. (Optional) To load it automatically every time, add `/addon load xplosion`
   to your Ashita startup script (e.g. `scripts/default.txt`).

## Commands

| Command | What it does |
| --- | --- |
| `/xplosion` or `/xpl` | Toggle the config menu |
| `/expfx` | Preview the full effect show (pops, ding, confetti, chain overdrive) |
| `/xpl preview` | Same preview |
| `/xpl share [p\|l\|s]` | Share a one-line progress summary (level, EXP, TNL, rate, ETA) to **p**arty, **l**inkshell, or **s**ay. No channel = preview it locally. |
| `/xpl reset` | Restore default settings |

## Moving the bar

Open the config menu (`/xpl`) and turn **Lock Position** off, then drag the bar
wherever you like. Turn it back on to lock it. The position is remembered between
sessions.

## Running alongside HXUI / HXUIPlus?

If you already run **HXUI** (or **HXUIPlus**), you'll have *two* exp bars. Just open
HXUI's config and turn its **Exp Bar** off, and use this one instead. XPlosion is a
drop-in replacement for that one element.

## Ashita 4.3 compatibility

**v1.1.1** adds a small compatibility shim (`libs/imgui_compat.lua`) so the bar renders
on **Ashita 4.3** (Dear ImGui 1.90+). 4.3 renamed `ImDrawCornerFlags_*` to
`ImDrawFlags_RoundCorners*` and changed `BeginChild`'s border argument from a bool to
`ImGuiChildFlags`; the shim aliases the old names to the new ones and normalizes
`BeginChild`, so the same code runs on both the older v4beta main branch and 4.3. It is
loaded once, early, from `xplosion.lua` and auto-detects the running interface version.

**v1.1.2** fixes the config window's `imgui.End()` so it is only called when
`imgui.Begin()` was called. Previously `End()` ran every frame even while the config
window was closed; on 4.3 that unmatched `End()` underflows the ImGui window stack and
its error recovery draws a persistent **"Debug##Default"** window on screen.

## Credits & License

- Built on **HXUI** by **Team HXUI**: Tirem, Shuu, colorglut, RheaCloud.
  <https://github.com/tirem/HXUI>
- Standalone packaging and the EXP "juice" (chain meter, countdown, pops, fanfare,
  rainbow overdrive, confetti) by **TreeFidyDad**.

Released under the **MIT License**. See [LICENSE](LICENSE). Same license as the
original HXUI source it's built from.
