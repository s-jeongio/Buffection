![Buffection — Making Azeroth a little kinder, one buff at a time!](assets/banner.png)

# Buffection

A social addon for WoW Forever by Stella. Thank the player who buffed you, offer a buff in return, and collect heart emblems as you help more people.

**0.9.0 alpha · Interface 16001** · In-game testing is pending. [Playtest checklist](PLAYTEST.md) · [Full guide](GUIDE.md)

## Getting started

1. Close the game. Copy the **Buffection** folder from this repository into your game’s `Interface/AddOns` folder. Check that the file is at `Interface/AddOns/Buffection/Buffection_Forever.toc`.
2. Enable Buffection at character selection, then type `/bfn` outside combat.
3. Choose **Replies** and try `/bfn test`. New installs start in private preview. Upgrades keep your previous settings, including live mode.
4. When you’re ready, go to **General → Detection, emotes & cooldowns** and turn off private preview.

## What you can do

- **Thank a stranger.** Choose Thank, Bow, Cheer, Wave or Salute. Select several to rotate them randomly. Try a preset whisper or write your own with `{name}`, `{fullname}`, `{buff}` and `{player}`.
- **Buff back.** Eligible mages, priests, druids and paladins can click a suggested spell to attempt a return buff. Casting always requires a click.
- **See your progress.** Compare daily, weekly and lifetime statistics, earn 24 achievements and collect ten heart emblems. Guild and party announcements start off.
- **Keep the screen clear.** The optional heart shortcut starts hidden. Set it on the minimap or drag it to a spot you like.

## Useful commands

| Command | Opens or runs |
| --- | --- |
| `/bfn` | Dashboard |
| `/bfn size 70` | Resize the interface to 70% (60–100%) |
| `/bfn back preview` | Buff Back preview without casting |
| `/bfn stats`, `/bfn ranks`, `/bfn achievements` | Progress and collections |
| `/bfn heart`, `/bfn notifications`, `/bfn sharing` | Shortcut, appearance and sharing controls |
| `/bfn status` | Version, client build and latest response attempt |

## Testing and feedback

The client may block messages or hide buff information. A recorded attempt does not guarantee delivery. Ask your friend what they received. When reporting an issue, include the spell, your class and level, steps to reproduce, and the output of `/bfn status`. Remove player names first.

Run `python3 check-release.py` from the repository root with Python 3 and texlua installed to run the simulated tests. The [guide](GUIDE.md) covers tracking, saved data and known limitations.

## A note from Stella

I made Buffection because I wanted to thank every stranger who buffed me, but they always run faster than I can type...

Naturally, I thought I'd make an addon about it!

**THIS ONE'S FOR YOU, UNSUNG HEROES OF AZEROTH!!!**
