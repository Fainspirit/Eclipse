class_name ChannelReset extends Body

# A stone that puts every channel piece of its room back as it was at the start, by the pick up button


func is_usable() -> bool:
	return true


func be_used(_player: Body, _dialog: Control):
	Sound.play(&"quake")
	for piece in ChannelNet.of(space).pieces(): piece.reset()
