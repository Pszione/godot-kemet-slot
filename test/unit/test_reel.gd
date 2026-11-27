extends GutTest
## reel.gd fill() invariant that the looping spin animation relies on.

const REEL_SCENE := preload("res://scenes/reel/reel.tscn")


func test_should_mirror_visible_cells_into_top_buffer_when_filled() -> void:
	var reel: Reel = add_child_autofree(REEL_SCENE.instantiate())

	reel.fill()

	var cells := reel.get_node("Strip").get_children()
	for row in Reel.VISIBLE_ROWS:
		var visible_cell := Reel.FIRST_VISIBLE_CELL + row
		assert_eq(cells[row].texture, cells[visible_cell].texture, "cell %d should mirror cell %d" % [row, visible_cell])
