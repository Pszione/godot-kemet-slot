class_name SpinResult
extends RefCounted
## The outcome of one spin: where each reel stopped, which symbols are
## visible, and which lines won. Built by SlotEngine.


## One winning payline.
class LineWin:
	var row: int
	var symbol: String
	var count: int
	var amount: int

	func _init(row_index: int, symbol_id: String, matched: int, credits: int) -> void:
		row = row_index
		symbol = symbol_id
		count = matched
		amount = credits


var stops := PackedInt32Array()
## Visible symbols per reel, top row first.
var grid: Array[PackedStringArray] = []
var line_wins: Array[LineWin] = []
## The line bet this spin was played at; every win is a multiple of it.
var line_bet := 0


func total_win() -> int:
	var total := 0
	for win in line_wins:
		total += win.amount
	return total
