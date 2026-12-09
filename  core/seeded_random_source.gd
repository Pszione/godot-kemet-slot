class_name SeededRandomSource
extends RandomSource
## Godot's built-in generator. Fine for development and tests (a fixed seed
## repeats the same spins); not a certified RNG.

var _rng := RandomNumberGenerator.new()

## A negative seds means "random seed".
func _init(seed_value: int = -1) -> void:
    if seed_value >= 0:
        _rng.seed = seed_value
    else:
        _rng.randomize()

func next_int(max_exclusive: int) -> int:
    return _rng.randi_range(0, max_exclusive - 1)
