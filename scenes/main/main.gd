extends Control
## Game root: spins the reels and pays the 3 horizontal lines, left to right.

## Matching symbols in a line -> line bet multiplier.
const PAYS: Dictionary[int, int] = {3: 2, 4: 5, 5: 10}
## Seconds all reels spin before the first one stops.
const SPIN_TIME := 0.8
## Seconds between each reel stopping.
const STOP_DELAY := 0.25

## Symbol that matches any other symbol.
@export var wild: Texture2D

var line_bet := 10

@onready var _reels: HBoxContainer = %Reels
@onready var _spin_button: Button = %SpinButton
@onready var _anubis: AnimatedSprite2D = %Anubis


func spin() -> void:
	var reels := _reels.get_children()
	for reel: Reel in reels:
		reel.spin()
	await get_tree().create_timer(SPIN_TIME).timeout
	for reel: Reel in reels:
		reel.stop()
		await get_tree().create_timer(STOP_DELAY).timeout


## Highlights the winning symbols and returns the total win of all rows.
func pay() -> int:
	var win := 0
	for row in Reel.VISIBLE_ROWS:
		var count := count_line(row)
		if count >= 3:
			win += line_bet * PAYS[count]
			for i in count:
				(_reels.get_child(i) as Reel).highlight(row)
	if win > 0:
		_anubis.play("action")
	return win


## Returns how many symbols match from the leftmost reel. Wilds match anything.
func count_line(row: int) -> int:
	var target: Texture2D = null
	var count := 0
	for reel: Reel in _reels.get_children():
		var symbol := reel.get_symbol(row)
		if symbol != wild:
			if target == null:
				target = symbol
			elif symbol != target:
				break
		count += 1
	return count


func _on_spin_button_pressed() -> void:
	_spin_button.disabled = true
	await spin()
	var win := pay()
	print("Win: ", win)
	_spin_button.disabled = false


func _on_anubis_animation_finished() -> void:
	_anubis.play("idle")
