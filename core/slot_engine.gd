class_name SlotEngine
extends RefCounted
## Decides every outcome: picks one stop per reel strip, then pays the visible
## symbols from the pay table. No nodes and no textures, so it can be tested
## (and certified) on its own.

var _math: SlotMath
var _random: RandomSource


func _init(math: SlotMath, random: RandomSource) -> void:
	_math = math
	_random = random


func spin(line_bet: int) -> SpinResult:
	var stops := PackedInt32Array()
	for strip in _math.reel_strips:
		stops.append(_random.next_int(strip.size()))
	return evaluate(stops, line_bet)


## Builds the whole result for given stops. Also rebuilds a saved spin.
func evaluate(stops: PackedInt32Array, line_bet: int) -> SpinResult:
	var result := SpinResult.new()
	result.stops = stops
	result.line_bet = line_bet
	for reel in _math.reel_strips.size():
		result.grid.append(_window(_math.reel_strips[reel], stops[reel]))
	for row in SlotMath.ROWS:
		var line := PackedStringArray()
		for reel_rows in result.grid:
			line.append(reel_rows[row])
		var line_win := evaluate_line(line, line_bet, row)
		if line_win:
			result.line_wins.append(line_win)
	return result


## Pays one line's symbols, left to right. Returns null when it doesn't win.
func evaluate_line(symbols: PackedStringArray, line_bet: int, row: int = 0) -> SpinResult.LineWin:
	var target := ""
	var count := 0
	for symbol in symbols:
		if symbol != _math.wild:
			if target.is_empty():
				target = symbol
			elif symbol != target:
				break
		count += 1
	if count < 3:
		return null
	if target.is_empty():
		target = _math.wild
	var amount := line_bet * _math.pays[target][count - 3]
	return SpinResult.LineWin.new(row, target, count, amount)


## The symbols visible on one reel: the stop and the next rows, wrapping.
func _window(strip: PackedStringArray, stop: int) -> PackedStringArray:
	var rows := PackedStringArray()
	for row in SlotMath.ROWS:
		rows.append(strip[(stop + row) % strip.size()])
	return rows
