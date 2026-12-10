extends GutTest
## SlotEngine pays lines from a small hand-made math, so every expected win
## can be checked by hand.

var _engine: SlotEngine


func before_each() -> void:
	var math := SlotMath.new()
	math.line_bet = 10
	math.pays = {
		"ankh": PackedInt32Array([2, 5, 10]),
		"eye": PackedInt32Array([4, 10, 25]),
		"wild": PackedInt32Array([10, 40, 100]),
	}
	var strip := PackedStringArray(["ankh", "eye", "wild", "eye"])
	math.reel_strips = [strip, strip, strip, strip, strip]
	_engine = SlotEngine.new(math, SeededRandomSource.new(1))


func test_should_pay_three_of_a_kind_when_line_breaks_on_fourth_reel() -> void:
	var line_win := _engine.evaluate_line(PackedStringArray(["ankh", "ankh", "ankh", "eye", "ankh"]), 10)

	assert_eq(line_win.count, 3)
	assert_eq(line_win.amount, 20)


func test_should_count_wild_as_match_when_line_starts_with_wild() -> void:
	var line_win := _engine.evaluate_line(PackedStringArray(["wild", "eye", "eye", "ankh", "ankh"]), 10)

	assert_eq(line_win.symbol, "eye")
	assert_eq(line_win.amount, 40)


func test_should_wrap_around_strip_when_stop_is_near_the_end() -> void:
	var result := _engine.evaluate(PackedInt32Array([3, 3, 3, 3, 3]), 10)

	# Stop 3 shows strip positions 3, 0, 1: eye, ankh, eye on every reel.
	assert_eq(result.grid[0], PackedStringArray(["eye", "ankh", "eye"]))
	# Two rows of 5 eyes (250 each) and one of 5 ankhs (100).
	assert_eq(result.total_win(), 600)
