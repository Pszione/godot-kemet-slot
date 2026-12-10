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


## What 3, 4 and 5 of a symbol pay, in credits at the current line bet.
func line_pays(symbol: String) -> PackedInt32Array:
	var credits := PackedInt32Array()
	for multiplier in pays[symbol]:
		credits.append(multiplier * line_bet)
	return credits


## Symbol IDs from the biggest 5-of-a-kind pay to the smallest.
func symbols_by_top_pay() -> PackedStringArray:
	var symbols := pays.keys()
	symbols.sort_custom(func(a: String, b: String) -> bool: return pays[a][2] > pays[b][2])
	return PackedStringArray(symbols)