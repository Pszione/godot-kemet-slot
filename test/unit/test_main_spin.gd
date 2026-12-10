extends GutTest
## main.gd money flow: the Wallet <-> HUD wiring and the Spin button lock.
## Uses the real main scene and checks only what the player sees on the HUD.

const MAIN_SCENE := preload("res://scenes/main/main.tscn")
## Longer than a full spin (SPIN_TIME + 5 x STOP_DELAY = 2.05 s).
const MAX_SPIN_WAIT := 3.0

const SAVE_PATH := "user://test_main_state.json"

var _hud: Hud


func before_each() -> void:
	GameStore.new(SAVE_PATH).clear()
	var main: Control = MAIN_SCENE.instantiate()
	main.save_path = SAVE_PATH
	add_child_autofree(main)
	_hud = main.get_node("%Hud")


func after_each() -> void:
	GameStore.new(SAVE_PATH).clear()


func test_should_show_start_balance_and_bet_when_ready() -> void:
	assert_eq(_label_text("%BalanceValue"), "1000")
	assert_eq(_label_text("%BetValue"), "30")


func test_should_charge_bet_and_lock_spin_until_reels_stop_when_spin_pressed() -> void:
	var spin_button: Button = _hud.get_node("%SpinButton")

	_hud.spin_pressed.emit()

	assert_eq(_label_text("%BalanceValue"), "970")
	assert_true(spin_button.disabled, "Spin should be locked while the reels spin")
	var unlocked: bool = await wait_until(func() -> bool: return not spin_button.disabled, MAX_SPIN_WAIT)
	assert_true(unlocked, "Spin should unlock after the reels stop")

func test_should_spin_when_space_is_pressed() -> void:
	_press_space()
	await wait_process_frames(2)

	assert_eq(_label_text("%BalanceValue"), "970")


func test_should_not_spin_when_space_is_pressed_while_rules_are_open() -> void:
	_hud.rules_pressed.emit()

	_press_space()
	await wait_process_frames(2)

	assert_eq(_label_text("%BalanceValue"), "1000")


func _press_space() -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_SPACE
	event.pressed = true
	Input.parse_input_event(event)

func _label_text(unique_name: String) -> String:
	return (_hud.get_node(unique_name) as Label).text
