# Reel spin rework plan

Status: **planned** (not implemented). The current reel is still the tutorial version (step 6).

## Why change it

`reel.tscn` drives the spin with two `AnimationPlayer` clips that animate `Strip:position:y`.

| Clip | Keys (y) | Problem |
|---|---|---|
| `spin` (0.45 s, loop) | -906 → 0, linear | No acceleration: full speed (~2000 px/s) on the first frame. |
| `stop` (0.3 s) | -836 → -926 → -906, linear | 1) Jumps to -836 from wherever the loop was (a clip starts at its first key, not at the current value). 2) Bounces **against** the spin direction: the spin moves down (y increases) but the stop moves up 90 px, then settles down 20 px. 3) No easing. |

Also: `fill()` randomizes all cells when the spin starts, so the visible symbols swap instantly.

## Rule of thumb: which animation tool

| Godot | Use when the motion is… | Flutter | Unity |
|---|---|---|---|
| `AnimationPlayer` | Fixed, set up in the editor, the same every time | Hard-coded `TweenSequence` | Animator / AnimationClip |
| `Tween` (`create_tween()`) | Built at runtime from values known only then | `AnimationController` + `CurveTween` | DOTween / LeanTween |
| `_process(delta)` | Continuous, with per-frame state | `Ticker` | `Update()` |

Keep `AnimationPlayer` for the symbol `win` pulse. Move the reel spin to code.

## Target design (`reel.gd`)

A recycled infinite strip (like `ListView.builder` or object pooling):

1. **Strip:** about 4 cells (3 visible + 1 buffer) instead of 9.
2. **Spin:** in `_process`, `offset += speed * delta`. Each time a full cell has scrolled past (`offset >= CELL_HEIGHT`), subtract `CELL_HEIGHT`, shift each texture down one cell and put a random symbol in the top cell.
3. **Start:** tween `speed` from 0 (or slightly negative, for a wind-up) to `MAX_SPEED`.
4. **Stop:** `stop(result: Array[Texture2D])`. After the call, cells entering from the top come from `result` instead of random picks. When the last result cell is in place, set speed to 0 and tween to rest **from the current position**:

```gdscript
var tween := create_tween()
tween.tween_property($Strip, "position:y", REST_Y, 0.35) \
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
await tween.finished
```

`TRANS_BACK` + `EASE_OUT` overshoots in the direction of travel, then settles (like `Curves.easeOutBack` / DOTween `Ease.OutBack`).

### Benefits
- No jump at stop, and the bounce goes the right way.
- Stops can be staggered with any delay, and slam stop is easy.
- The result is passed in, so the outcome logic can live in a pure, unit-testable class.

### Costs and notes
- About 40 lines of code replace the two clips. `reel.tscn` changes (fewer cells, `spin`/`stop` clips removed).
- `tools/catch_up/` regenerates the old reel. Don't run `step_06`+ after this change (or update `catch_up.gd`).
- Done: `class_name Reel` and `Reel.FIRST_VISIBLE_CELL` / `VISIBLE_ROWS` exist; update them (and the tests that use them) with the new layout.
- Add named constants (`CELL_HEIGHT`, `MAX_SPEED`, `REST_Y`) instead of magic numbers.

## Related backlog
- Tutorial step 10: balance and win labels (`catch_up.gd` already has an unused `_label()` helper).
- Move `pay`/`count_line` into a `RefCounted` class that works on symbol IDs, and unit-test it.
- `SymbolData` resource (id, texture, payout, weight) instead of comparing textures. Wild is currently 1 in 5.
- Delete the leftover `new_gd_script.gd`. Run `git init` and add `.DS_Store` to `.gitignore`.
- Unused art: big-win popup, `logo_short`, `reel_frame_empty`, `*_no_frame` symbols, `anubis_frame`.
