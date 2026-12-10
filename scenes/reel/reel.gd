class_name Reel
extends Control
## One reel: a clipped strip of 9 symbol cells scrolled by the "spin" and "stop"
## animations. The visible rows are the last 3 cells; the first 3 cells mirror
## them so the looping spin animation has no visible seam.

## Strip child index of the top visible row (rows 0–2 are cells 6–8).
const FIRST_VISIBLE_CELL := 6
const VISIBLE_ROWS := 3

@export var symbols: Array[Texture2D]

@onready var _strip: VBoxContainer = $Strip
@onready var _animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	fill()


## Fills every cell with a random picture for the spinning blur, then mirrors
## the visible rows into the top buffer cells. Display only: the outcome
## comes from SlotEngine.
func fill() -> void:
	var cells := _strip.get_children()
	for cell: TextureRect in cells:
		cell.texture = symbols.pick_random()
	for row in VISIBLE_ROWS:
		cells[row].texture = cells[FIRST_VISIBLE_CELL + row].texture


func spin() -> void:
	fill()
	_animation_player.play("spin")


## func stop() -> void:
##	_animation_player.play("stop")

## func get_symbol(row: int) -> Texture2D:
##	return _cell(row).texture

## Puts the result in the visible rows (and their mirror cells), 
## then plays the stop bounce. The reel never decides what it shows.
func stop_on(textures: Array[Texture2D]) -> void:
	var cells := _strip.get_children()
	for row in VISIBLE_ROWS:
		cells[FIRST_VISIBLE_CELL + row].texture = textures[row]
		cells[row].texture = textures[row]
	_animation_player.play("stop")


func highlight(row: int) -> void:
	_cell(row).get_node("AnimationPlayer").play("win")


func _cell(row: int) -> TextureRect:
	return _strip.get_child(FIRST_VISIBLE_CELL + row)
