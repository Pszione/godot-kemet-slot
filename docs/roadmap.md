# Roadmap: from one game to a shared slot kit

Status: **plan**. Nothing here is built yet, except where marked ✓.

The interview review focused on three things:

| Reviewer concern | Where this plan answers it |
|---|---|
| Reuse shared logic across different games of the same client | Layers + folder layout, Phase 5 |
| `Symbol` as an abstract class: per-symbol logic, animations, bonus animations | Phase 2 |
| Events / signals, so each game or level can customize | Phase 3 |
| Game modes (5×3 or 6×4), fixed per cabinet, switchable in the demo | Phase 1: game modes |
| Customizable reel sequence (e.g. middle reel rolls last, then plays its own bonus) | Phase 1: `Reel` and `ReelSequence` |

## Guiding rule: outcome vs presentation

| Layer | Decides | Varies per game through | Godot type |
|---|---|---|---|
| **Core** (outcome) | RNG, strips, wins, wallet, state, save | Data (`SlotMath`, `SymbolDef`) and evaluator strategies | `RefCounted` / `Resource`, no nodes |
| **View** (presentation) | Reels, symbols, animations, sound, characters | `SlotSymbol` subclasses, inherited scenes, signal listeners, presentation steps | `Node` / scenes |
| **Game** (Kemet) | Art, math file, symbol scenes, Anubis | Nothing: it *is* the variation | Scenes + `.tres` |

The view reads a `SpinResult` and never changes it. So "symbol logic" is split in two:

- **What a symbol does to the outcome** (wild substitutes, scatter pays anywhere, bonus triggers) is *data* in the core, checked by the engine.
- **How it looks** (land, win, bonus intro) is the `SlotSymbol` subclass.

Why: in a land-based, real-money cabinet a test lab certifies the outcome code. If a scene script could change a win, every new symbol scene would need recertification. With the split, new symbols are art + data.

- Unity: plain C# classes for the rules, `MonoBehaviour`s only for the view.
- Flutter: domain layer (pure Dart, unit-tested) vs widgets.

## Target folder layout

```
addons/slot_kit/        shared by every game of the client
	core/               SlotMath, SymbolDef, SlotEngine, WinEvaluator*, SlotMachine,
	                    Wallet, GameStore, RandomSource, SpinResult
	view/               ReelSet, Reel (+ StripReel), ReelSequence (+ Staggered, Held, …),
	                    GameMode, SlotSymbol, SymbolSet, SlotPresenter, steps/
	test/
games/kemet/            only what makes Kemet Kemet
	kemet_5x3.tres, kemet_6x4.tres (modes), math/, kemet_symbols.tres, symbols/,
	kemet_game.tscn, anubis/, theme
```

- Flutter: a local package in a monorepo (melos). Unity: a UPM package with its own `.asmdef`.
- Start as a folder in this repo. Move it to its own repo (git submodule or Godot Asset Library format) only when a second game exists.
- Rule: `addons/slot_kit` never references anything in `games/`.

## Phase 0: finish the 6×4 change, data-driven

- `pays` per symbol has one value per count from 3 up to the reel count. The engine indexes `count - MIN_COUNT` and never assumes 3 values.
- Rows become data (`@export var rows` instead of `const ROWS`). Paylines become explicit `Array[PackedInt32Array]` (one row index per reel) instead of "each row is a line", so later games can have V-shaped and zigzag lines.
- `ReelSet` builds the `Reel` nodes from `reel_strips.size()`. Remove `Reel`…`Reel6` from `main.tscn`.
- ✓ `bet_levels = null` removed and `ROWS` set to 4 (uncommitted). Give reel 6 its own strip and run `tools/math_report.gd` again.
- `PayRow` loops over the pay array instead of `[5, 4, 3]`.
- Save: add `version` and a math hash. On a mismatch, refuse to resume (on a cabinet that's a tilt/error state, never a silent reset).
- `SlotMath.validate() -> PackedStringArray` (strip lengths, pay lengths, unknown symbol IDs), plus one test: `should_have_no_errors_when_kemet_math_is_validated`.

Blocked on: 6-of-a-kind pay values, and how 6×4 fits the frame art.

## Phase 1: reels, reel sequences and game modes

### Reel rework

As in `docs/reel-spin-plan.md` (Tween, recycled strip), with two changes:
- Sizes come from the row count, not from fixed animation keys.
- Cells hold `SlotSymbol` nodes (Phase 2), not bare textures.

### `Reel` and `ReelSequence`: inheritance for *how*, composition for *when*

Two different questions, two different tools:

| Question | Answered by | OOP tool |
|---|---|---|
| How does **one** reel move and land? | `Reel` subclasses | Inheritance (`@abstract class_name Reel`) |
| **When** does each reel start and stop, and what happens in between? | `ReelSequence` | Strategy (composition) |

A reel never knows about the other reels. If "the middle reel waits for the others" lived inside `Reel`, every reel type would have to know about every sequence, and each new game would mean a new subclass for each combination of the two.

- Unity: the reel is a component; the sequence is a separate director/coroutine that drives them (like `PlayableDirector` driving tracks).
- Flutter: each reel is an `AnimationController`; the sequence is the code that `await`s them (or a staggered animation with `Interval`s).

```gdscript
@abstract
class_name Reel
extends Control
## How one reel spins and lands. Doesn't know about other reels.

signal landed

@abstract func start() -> void
## Awaitable: returns when the reel is at rest on the given symbols.
@abstract func stop_on(symbols: PackedStringArray) -> void
```

Shared subclasses in the kit: `StripReel` (the scrolling strip), later `CascadeReel` (symbols drop in). A game-specific reel, like Kemet's middle bonus reel, extends one of them and overrides `stop_on()` to add its own animation.

```gdscript
@abstract
class_name ReelSequence
extends Resource
## Decides when each reel starts and stops. Gets the result, so it can react
## to it (anticipation), but never changes it.

@abstract func play(reels: Array[Reel], result: SpinResult) -> void
```

Sequences in the kit, picked in the inspector per game or mode:
- `StaggeredSequence`: all start, stop left to right with a delay (today's behaviour).
- `AllAtOnceSequence`.
- `HeldReelSequence`: stops every reel except the held ones (e.g. index 2), emits a signal, then spins and stops the held reels last. The held reel can be a custom `Reel` subclass with its own bonus animation.
- `AnticipationSequence`: slows the remaining reels down when 2 scatters have landed. Allowed because the outcome is already decided and the sequence only reads it.

The sequence is the first `PresentationStep` from Phase 3 (`ReelsStep` calls `await sequence.play(...)`) and emits `reel_stopped(reel)` for listeners.

Outcome rule still applies: if the middle reel is a *real* feature (its own strip, a multiplier or bonus symbol), that comes from the core math (its own strip in `SlotMath`, evaluated by the engine). The held reel only *shows* it, with suspense.

### Game modes (5×3, 6×4, …)

No custom scene per mode. A mode is **data**:

```gdscript
class_name GameMode
extends Resource

@export var math: SlotMath            # strips, rows, paylines, pays
@export var symbols: SymbolSet
@export var reel_scene: PackedScene   # which Reel subclass, per reel if needed
@export var sequence: ReelSequence
@export var layout: ReelLayout        # cell size, spacing, frame texture
```

- `ReelSet` builds the grid from the mode: reel count and rows from `math`, sizes from `layout`. Switching modes swaps the resource and rebuilds the reels.
- One game scene, many `.tres` files (`kemet_5x3.tres`, `kemet_6x4.tres`). Like a Unity prefab with different `ScriptableObject` configs, or one Flutter widget built from different config objects.
- Use a separate scene only when the *presentation* is really different (another frame, extra characters). Even then, make it an inherited scene of the base game scene, not a copy.
- Each mode has its own math, so each needs its own RTP report and its own certification. `validate()` (Phase 0) runs on every mode in the tests.
- The save stores the mode ID, so a restart resumes the spin in the right mode.

#### Choosing the mode

On a real cabinet the mode is **fixed per cabinet**: an operator setting, not a player choice. The demo copies that model instead of inventing a player feature:

- **Boot:** `SlotPresenter` loads the mode in this order: the saved operator choice, then a `--mode=6x4` command-line argument (`OS.get_cmdline_user_args()`, handy for testing both), then the game's `default_mode` export (5×3).
- **Operator menu (demo only):** a small settings panel behind a key (like a cabinet's operator/audit menu behind a key switch) lists the game's `GameMode`s. Like the rules screen, it opens only while `SlotMachine` is `IDLE`, so no spin is ever half-finished in the old mode.
- **Switching:** saves the new mode ID, then rebuilds `ReelSet` and the `SlotMachine` from the new mode. Credits carry over, and the bet goes back to the new mode's default if its bet levels differ. The mode ID is still saved with every spin, and a restore refuses a spin whose mode doesn't match (same check as the math hash).
- The operator menu lives in the kit's `view/` but is off by default (`@export var operator_menu_enabled := false`), so a real build simply doesn't include it.

## Phase 2: symbols

**Core data:** `SymbolDef` (`Resource`): `id`, `kind` (`REGULAR`, `WILD`, `SCATTER`, `BONUS`), `pays`. Replaces the `wild := "wild"` string and the loose `pays` dictionary.

**View base class** (GDScript has no interfaces; `@abstract` is already used by `RandomSource`):

```gdscript
@abstract
class_name SlotSymbol
extends Control
## How one symbol looks and animates. Never changes the outcome.

var id: String


## The reel stopped with this symbol visible. Scatters can play anticipation here.
func land() -> void:
	pass


## Awaited by the presenter, so the win sequence waits for it to finish.
@abstract func play_win(line_win: SpinResult.LineWin) -> void


func play_idle() -> void:
	pass
```

- Shared subclasses in the kit: `BasicSymbol` (today's `symbol.tscn` pulse), `WildSymbol` (expands over the reel), `ScatterSymbol` (land anticipation and bonus intro).
- Per-game symbols are **inherited scenes** (Godot's version of Unity prefab variants), e.g. `games/kemet/symbols/scarab_symbol.tscn` inherits `basic_symbol.tscn` and overrides only the art or one method.
- `SymbolSet` (`Resource`): `Dictionary[String, PackedScene]` from ID to scene, plus a light blur texture per ID for the spin. Replaces `symbol_textures` in `main.gd`.
- Performance: the spinning strip shows blur textures; real symbol scenes go only into visible cells at stop, taken from a pool (no `instantiate()` per spin).

## Phase 3: events and customization

Three channels, each for a different need:

1. **Core signals** on `SlotMachine` (facts about the outcome): `spin_started(result)`, `spin_finished(result)`, `bet_changed(line_bet)`, `feature_triggered(feature)`. ✓ `Wallet.balance_changed` already exists.
2. **Presenter signals** (what is on screen now): `reel_stopped(reel)`, `reels_stopped(result)`, `win_shown(line_win)`, `big_win(amount, tier)`, `presentation_finished(result)`.
3. **Awaitable steps.** Signals are fire-and-forget: they can't make the presenter *wait* for a 3-second bonus intro before paying. So `SlotPresenter` runs its `PresentationStep` children in scene order and awaits each one (`@abstract func run(result: SpinResult) -> void`). Kemet's scene: `ReelsStep → LineWinsStep → BigWinStep`. Another game reorders, removes or adds steps in its own scene, with no code change in the kit. Similar to Flutter interceptors or a Unity coroutine chain.

**Scoped signals, not an autoload event bus.** An autoload is global state (like a Unity static event or a Flutter global stream): a game and the attract mode, or two levels, would hear each other's events, and every test has to reset it. Godot's rule is "call down, signal up". Keep an autoload only for truly cabinet-wide things (door open, tilt, meters).

Result: `main.gd` becomes the shared `SlotPresenter`. Kemet's `_anubis.play("action")` moves into a small Anubis script in Kemet's scene, connected to `win_shown`.

## Phase 4: rule variety (strategy pattern in the core)

- `@abstract class_name WinEvaluator extends Resource` with `LinesEvaluator`, `WaysEvaluator` (243/1024/4096 ways) and `ScatterEvaluator`. `SlotMath.evaluators: Array[WinEvaluator]`.
- Features (free spins, pick bonus) become `SlotMachine` states, saved like `SPINNING` so a restart resumes mid-feature and pays once.
- `math_report.gd`: exact count for lines and ways, a seeded Monte Carlo run for features.

## Phase 5: prove the reuse with a second game

A small reskin in `games/<name>/` (for example 3×3, 5 lines, different symbols, one custom `SlotSymbol` subclass, a different step order), built only from data and scenes. Every change it forces inside `addons/slot_kit` is a leak to fix. That is the measurable answer to "is it reusable?".

## Production readiness (alongside the phases)

- **CI:** headless GUT and the math report on every push. Fail when the RTP leaves the target range.
- **RNG:** ✓ outcomes only come from `RandomSource`. `Reel.fill()` uses `pick_random()` for the blur only; keep it that way and say so in the code.
- **Save:** ✓ atomic write. Add a checksum and version. Keep meters (coin in/out, games played) in their own store.
- **Game recall:** ✓ a spin can be rebuilt from its stops. Keep the last N spins for a recall screen, which regulators ask for.
- **Slam stop / skip:** input during the presentation jumps to the final state (easy after Phase 1 and Phase 3).
- **Logging:** the Phase 3 signals feed an event log without touching game code.
- **Screens:** cabinet resolutions and aspect ratios (stretch mode, safe areas).

## Open decisions

1. 6-of-a-kind pays and the 6×4 layout (Phase 0).
2. Presentation steps as child `Node`s (easy access to scene nodes, order visible in the scene tree) or `Resource`s (reusable between scenes). Leaning towards `Node`s.
3. Create `addons/slot_kit/` now or after the second game. Leaning towards a folder now and a separate repo later.
