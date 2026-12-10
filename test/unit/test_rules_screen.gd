extends GutTest
## The rules screen builds its pay table from SlotMath: symbols from the biggest
## pay down, amounts in credits (multiplier x line bet), not raw multipliers.

const RULES_SCENE := preload("res://scenes/rules/rules_screen.tscn")
const ANKH := preload("res://PNG/symbols/high/high_ankh.png")
const EYE := preload("res://PNG/symbols/high/high_eye.png")
const WILD := preload("res://PNG/symbols/wild/wild.png")


func test_should_list_symbols_from_biggest_pay_in_credits_when_set_up() -> void:
	var math := SlotMath.new()
	math.line_bet = 10
	math.pays = {
		"ankh": PackedInt32Array([2, 5, 10]),
		"wild": PackedInt32Array([10, 40, 100]),
		"eye": PackedInt32Array([4, 10, 25]),
	}
	var rules: RulesScreen = add_child_autofree(RULES_SCENE.instantiate())

	rules.setup(math, {"ankh": ANKH, "eye": EYE, "wild": WILD}, 10)

	var rows := rules.get_node("%PayGrid").get_children()
	assert_eq(rows.size(), 3)
	assert_eq((rows[0].get_node("%Icon") as TextureRect).texture, WILD)
	assert_eq((rows[0].get_node("%Pays") as Label).text, "5×  1000\n4×  400\n3×  100")
	assert_eq((rows[2].get_node("%Icon") as TextureRect).texture, ANKH)
