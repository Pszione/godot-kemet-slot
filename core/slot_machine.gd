class_name SlotMachine
extends RefCounted
## The game's state machine. Takes the bet and picks the outcome in one saved
## step (SPINNING), then pays it in another (back to IDLE). A restart in the
## middle resumes the same spin and pays it exactly once.

enum State {IDLE, SPINNING}

var state := State.IDLE
var wallet: Wallet
## Credits bet on each line. The spin bet is this times the number of lines.
var line_bet: int
## The spin being shown while SPINNING.
var current: SpinResult

var _engine: SlotEngine
var _store: GameStore


func _init(engine: SlotEngine, store: GameStore, start_balance: int, start_line_bet: int) -> void:
	_engine = engine
	_store = store
	line_bet = start_line_bet
	wallet = Wallet.new(start_balance, _spin_bet())
	_restore()


## Takes the bet and decides the outcome. Returns null if a spin can't start.
func start_spin() -> SpinResult:
	if state != State.IDLE or not wallet.can_spin():
		return null
	wallet.place_bet()
	current = _engine.spin(line_bet)
	state = State.SPINNING
	_save()
	return current


## Pays the current spin after the reels have shown it.
func finish_spin() -> void:
	if state != State.SPINNING:
		return
	wallet.add_win(current.total_win())
	state = State.IDLE
	_save()


## Changes the line bet between spins. Returns false while a spin is running.
func set_line_bet(value: int) -> bool:
	if state != State.IDLE:
		return false
	line_bet = value
	wallet.bet = _spin_bet()
	_save()
	return true


func _spin_bet() -> int:
	return line_bet * SlotMath.ROWS


func _save() -> void:
	_store.save({
		"state": state,
		"balance": wallet.balance,
		"line_bet": line_bet,
		"stops": Array(current.stops) if state == State.SPINNING else [],
	})


func _restore() -> void:
	var data := _store.load_data()
	if data.is_empty():
		return
	wallet.balance = int(data["balance"])
	line_bet = int(data.get("line_bet", line_bet))
	wallet.bet = _spin_bet()
	if int(data["state"]) == State.SPINNING:
		current = _engine.evaluate(PackedInt32Array(data["stops"]), line_bet)
		state = State.SPINNING
