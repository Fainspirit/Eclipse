class_name SaveFile extends RefCounted

# Reads and writes plain data as JSON


# Empty when there is none. A broken one is put aside, so nothing writes over it
static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var data: Variant = whole_numbers(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if data is Dictionary: return data
	if path.begins_with("user://"): DirAccess.rename_absolute(path, path + ".broken")
	return {}


# Through a second file, so a crash can't leave half a save
static func write(path: String, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var writer := FileAccess.open(path + ".new", FileAccess.WRITE)
	if not writer: return false
	writer.store_string(JSON.stringify(data, "\t"))
	writer.close()
	return DirAccess.rename_absolute(path + ".new", path) == OK


# JSON only has decimal numbers; ids have to stay whole
static func whole_numbers(value: Variant) -> Variant:
	if value is float and value == floorf(value): return int(value)
	if value is Array: return value.map(whole_numbers)
	if value is Dictionary:
		var result := {}
		for key in value: result[key] = whole_numbers(value[key])
		return result
	return value
