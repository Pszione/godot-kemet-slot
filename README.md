# Kemet Slot

> **Learning repo.** This is a personal project I built while learning Godot by following a step-by-step tutorial. It isn't a commercial product, and there's no real money and no balance yet. Wins are only calculated and printed to the console.

A 5×3 slot machine made with **Godot 4.7** (GL Compatibility renderer).

## Running it

1. Install [Godot 4.7](https://godotengine.org/download).
2. Open Godot, click **Import** and select `project.godot`.
3. Press **F5** to run.

## Project layout

| Path | What it is |
|---|---|
| `scenes/main/main.tscn` / `main.gd` | Root scene: background, reels, Anubis, spin button, payout logic |
| `scenes/reel/reel.tscn` / `reel.gd` | A single reel with a looping symbol strip |
| `scenes/symbol/symbol.tscn` | A single symbol cell with a win animation |
| `tools/` | Editor-only scripts (Anubis frame baker, tutorial catch-up steps) |
| `docs/` | Design notes |

## Credits

All artwork, including the Anubis animation frames rendered from the pack's Spine data, comes from the
**[Crowns of Kemet Lite – Free Egyptian Slot Art](https://retrostylegames.itch.io/crowns-of-kemet-free)** asset pack by
**[RetroStyle Games](https://retrostylegames.com/)**.

- Asset pack: <https://retrostylegames.itch.io/crowns-of-kemet-free>
- Studio website: <https://retrostylegames.com/>
- itch.io: <https://retrostylegames.itch.io/>
- ArtStation: <https://www.artstation.com/retrostylegames>

The art is © Retro Style Games. All rights reserved. It's included here for learning purposes only and is **not** covered by any license in this repository. Please don't reuse or redistribute it. Download the pack from the official page above, where it's free.
