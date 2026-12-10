extends Control
## Game root: shows what the SlotMachine decides. Holds no game rules.

## Seconds all reels spin before the first one stops.
const SPIN_TIME := 0.8
## Seconds between each reel stopping.
const STOP_DELAY := 0.25
const START_BALANCE := 1000
var _math: SlotMath = preload("res://core/kemet_math.tres")

## Picture shown for each symbol ID in the math data.
@export var symbol_textures: Dictionary[String, Texture2D] = {}

## Where the machine state is saved. Tests point it at their own file.
var save_path := GameStore.DEFAULT_PATH

var _machine: SlotMachine

@onready var _reels: HBoxContainer = %Reels
@onready var _anubis: AnimatedSprite2D = %Anubis
@onready var _hud: Hud = %Hud
@onready var _rules: RulesScreen = %RulesScreen

func _ready() -> void:
	var engine := SlotEngine.new(_math, SeededRandomSource.new())
	_machine = SlotMachine.new(engine, GameStore.new(save_path), START_BALANCE, _math.line_bet)
	_machine.wallet.balance_changed.connect(_on_wallet_balance_changed)
	_hud.set_bet(_machine.wallet.bet)
	_hud.set_balance(_machine.wallet.balance)
	if _machine.state == SlotMachine.State.SPINNING:
		_play(_machine.current)
	else:
		_update_controls()

## Spins the reels to the result, then lets the machine pay it.
func _play(result: SpinResult) -> void:
	_update_controls()
	_hud.show_win(0)
	await _spin_reels(result)
	_show_wins(result)
	_machine.finish_spin()
	_hud.show_win(result.total_win())
	_update_controls()


func _spin_reels(result: SpinResult) -> void:
	var reels := _reels.get_children()
	for reel: Reel in reels:
		reel.spin()
	await get_tree().create_timer(SPIN_TIME).timeout
	for i in reels.size():
		(reels[i] as Reel).stop_on(_textures(result.grid[i]))
		await get_tree().create_timer(STOP_DELAY).timeout


func _show_wins(result: SpinResult) -> void:
	for line_win in result.line_wins:
		for i in line_win.count:
			(_reels.get_child(i) as Reel).highlight(line_win.row)
	if not result.line_wins.is_empty():
		_anubis.play("action")


func _textures(symbols: PackedStringArray) -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for symbol in symbols:
		textures.append(symbol_textures[symbol])
	return textures


func _on_hud_spin_pressed() -> void:
	var result := _machine.start_spin()
	if result:
		_play(result)


func _on_wallet_balance_changed(balance: int) -> void:
	_hud.set_balance(balance)


func _on_anubis_animation_finished() -> void:
	_anubis.play("idle")

## Space (the "spin" action) spins like the SPIN button, unless the rules are open.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("spin") and not _rules.visible:
		get_viewport().set_input_as_handled()
		_on_hud_spin_pressed()
		
## The rules can be read any time the reels aren't moving.
func _on_hud_rules_pressed() -> void:
	if _machine.state == SlotMachine.State.IDLE:
		_rules.setup(_math, symbol_textures, _machine.line_bet)
		_rules.open()

## Enables SPIN and the bet buttons only when they can do something.
func _update_controls() -> void:
	var idle := _machine.state == SlotMachine.State.IDLE
	var level := _math.bet_levels.find(_machine.line_bet)
	_hud.set_spin_enabled(idle and _machine.wallet.can_spin())
	_hud.set_bet_enabled(idle and level > 0, idle and level < _math.bet_levels.size() - 1)


## Moves one bet level down (-1) or up (+1), staying within the levels.
func _change_bet(step: int) -> void:
	var levels := _math.bet_levels
	var level := clampi(levels.find(_machine.line_bet) + step, 0, levels.size() - 1)
	if _machine.set_line_bet(levels[level]):
		_hud.set_bet(_machine.wallet.bet)
		_update_controls()


func _on_hud_bet_down_pressed() -> void:
	_change_bet(-1)


func _on_hud_bet_up_pressed() -> void:
	_change_bet(1)
