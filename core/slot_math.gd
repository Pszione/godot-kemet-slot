class_name SlotMath
extends Resource
## Everything that decides the return to player: reel strips, pays and bet.
## Kept as data so it can be reviewed, versioned and hashed apart from code.

## Visible rows; each row is one payline.
const ROWS := 3

## One strip of symbol IDs per reel. A stop index is the strip position
## shown in the top row; the next two positions fill the rows below.
@export var reel_strips: Array[PackedStringArray] = []
## Symbol ID -> line bet multiplier for 3, 4 and 5 of a kind.
@export var pays: Dictionary[String, PackedInt32Array] = {}
## Symbol that matches any other symbol.
@export var wild := "wild"
@export var line_bet := 10


func spin_bet() -> int:
	return line_bet * ROWS