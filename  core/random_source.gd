@abstract
class_name RandomSource
extends RefCounted
## Where the game gets its random numbers. Tests and development use
## SeededRandomSource; a cabinet build plugs the certified RNG in here.


## Returns a whole number from 0 to max_exclusive - 1, each equally likely.
@abstract func next_int(max_exclusive: int) -> int
