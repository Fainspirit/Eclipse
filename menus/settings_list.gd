class_name SettingsList extends MenuList

# The settings as lines of a menu. Left and right change them. Reports `cancelled` when done

const VOLUME = "%s:  %s"


func _ready() -> void:
	super()
	turned.connect(_change)
	chosen.connect(_on_chosen)


func open():
	_show(0)
	show()
	is_listening = true


func _show(at: int):
	var bar := func(value: int) -> String: return "|".repeat(value) + ".".repeat(Settings.HIGHEST - value)
	show_lines([VOLUME % ["Music", bar.call(Settings.music)], VOLUME % ["Sounds", bar.call(Settings.sound)], "Full screen:  %s" % ("on" if Settings.is_full_screen else "off"), "Back"], at)


func _change(index: int, way: int):
	match index:
		0: Settings.music = clampi(Settings.music + way, 0, Settings.HIGHEST)
		1: Settings.sound = clampi(Settings.sound + way, 0, Settings.HIGHEST)
		2: Settings.is_full_screen = not Settings.is_full_screen
		_: return
	Settings.save()
	_show(index)


# A click on a volume makes it louder, then silent again
func _on_chosen(index: int):
	match index:
		0: _change(0, 1 if Settings.music < Settings.HIGHEST else -Settings.HIGHEST)
		1: _change(1, 1 if Settings.sound < Settings.HIGHEST else -Settings.HIGHEST)
		2: _change(2, 1)
		3: cancelled.emit()
