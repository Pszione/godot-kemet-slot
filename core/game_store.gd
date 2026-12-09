class_name GameStore
extends RefCounted

## Saves the machine state after every step, so a restart can resume an
## unfinished spin. On a cabinet this becomes the platform's non-volatile memory.

const DEFAULT_PATH := "user://machine_state.json"

var _path: String


func _init(path: String = DEFAULT_PATH) -> void:
	_path = path

## Writes to a temporary file first, then swaps it in, so a power cut mid-write
## never leaves a half-written save.

func save(data: Dictionary) -> void:
	var temp_path := _path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	DirAccess.rename_absolute(temp_path, _path)

func load_data() -> Dictionary:
	if not FileAccess.file_exists(_path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_path))
	return parsed if parsed is Dictionary else {}

func clear() -> void:
	if FileAccess.file_exists(_path):
		DirAccess.remove_absolute(_path)
