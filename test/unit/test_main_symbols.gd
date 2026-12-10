extends GutTest
## Every symbol the math can show needs a picture on Main, or the first spin
## that lands on it errors. Catches the Inspector dictionary being lost.

const MAIN_SCENE := preload("res://scenes/main/main.tscn")
const MATH: SlotMath = preload("res://core/kemet_math.tres")


func test_should_have_a_texture_for_every_symbol_when_scene_loads() -> void:
	var main: Node = MAIN_SCENE.instantiate()
	var textures: Dictionary[String, Texture2D] = main.symbol_textures

	for symbol in MATH.pays:
		assert_not_null(textures.get(symbol), "missing texture for '%s'" % symbol)
	main.free()
