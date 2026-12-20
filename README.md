# Legend of MOBA

A mobile-first 3D MOBA built with **Godot 4.8-stable**.

## Current milestone

The repository contains a Godot project with landscape mobile settings, a three-lane battlefield, river and jungle, a controllable hero, touch controls, creeps, towers, projectiles, and data catalogs for 24 heroes / 96 ability definitions / 100 items.

## Open in Godot

Clone with submodules so the licensed character models are included:

```bash
git clone --recurse-submodules https://github.com/iyou76108-prog/Legend-of-moba.git
```

Then install Godot 4.8-stable, import `project.godot` in the Godot Project Manager, and press Play.

If you already cloned the project without assets, run:

```bash
git submodule update --init --recursive
```

The project starts with the Compatibility renderer as a conservative baseline for Android device coverage.

## Controls

- Desktop: WASD / arrow keys to move; Q, W, E, R to cast abilities; Space to attack.
- Touch: left virtual joystick; right-side attack and ability buttons.

## Art status

Five rigged and animated KayKit Adventurers GLB characters are connected as an external submodule and assigned as visual archetypes. The pack is CC0 and its included license permits commercial use. These five models are a temporary licensed art foundation, not 24 unique final hero models.

The map and some units still use procedural development art. Production environment assets, the full hero roster, finished VFX, and polished animations remain milestones.

No third-party copyrighted Dota assets are included. Keep asset licenses with their source packs.

See [docs/ROADMAP.md](docs/ROADMAP.md) and [docs/ART_PIPELINE.md](docs/ART_PIPELINE.md).
