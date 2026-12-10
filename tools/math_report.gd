extends SceneTree
## Prints the exact return to player (RTP) of the game math: every symbol
## combination on one line, weighted by how often it appears on the strips.
## Run from the project folder: godot --headless -s tools/math_report.gd

const MATH_PATH := "res://core/kemet_math.tres"

var _engine: SlotEngine
## Per reel: symbol ID -> how many times it appears on the strip.
var _reel_counts: Array[Dictionary] = []
var _paid := 0
var _hits := 0
var _line_bet := 0


func _initialize() -> void:
	var math: SlotMath = load(MATH_PATH)
	_engine = SlotEngine.new(math, SeededRandomSource.new(1))
	_line_bet = math.line_bet
	var combinations := 1
	for strip in math.reel_strips:
		combinations *= strip.size()
		var counts := {}
		for symbol in strip:
			counts[symbol] = counts.get(symbol, 0) + 1
		_reel_counts.append(counts)
	_walk(0, PackedStringArray(), 1)
	print("Combinations per line: %d" % combinations)
	print("RTP: %.4f%%" % (100.0 * _paid / (combinations * math.line_bet)))
	print("Line hit rate: %.4f%%" % (100.0 * _hits / combinations))
	quit()


## Tries every symbol on each reel; weight = combinations giving this line.
func _walk(reel: int, line: PackedStringArray, weight: int) -> void:
	if reel == _reel_counts.size():
		var line_win := _engine.evaluate_line(line, _line_bet)
		if line_win:
			_paid += weight * line_win.amount
			_hits += weight
		return
	for symbol: String in _reel_counts[reel]:
		var next := line.duplicate()
		next.append(symbol)
		_walk(reel + 1, next, weight * _reel_counts[reel][symbol])
