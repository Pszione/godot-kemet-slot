# Kemet Slot

Godot 4.7 (GL Compatibility) 5x3 slot machine, built by following a step-based tutorial.
The developer is learning Godot (background: Flutter, Unity) — explain with Flutter/Unity comparisons.

## Structure
- `core/` — game-agnostic outcome logic (no nodes): `SlotMath` (data, `kemet_math.tres`), `SlotEngine`, `SpinResult`, `SlotMachine` (state + save via `GameStore`), `RandomSource`.
- `scenes/<feature>/` — each scene sits next to its script (Godot's group-by-feature layout).
- `scenes/main/main.tscn` / `main.gd` — root `Control`: background, logo, reel frame, Anubis (`AnimatedSprite2D`), `%Reels` (HBox of 5 reels), `%SpinButton`. Owns spin sequencing and payout (`pay`, `count_line`).
- `scenes/reel/reel.tscn` / `reel.gd` (`class_name Reel`) — one reel: clipped `Control` with a 9-cell `Strip` (VBox) animated by `AnimationPlayer` (`spin` loops, `stop` bounces). Visible rows are strip cells 6–8 (`Reel.FIRST_VISIBLE_CELL`, `Reel.VISIBLE_ROWS`); cells 0–2 mirror them so the loop is seamless.
- `scenes/symbol/symbol.tscn` — `TextureRect` cell with a `win` scale animation.
- `PNG/` — art pack (Crowns of Kemet). `art/anubis/` — baked frames + `anubis_frames.tres`.
- `tools/` — editor-only scripts (run via Script editor > File > Run):
  - `bake_anubis.gd` / `anubis_baker.gd` — renders the Spine Anubis animation to PNG frames through a local browser.

## Conventions
- GDScript static typing (`:=`, typed returns, typed loop vars), tabs. Cache child nodes in private `@onready var _name` (`$Child` or `%UniqueName`).
- `class_name` only for scripts other code references by type (e.g. `Reel`). Named constants instead of magic numbers.
- Signals connected in the scene file (`_on_<node>_<signal>`).
- Order in scripts (GDScript style guide): class_name → extends → ## doc → signals → enums → consts → @export → vars → @onready → built-in virtuals → public → private (`_`) → signal callbacks.
- Unit tests: few, concise, `should_<x>_when_<y>` naming; keep payout logic testable (pure functions).

## Tests (GUT 9.7.1, `addons/gut/`)
- Tests live in `test/unit/` (`test_*.gd`, `extends GutTest`); config in `.gutconfig.json`.
- Editor: GUT panel (bottom dock) > Run All. First time per machine: Config > Load > `res://.gutconfig.json` (the panel keeps its own settings). CLI: `godot --headless -s addons/gut/gut_cmdln.gd`.
- Tests load the real scenes and set cell textures directly — no doubles of the code under test.
- They depend on the reel layout (visible cells via `Reel.FIRST_VISIBLE_CELL`); update them with the reel rework.

## Notes
- Roadmap (shared slot kit, abstract `SlotSymbol`, signals/presentation steps): see `docs/roadmap.md`.
- Planned reel spin rework (AnimationPlayer → code + Tween): see `docs/reel-spin-plan.md`.
