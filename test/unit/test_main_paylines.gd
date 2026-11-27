extends GutTest
## Payout logic in main.gd, tested on the real main scene.
## Each test sets the visible symbols itself, so the random fill() doesn't matter.

const MAIN_SCENE := preload("res://main.tscn")
const ANKH := preload("res://PNG/symbols/high/high_ankh.png")
const EYE := preload("res://PNG/symbols/high/high_eye.png")
const NECKLACE := preload("res://PNG/symbols/high/high_necklace.png")
const SCARAB := preload("res://PNG/symbols/high/high_scarab.png")
const WILD := preload("res://PNG/symbols/wild/wild.png")

## Visible rows start at this Strip child (see reel.gd get_symbol).
const FIRST_VISIBLE_CELL := 6

var _main: Control


func before_each() -> void:
	_main = add_child_autofree(MAIN_SCENE.instantiate())


func test_should_count_three_when_line_breaks_on_fourth_reel() -> void:
	_set_row(1, [ANKH, ANKH, ANKH, EYE, ANKH])

	assert_eq(_main.count_line(1), 3)


func test_should_count_wild_as_match_when_line_starts_with_wild() -> void:
	_set_row(0, [WILD, EYE, EYE, SCARAB, SCARAB])

	assert_eq(_main.count_line(0), 3)


func test_should_pay_line_bet_times_multiplier_when_one_row_wins() -> void:
	_set_row(0, [ANKH, ANKH, ANKH, ANKH, EYE])
	_set_row(1, [EYE, SCARAB, EYE, SCARAB, EYE])
	_set_row(2, [NECKLACE, ANKH, NECKLACE, ANKH, NECKLACE])

	# line_bet 10 x 4-of-a-kind multiplier 5.
	assert_eq(_main.pay(), 50)


func _set_row(row: int, textures: Array[Texture2D]) -> void:
	var reels := _main.get_node("%Reels").get_children()
	for i in reels.size():
		reels[i].get_node("Strip").get_child(FIRST_VISIBLE_CELL + row).texture = textures[i]
