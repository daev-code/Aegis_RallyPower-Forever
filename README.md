# Aegis_RallyPower for WoW Forever

Blessing, buff and assignment manager for raids. For the WoW Forever client (Interface 16001). Not tested on Blizzard's servers.

Made for the 1.12 blessings (Greater Blessings, one blessing per paladin and target).

## Where it comes from

| | |
|---|---|
| Fork of | https://github.com/gtmahmoud/Aegis_RallyPower-OctoForever |
| Started from | commit [`38e47c3477`](https://github.com/gtmahmoud/Aegis_RallyPower-OctoForever/commit/38e47c34770b60035990d131ca18a1496f577eb9), version 1.15.4-OctoForever-Rev13 |
| Authors | Subtilizer (Torchlite), Forever port by gtmahmoud. The original is https://github.com/Torchlite-bit/Aegis_RallyPower, which builds on PallyPowerTW and PallyPower |
| Licence | MIT, see `Aegis_RallyPower/LICENSE` |

This isn't the authors' version but, at least for now, a quick fix of it. The authors aren't responsible for our
changes. To contribute, please go to the original: see [CONTRIBUTING.md](CONTRIBUTING.md).

## What we changed

- The key bindings for blessings work again: they click a secure button instead of casting from code.
- A Greater Blessing reaches the player it's meant for, and you get your own target back afterwards.
- Blessings aren't shown as missing in combat, when the game hides buffs.
- Spells you haven't learned aren't offered.
- Names of other paladins are read without their realm.
- Salvation is removed from you while Righteous Fury is on, outside combat, as in the 1.12 version.
- Nothing on the bar is moved in combat, which the game would block.
- The line-of-sight option is gone, and the setting is ignored if it was on. It needed UnitXP_SP3, which only exists for the 1.12 client.
- Messages and options that ask for SuperWoW are gone: the notice at login, "Time other players' buffs", which did nothing here, and a hint in the rotation tooltip.

More in [Aegis_RallyPower/CHANGELOG.md](Aegis_RallyPower/CHANGELOG.md). [Every changed line](https://github.com/daev-code/Aegis_RallyPower-Forever/compare/38e47c3477...main).

## Install

Download the repo and copy the `Aegis_RallyPower` folder inside it to `Interface\AddOns`. Replace the original version if you have it: both use the same folder and settings.

SuperWoW, VanillaFixes and UnitXP_SP3 aren't needed; they only exist for the 1.12 client.

## Tests

Offline, against a simulated game. They need Python with `lupa` and nothing else.

    python -I tests/all.py

Four of the tests also load [PallyPowerNextForever](https://github.com/daev-code/PallyPowerNextForever), which
works on top of this addon. They need its repo next to this one and are skipped, with a message, if it isn't there.

`tests/client_names.txt` lists the client's functions and events. Add a name there if a test says it's unknown but the
client has it.

---

The original readme:

# Aegis_RallyPower-OctoForever
Aegis_RallyPower-OctoForever
