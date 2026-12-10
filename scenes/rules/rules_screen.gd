class_name RulesScreen
extends Control
## Pay table and rules, built from the game's SlotMath, so this screen can never
## disagree with what the engine pays. Opens over the game and blocks its input.

signal closed

const PAY_ROW_SCENE := preload("res://scenes/rules/pay_row.tscn")
## Seconds to fade in and out.
const FADE_TIME := 0.2

@onready var _pay_grid: GridContainer = %PayGrid
@onready var _rules_text: RichTextLabel = %RulesText


func _ready() -> void:
	hide()

## Builds the pay table and rules from the math. Call once, before opening.
func setup(math: SlotMath, textures: Dictionary[String, Texture2D]) -> void:
	for child in _pay_grid.get_children():
		_pay_grid.remove_child(child)
		child.queue_free()
	for symbol in math.symbols_by_top_pay():
		var row: PayRow = PAY_ROW_SCENE.instantiate()
		_pay_grid.add_child(row)
		row.show_pays(textures[symbol], math.line_pays(symbol))
	_rules_text.text = _rules_bbcode(math)


func open() -> void:
	show()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, FADE_TIME)
	# Nothing focused: no outline for mouse players, and Enter can't press a
	# button behind this screen. Tab still moves focus to CLOSE.
	get_viewport().gui_release_focus()


func close() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	await tween.finished
	hide()
	closed.emit()


## Hidden nodes still get input, so check visible first.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _rules_bbcode(math: SlotMath) -> String:
	var rules := PackedStringArray([
		"Each spin bets %d credits: %d lines × %d credits." % [math.spin_bet(), SlotMath.ROWS, math.line_bet],
		"Each row is a line. A line pays when 3 or more matching symbols run from the first reel, left to right.",
		"Each line pays once. Wins on different lines are added together.",
		"WILD matches every symbol. A line of only WILDs pays the WILD pays.",
		"All pays are in credits.",
		"Malfunction voids all pays and plays.",
	])
	return "[ul]%s[/ul]" % "\n".join(rules)


func _on_close_button_pressed() -> void:
	close()
