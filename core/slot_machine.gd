class_name SlotMachine
extends RefCounted
## The game's state machine. Takes the bet and picks the outcome in one saved
## step (SPINNING), then pays it in another (back to IDLE). A restart in the
## middle resumes the same spin and pays it exactly once.

enum State {IDLE, SPINNING}

var state := State.IDLE
var wallet: Wallet
## The spin being shown while SPINNING.
var current: SpinResult

var _engine: SlotEngine
var _store: GameStore


func _init(engine: SlotEngine, store: GameStore, start_balance: int, bet: int) -> void:
	_engine = engine
	_store = store
	wallet = Wallet.new(start_balance, bet)
	_restore()


## Takes the bet and decides the outcome. Returns null if a spin can't start.
func start_spin() -> SpinResult:
	if state != State.IDLE or not wallet.can_spin():
		return null
	wallet.place_bet()
	current = _engine.spin()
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


func _save() -> void:
	_store.save({
		"state": state,
		"balance": wallet.balance,
		"stops": Array(current.stops) if state == State.SPINNING else [],
	})


func _restore() -> void:
	var data := _store.load_data()
	if data.is_empty():
		return
	wallet.balance = int(data["balance"])
	if int(data["state"]) == State.SPINNING:
		current = _engine.evaluate(PackedInt32Array(data["stops"]))
		state = State.SPINNING
