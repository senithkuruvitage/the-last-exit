# The Last Exit v0.9
Extract into a new directory. Import Exit09/project.godot in Godot 4 and press F5.
Choose New Game and press Enter again after the briefing. The clock starts only when the mission begins.
Relay Station (90 s), Pump Hall (85 s), Cold Storage (80 s), Turbine Deck (75 s), Surface Lift (70 s).
Collect three cards. Press E on the round A relay and cross the A door. Activate B the same way. This closes A and opens B. Go north to EXIT. Flooded tiles take 55% longer to cross.
Move with WASD or arrows. Shift sprints. C cycles through overview, follow and close view. P pauses. R retries. Enter advances after a win. Esc returns to the menu after a result.
Clearing a level saves unlocks and fastest times locally to user://campaign.cfg. Continue Campaign starts the highest unlocked level from its beginning. Level Select replays any unlocked floor. New Game starts level one and keeps records. Pause > Continue only resumes the active session. No mid-level disk saves.
For tests run godot --headless -s tests/test.gd from this folder. Look for five PASS level lines.
The game reads audio/drift.wav directly. Preserve the raw WAV when exporting.

## Visual settings
Each floor has a distinct metal and light palette. Settings > Ambient motion disables drifting mist, electrical sparks, lamp pulses, splash rings and menu motion while preserving the flood timer and walking animation. C toggles the close view. Flashlight mode can be switched to Full map in Settings.
The visual effects use Godot drawing primitives. Edit scripts/atmosphere.gd for colours and effects and scripts/lab.gd for character details.
Godot uses a new user data folder for this version. Existing v0.8 records are not overwritten. To carry them over, copy campaign.cfg from the v0.8 user data folder into the v0.9 user data folder before starting a campaign. Use Project > Open User Data Folder in each project and close the game before copying.

## Audio and indicators
Select Settings and click Ambience or Sound effects (or press Enter) to cycle through 0, 25, 50, 75 and 100 percent. A zero value mutes that group. Effects include steps, splashes, access cards, relays, locked doors, countdown and results. Warnings sound at 10 seconds and from 5 to 1. Ambient motion off keeps the red warning frame static and removes pickup bursts.

## Creatures
Before each floor, select Easy (none), Normal (two) or Hard (four faster creatures) with A/D, arrows or a click. Enter starts. Times and unlocks are shared between difficulties.
Veilfins glide with violet ribbons. Green Briarlings scuttle in bursts. Both turn red and approach when you enter their stretch of corridor within four tiles. Turn into a side passage to lose them.
Contact costs one of three HP. A shrinking aqua ring shows 2.5 seconds of protection. R retries at full health. Use C for a closer look.
Run godot --headless -s tests/fauna.gd for patrol and health tests. The main campaign test plays on Easy.
Press C twice from overview for close view, then once to return. A segmented red ring and SPOTTED banner indicate pursuit. Turn into a side passage. The larger shapes do not change contact distance.
