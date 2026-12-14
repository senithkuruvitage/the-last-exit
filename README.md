# The Last Exit

**Five floors. Three access cards per floor. One lift to the surface.**

A burst pipe has sealed an underground research station. In this top-down survival puzzle game, you have to cross flooded corridors, evade creatures and reroute power before the last lift leaves.

**Playable build v0.9** · Godot 4 · GDScript · Single player

[Quick start](#quick-start) · [Controls](#controls) · [Campaign](#campaign) · [Development](#development)

![The Relay Station running in Godot with rising water, three gold cards and two creatures on Normal difficulty](docs/images/relay-station.webp)

*Relay Station on Normal difficulty. The water is already reaching the southern card. Going south first can save time on the return trip.*

## Quick start

Open the project in **Godot 4.8 Standard**. The game uses GDScript and the Compatibility renderer.

```bash
git clone https://github.com/senithkuruvitage/the-last-exit.git
cd the-last-exit
godot --editor --path .
```

If you prefer the graphical editor, download the repository ZIP, extract it and import the **project.godot** file at the repository root.

Press **F5**, choose **New Game**, then select a difficulty. The timer starts when you press **Enter** on the briefing screen.

## How to escape

1. **Collect all three gold cards.** Flooded tiles take 55% longer to cross. Check the lowest routes before the water rises.
2. **Open door A.** Stand on the round A relay, press **E** and pass through the square A door.
3. **Transfer power to B.** Press **E** on the B relay. Door A closes as door B opens.
4. **Head northeast.** Reach the exit before the countdown ends.

### Creatures and difficulty

Choose **Easy** for an empty maze, **Normal** for two creatures or **Hard** for four faster creatures.

Violet **Veilfins** glide steadily. Green **Briarlings** move in bursts. Both turn red when they spot you in their corridor. When **SPOTTED** appears, turn into a side passage to break pursuit.

You start with three health points. Contact costs one point. The shrinking aqua ring shows how much of your 2.5-second protection remains.

## Controls

| Input | Action |
| --- | --- |
| W A S D or arrow keys | Move |
| Hold Shift while moving | Sprint using stamina |
| E | Activate the relay under your feet |
| C | Cycle through overview, follow and close-up |
| P or Esc | Pause or resume during play |
| R | Restart the current floor |
| A / D or left / right | Choose difficulty during the briefing |
| Enter | Start, advance after a win or retry after a loss |
| Esc on a result screen | Return to the menu |

**Settings** lets you switch between Flashlight and Full Map, reduce ambient motion, and adjust ambience and sound effects independently. Set either volume to zero to mute it.

## Campaign

| Floor | Location | Time limit |
| --- | --- | ---: |
| 01 | Relay Station | 90 seconds |
| 02 | Pump Hall | 85 seconds |
| 03 | Cold Storage | 80 seconds |
| 04 | Turbine Deck | 75 seconds |
| 05 | Surface Lift | 70 seconds |

Clearing a floor saves unlocks and best times locally in `user://campaign.cfg`. Records are shared across difficulties. **Continue Campaign** starts the highest unlocked floor from the beginning. **Level Select** lets you replay earlier floors. **New Game** keeps your records.

There are no mid-floor saves. To transfer progress from v0.8, use **Project → Open User Data Folder** in each version. Close the game, back up any existing v0.9 save and copy the old `campaign.cfg` into the v0.9 folder.

## Development

| Path | What to look for |
| --- | --- |
| [scenes/main.tscn](scenes/main.tscn) | Starting scene |
| [levels/](levels/) | Five floor layouts |
| [scripts/game.gd](scripts/game.gd) | Game state, controls, relays and saves |
| [scripts/fauna.gd](scripts/fauna.gd) | Patrols, pursuit and contact damage |
| [scripts/lab.gd](scripts/lab.gd) and [scripts/atmosphere.gd](scripts/atmosphere.gd) | Character drawing, lighting and water |
| [scripts/cues.gd](scripts/cues.gd) | Synthesized sound effects |
| [scripts/menu.gd](scripts/menu.gd) | Menu artwork and layout |

### Run the tests

From the repository root, run both suites with Godot on your PATH.

```bash
godot --headless -s tests/test.gd
godot --headless -s tests/fauna.gd
```

The first suite completes all five floors on Easy and checks progression, saves and audio data. The second checks patrols, health and camera modes across all difficulties. Look for five `PASS level` lines and five `PASS patrols` lines.

**Export note** — The game loads [audio/drift.wav](audio/drift.wav) directly. Include the original WAV in exported builds.

### Planned improvements

- Give each floor more distinctive environmental art and puzzles.
- Expand creature behaviour and the ways players can evade pursuit.
- Profile performance on integrated graphics before the first stable release.

### Report a bug

[Open an issue](https://github.com/senithkuruvitage/the-last-exit/issues) with your Godot version, operating system, floor, difficulty and steps to reproduce the problem. Include what you expected and what happened.

## Credits

Game design and development by [Senith Kuruvitage](https://github.com/senithkuruvitage).
