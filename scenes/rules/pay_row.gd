class_name PayRow
extends HBoxContainer

@onready var _icon: TextureRect = %Icon
@onready var _pays: Label = %Pays

## Call after the row is added to the tree, so the @onready nodes exist.
func show_pays(texture: Texture2D, credits: PackedInt32Array) -> void:
	_icon.texture = texture
	var lines := PackedStringArray()
	for count in [5, 4, 3]:
		lines.append("%d×  %d" % [count, credits[count - 3]])
	_pays.text = "\n".join(lines)
