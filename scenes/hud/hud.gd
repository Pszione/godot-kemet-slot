class_name Hud
extends Control

## Bottom bar: shows balance, bet and win, and owns the Spin button.
## Display only. The money rules live in Wallet and main.gd.

signal spin_pressed
signal rules_pressed
signal bet_down_pressed
signal bet_up_pressed


## Seconds the win takes to count up.
const WIN_COUNT_TIME := 0.6

var _win_tween: Tween

@onready var _balance_value: Label = %BalanceValue
@onready var _bet_value: Label = %BetValue
@onready var _win_value: Label = %WinValue
@onready var _spin_button: Button = %SpinButton
@onready var _bet_down_button: Button = %BetDownButton
@onready var _bet_up_button: Button = %BetUpButton


func set_balance(balance: int) -> void:
	_balance_value.text = str(balance)

func set_bet(bet: int) -> void:
	_bet_value.text  = str(bet)

func set_spin_enabled(enabled: bool) -> void:
	_spin_button.disabled = not enabled
	
func set_bet_enabled(can_lower: bool, can_raise: bool) -> void:
	_bet_down_button.disabled = not can_lower
	_bet_up_button.disabled = not can_raise

## Counts the win label up from 0. A win of 0 just clears it.
func show_win(amount: int) -> void:
	if _win_tween:
		_win_tween.kill()
	_set_win_text(0)
	if amount == 0:
		return
	_win_tween = create_tween()
	_win_tween.tween_method(_set_win_text, 0, amount, WIN_COUNT_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _set_win_text(value: int) -> void:
	_win_value.text = str(value)

func _on_spin_button_pressed() -> void:
	spin_pressed.emit()


func _on_rules_button_pressed() -> void:
	rules_pressed.emit()


func _on_bet_up_button_pressed() -> void:
	bet_up_pressed.emit()

func _on_bet_down_button_pressed() -> void:
	bet_down_pressed.emit()
