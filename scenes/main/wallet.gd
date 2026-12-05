class_name Wallet
extends RefCounted

signal balance_changed(balance: int)

var balance: int:
	set(value):
		balance = value
		balance_changed.emit(balance)
var bet: int

func _init(start_balance: int, spin_bet: int) -> void:
	balance = start_balance
	bet = spin_bet
	
func can_spin() -> bool:
	return balance >= bet
	
func place_bet() -> void:
	assert(can_spin(), "Not enough balance for the bet.")
	balance -= bet

func add_win(amount: int) -> void:
	balance += amount
