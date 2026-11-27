extends GutTest
## reel.gd fill() invariant that the looping spin animation relies on.

const REEL_SCENE := preload("res://reel.tscn")


func test_should_mirror_visible_cells_into_top_buffer_when_filled() -> void:
	var reel: Control = add_child_autofree(REEL_SCENE.instantiate())

	reel.fill()

	var cells := reel.get_node("Strip").get_children()
	for i in 3:
		assert_eq(cells[i].texture, cells[i + 6].texture, "cell %d should mirror cell %d" % [i, i + 6])
