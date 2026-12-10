extends GutTest
## SlotMachine recovery: a spin interrupted before payout resumes with the same
## stops and is paid exactly once. Every strip is all ankh, so every spin pays
## 3 lines x 10 x 10 = 300.

const SAVE_PATH := "user://test_machine_state.json"

var _math: SlotMath


func before_each() -> void:
	GameStore.new(SAVE_PATH).clear()
	_math = SlotMath.new()
	_math.line_bet = 10
	_math.pays = {"ankh": PackedInt32Array([2, 5, 10])}
	var strip := PackedStringArray(["ankh", "ankh", "ankh", "ankh", "ankh", "ankh", "ankh", "ankh"])
	_math.reel_strips = [strip, strip, strip, strip, strip]


func after_each() -> void:
	GameStore.new(SAVE_PATH).clear()


func test_should_resume_same_spin_when_restarted_before_payout() -> void:
	var spin := _new_machine(7).start_spin()

	var restarted := _new_machine(99)

	assert_eq(restarted.state, SlotMachine.State.SPINNING)
	assert_eq(restarted.current.stops, spin.stops)
	assert_eq(restarted.wallet.balance, 970)


func test_should_pay_once_when_finish_is_called_twice() -> void:
	var machine := _new_machine(7)
	machine.start_spin()

	machine.finish_spin()
	machine.finish_spin()

	assert_eq(machine.wallet.balance, 1270)
	assert_eq(_new_machine(99).wallet.balance, 1270, "the paid balance should be saved")

func test_should_pay_at_chosen_bet_when_restarted_mid_spin() -> void:
	var machine := _new_machine(7)
	machine.set_line_bet(2)
	machine.start_spin()

	var restarted := _new_machine(99)
	restarted.finish_spin()

	# Spin bet 2 x 3 lines = 6. Each line pays 2 x 10 = 20, three lines = 60.
	assert_eq(restarted.wallet.balance, 1054)


func test_should_not_change_bet_when_spinning() -> void:
	var machine := _new_machine(7)
	machine.start_spin()

	assert_false(machine.set_line_bet(2))
	assert_eq(machine.line_bet, 10)

## A different seed per "boot" proves a restart doesn't pick a new outcome.
func _new_machine(seed_value: int) -> SlotMachine:
	var engine := SlotEngine.new(_math, SeededRandomSource.new(seed_value))
	return SlotMachine.new(engine, GameStore.new(SAVE_PATH), 1000, 10)
